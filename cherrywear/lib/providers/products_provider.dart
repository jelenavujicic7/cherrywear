import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_orders.dart';
import 'account_session.dart';
import '../models/product_model.dart';

class ProductsProvider extends ChangeNotifier {
  static const _key = 'cherrywear.catalog';
  final AccountSession? _session;
  List<ProductModel> _products = _defaults;
  List<String> _banners = [];
  List<String> get banners => List.unmodifiable(_banners);
  final _bannerIds = <String>[];
  String? bannerId(int index) => _bannerIds.isEmpty ? null : _bannerIds[index];
  StreamSubscription<Map<String, String>>? _bannerSubscription;
  bool bannersFailed = false;
  bool savingBanner = false;
  bool _disposed = false;
  CollectionReference<Map<String, dynamic>> get bannerDb =>
      FirebaseFirestore.instance.collection('banners');

  Stream<Map<String, String>> fetchBannersStream() => bannerDb
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => {
          for (final doc in snapshot.docs) doc.id: doc.get('image') as String,
        },
      );

  void fetchBanners({Stream<Map<String, String>>? source}) {
    _bannerSubscription?.cancel();
    _bannerIds.clear();
    _banners = [];
    bannersFailed = false;
    notifyListeners();
    _bannerSubscription = (source ?? fetchBannersStream()).listen(
      (items) {
        _bannerIds
          ..clear()
          ..addAll(items.keys);
        _banners = items.values.toList();
        bannersFailed = false;
        notifyListeners();
      },
      onError: (Object error) {
        bannersFailed = true;
        notifyListeners();
      },
    );
  }

  Map<String, int> _supply = {};
  Map<String, int> _sold = {};
  bool _busy = false;
  StreamSubscription<List<ProductModel>>? _subscription;
  bool loading = false;
  bool loadFailed = false;
  bool _cloud = false;
  final SharedPreferences? _prefs;
  CollectionReference<Map<String, dynamic>> get productDb =>
      FirebaseFirestore.instance.collection('products');
  final _remoteStock = <String, int>{};

  List<String> get categories => <String>{
    setsCategory,
    'Futrole',
    'Neseseri',
    ..._products.map((p) => p.productCategory),
  }.toList();

  List<ProductModel> get latestProducts => _products.take(3).toList();

  List<ProductModel> searchQuery({
    required String searchText,
    required List<ProductModel> passedList,
  }) {
    final query = searchText.trim().toLowerCase();
    return passedList
        .where((p) => p.productTitle.toLowerCase().contains(query))
        .toList();
  }

  Stream<List<ProductModel>> fetchProductsStream() {
    return productDb.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      final products = snapshot.docs.map(ProductModel.fromFirestore).toList();
      products.sort((a, b) {
        if (a.createdAt == null) return b.createdAt == null ? 0 : -1;
        if (b.createdAt == null) return 1;
        final date = b.createdAt!.compareTo(a.createdAt!);
        return date != 0 ? date : a.catalogOrder.compareTo(b.catalogOrder);
      });
      return products;
    });
  }

  void fetchProducts({Stream<List<ProductModel>>? source}) {
    _cloud = source == null;
    _subscription?.cancel();
    loading = true;
    loadFailed = false;
    notifyListeners();
    _subscription = (source ?? fetchProductsStream()).listen(
      (products) {
        _remoteStock.clear();
        for (final product in products) {
          _remoteStock[product.productId] =
              int.tryParse(product.productQuantity) ?? 0;
        }
        _products = products;
        _supply.clear();
        if (_cloud) {
          _sold.clear();
        } else if (_prefs != null) {
          _sold = LocalOrders.sold(
            _prefs,
            since: {
              for (final p in products)
                if (p.stockUpdatedAt != null) ...{
                  p.productId: p.stockUpdatedAt!.toDate(),
                  for (final size in setSizes)
                    '${p.productId}:$size': p.stockUpdatedAt!.toDate(),
                },
            },
          );
        }
        loading = false;
        loadFailed = false;
        notifyListeners();
      },
      onError: (Object error) {
        loading = false;
        loadFailed = true;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _bannerSubscription?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  ProductsProvider([this._session, SharedPreferences? prefs]) : _prefs = prefs {
    if (prefs == null) return;
    _sold = LocalOrders.sold(prefs);
    final raw = prefs.getString(_key);
    if (raw == null) return;
    final data = jsonDecode(raw);
    _products = (data['products'] as List)
        .map((p) => ProductModel.fromJson(p))
        .toList();
    _supply = Map<String, int>.from(data['supply']);
    _banners = List<String>.from(data['banners']);
  }

  // Receipts include sold units, so recording an order also deducts stock.
  int stock(String id, {String? size}) {
    final product = findByProductId(id);
    if (product == null) return 0;
    final total = _supply[id] ?? _remoteStock[id] ?? (_cloud ? 0 : 99);
    if (!product.hasSizes) {
      return size == null ? (total - (_sold[id] ?? 0)).clamp(0, 99999999) : 0;
    }
    final fallback = ProductModel.splitStock(
      (total - (_sold[id] ?? 0)).clamp(0, 99999999),
    );
    int available(String key) {
      final variant = '$id:$key';
      final count =
          _supply[variant] ?? product.stockBySize?[key] ?? fallback[key] ?? 0;
      return (count - (_sold[variant] ?? 0)).clamp(0, 99999999);
    }

    if (size != null) return setSizes.contains(size) ? available(size) : 0;
    return setSizes.fold<int>(0, (n, key) => n + available(key));
  }

  bool _canFulfill(String key, int quantity) {
    final parts = key.split(':');
    final product = findByProductId(parts.first);
    if (product == null ||
        quantity < 1 ||
        parts.length != (product.hasSizes ? 2 : 1)) {
      return false;
    }
    return quantity <=
        stock(parts.first, size: product.hasSizes ? parts.last : null);
  }

  Future<void> _commit({
    List<ProductModel>? products,
    Map<String, int>? supply,
    List<String>? banners,
  }) async {
    if (_busy) throw StateError('Čuvanje je u toku.');
    _busy = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setString(
        _key,
        jsonEncode({
          'products': products ?? _products,
          'supply': supply ?? _supply,
          'banners': banners ?? _banners,
        }),
      );
      if (!saved) throw StateError('Greška pri čuvanju.');
      _products = products ?? _products;
      _supply = supply ?? _supply;
      _banners = banners ?? _banners;
      notifyListeners();
    } finally {
      _busy = false;
    }
  }

  Future<void> saveProduct(
    ProductModel product, {
    int initialStock = 0,
    Map<String, int>? initialSizes,
    bool? editing,
  }) async {
    if (_session?.canEditProducts != true) throw StateError('Nema pristupa.');
    if (initialSizes != null) {
      initialStock = ProductModel.totalStock(initialSizes);
    }
    if (initialStock < 0 ||
        initialStock > 99999999 ||
        (initialStock != 0 && _session?.role != Role.owner)) {
      throw StateError('Nedozvoljena količina.');
    }
    final id = product.productId;
    final previous = findByProductId(id);
    if (previous != null && previous.hasSizes != product.hasSizes) {
      throw StateError('Nije moguće promeniti način praćenja zaliha.');
    }
    if (_cloud) {
      final ref = productDb.doc(id);
      if (editing ?? (findByProductId(id) != null)) {
        await ref.update(product.editableFields());
      } else {
        await ref.set(
          product.newDocument(initialStock, sizesStock: initialSizes),
        );
      }
      return;
    }
    final list = [..._products];
    final index = list.indexWhere((p) => p.productId == id);
    if (index == -1) {
      list.insert(0, product);
    } else {
      list[index] = product;
    }
    await _commit(
      products: list,
      supply: index == -1
          ? {
              ..._supply,
              id: initialStock,
              if (initialSizes != null)
                for (final entry in initialSizes.entries)
                  '$id:${entry.key}': entry.value,
            }
          : null,
    );
  }

  Future<void> setSizeStock(String id, Map<String, int> counts) async {
    if (_session?.role != Role.owner || findByProductId(id)?.hasSizes != true) {
      throw StateError('Nema pristupa.');
    }
    final total = ProductModel.totalStock(counts);
    if (total > 99999999) throw RangeError.range(total, 0, 99999999);
    if (_cloud) {
      await productDb.doc(id).update({
        'stockBySize': counts,
        'stock': total,
        'productQuantity': total.toString(),
        'stockUpdatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _commit(
        supply: {
          ..._supply,
          id: total,
          for (final size in setSizes)
            '$id:$size': counts[size]! + (_sold['$id:$size'] ?? 0),
        },
      );
    }
  }

  Future<void> setStock(String id, int count) async {
    if (_session?.role != Role.owner ||
        count < 0 ||
        count > 99999999 ||
        findByProductId(id)?.hasSizes != false) {
      throw StateError('Nema pristupa.');
    }
    if (_cloud) {
      await productDb.doc(id).update({
        'stock': count,
        'productQuantity': count.toString(),
        'stockUpdatedAt': FieldValue.serverTimestamp(),
      });
      return;
    }
    await _commit(supply: {..._supply, id: count + (_sold[id] ?? 0)});
  }

  Future<void> deleteProduct(String id) async {
    if (_session?.role != Role.owner) throw StateError('Nema pristupa.');
    if (_cloud) {
      await productDb.doc(id).delete();
      _selections.remove(id);
      return;
    }
    await _commit(
      products: _products.where((p) => p.productId != id).toList(),
      supply: {..._supply}..remove(id),
    );
    _selections.remove(id);
  }

  Future<void> addBanner(String image) async {
    if (_session?.role != Role.admin) throw StateError('Nema pristupa.');
    if (_cloud) {
      if (image.isEmpty || image.length > 920000) {
        throw const FormatException('Izaberite manju sliku.');
      }
      await _writeBanner(() async {
        await bannerDb.add({
          'image': image,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
      return;
    }
    await _commit(banners: [..._banners, image]);
  }

  Future<void> _writeBanner(Future<void> Function() action) async {
    if (savingBanner) throw StateError('Čuvanje je u toku.');
    savingBanner = true;
    notifyListeners();
    try {
      await action();
    } finally {
      savingBanner = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> deleteBanner(int index, {String? id}) async {
    if (_session?.canDeleteBanners != true) throw StateError('Nema pristupa.');
    if (_cloud) {
      final documentId = id ?? _bannerIds[index];
      await _writeBanner(() => bannerDb.doc(documentId).delete());
      return;
    }
    await _commit(banners: [..._banners]..removeAt(index));
  }

  Future<bool> placeOrder(String email, LocalOrder order) async {
    if (_cloud) throw StateError("Koristi OrderProvider.");
    if (_busy ||
        order.quantities.isEmpty ||
        order.quantities.entries.any((e) => !_canFulfill(e.key, e.value))) {
      return false;
    }
    _busy = true;
    try {
      if (!await LocalOrders.save(email, order)) {
        throw StateError('Greška pri čuvanju.');
      }
      order.quantities.forEach((id, n) => _sold[id] = (_sold[id] ?? 0) + n);
      notifyListeners();
      return true;
    } finally {
      _busy = false;
    }
  }

  static const setsCategory = ProductModel.setsCategory;
  static const setSizes = ProductModel.sizes;
  final _selections = <String, ({String? size, int quantity})>{};

  ({String? size, int quantity}) selectionFor(String id) =>
      _selections[id] ?? (size: null, quantity: 1);

  void updateSelection(String id, {String? size, int? quantity}) {
    final previous = selectionFor(id);
    _selections[id] = (
      size: size ?? previous.size,
      quantity: quantity ?? previous.quantity,
    );
  }

  static const _defaults = [
    ProductModel(
      productId: 'sive',
      productTitle: 'Sivi komplet',
      productCategory: setsCategory,
      productPrice: '5.500 RSD',
      rating: 4.5,
      reviewCount: 25,
      images: [
        'assets/products/helanke/sive_napred.jpeg',
        'assets/products/helanke/sive_profil.jpeg',
        'assets/products/helanke/sive_pozadi.jpeg',
        'assets/products/helanke/sive_detalj.jpeg',
      ],
    ),
    ProductModel(
      productId: 'crne',
      productTitle: 'Crni komplet',
      productCategory: setsCategory,
      productPrice: '5.100 RSD',
      rating: 4.8,
      reviewCount: 35,
      images: [
        'assets/products/helanke/crne_napred.jpeg',
        'assets/products/helanke/crne_detalj.jpeg',
      ],
    ),
    ProductModel(
      productId: 'lila',
      productTitle: 'Lila komplet',
      productCategory: setsCategory,
      productPrice: '5.750 RSD',

      images: [
        'assets/products/helanke/lila_napred.jpeg',
        'assets/products/helanke/lila_detalj.jpeg',
      ],
    ),
    ProductModel(
      productId: 'zebra',
      productTitle: 'Futrola Zebra',
      productCategory: 'Futrole',
      productPrice: '2.999 RSD',
      rating: 4.9,
      reviewCount: 12,
      images: ['assets/products/futrole/zebra_odozgo.jpeg'],
    ),
    ProductModel(
      productId: 'kroko',
      productTitle: 'Futrola Kroko',
      productCategory: 'Futrole',
      productPrice: '2.699 RSD',
      rating: 4.7,
      reviewCount: 8,
      images: ['assets/products/futrole/kroko_odozgo.jpeg'],
    ),
    ProductModel(
      productId: 'braon_bela',
      productTitle: 'Braon-bela futrola',
      productCategory: 'Futrole',
      productPrice: '3.200 RSD',
      rating: 5,
      reviewCount: 6,
      images: [
        'assets/products/futrole/braon_bela_odozgo.jpeg',
        'assets/products/futrole/braon_bela_iz_ugla.jpeg',
      ],
    ),
  ];
  List<ProductModel> get getProducts => List.unmodifiable(_products);
  ProductModel? findByProductId(String productId) {
    return getProducts
        .where((element) => element.productId == productId)
        .firstOrNull;
  }

  List<ProductModel> findByCategory({required String categoryName}) {
    return getProducts
        .where(
          (element) =>
              element.productCategory.toLowerCase() ==
              categoryName.toLowerCase(),
        )
        .toList();
  }
}
