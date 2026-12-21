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
        if (_prefs != null) {
          _sold = LocalOrders.sold(
            _prefs,
            since: {
              for (final p in products)
                if (p.stockUpdatedAt != null)
                  p.productId: p.stockUpdatedAt!.toDate(),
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
  int stock(String id) =>
      ((_supply[id] ?? _remoteStock[id] ?? (_cloud ? 0 : 99)) -
              (_sold[id] ?? 0))
          .clamp(0, 99999999);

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
          if (_cloud)
            ...jsonDecode(
              prefs.getString(_key) ?? '{"products":[],"supply":{}}',
            ) as Map<String, dynamic>
          else ...{
            'products': products ?? _products,
            'supply': supply ?? _supply,
          },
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
    bool? editing,
  }) async {
    if (_session?.canEditProducts != true) throw StateError('Nema pristupa.');
    if (initialStock < 0 ||
        initialStock > 99999999 ||
        (initialStock != 0 && _session?.role != Role.owner)) {
      throw StateError('Nedozvoljena količina.');
    }
    final id = product.productId;
    if (_cloud) {
      final ref = productDb.doc(id);
      if (editing ?? (findByProductId(id) != null)) {
        await ref.update(product.editableFields());
      } else {
        await ref.set(product.newDocument(initialStock));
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
      supply: index == -1 ? {..._supply, id: initialStock} : null,
    );
  }

  Future<void> setStock(String id, int count) async {
    if (_session?.role != Role.owner ||
        count < 0 ||
        count > 99999999 ||
        findByProductId(id) == null) {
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
    await _commit(banners: [..._banners, image]);
  }

  Future<void> deleteBanner(int index) async {
    if (_session?.canDeleteBanners != true) throw StateError('Nema pristupa.');
    await _commit(banners: [..._banners]..removeAt(index));
  }

  Future<bool> placeOrder(String email, LocalOrder order) async {
    if (_busy ||
        order.quantities.isEmpty ||
        order.quantities.entries.any(
          (e) =>
              e.value < 1 ||
              findByProductId(e.key) == null ||
              e.value > stock(e.key),
        )) {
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

  static const setsCategory = 'Kompleti';
  static const setSizes = ['S', 'M', 'L'];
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
