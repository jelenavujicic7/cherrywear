import 'dart:async';

import 'package:cherrywear/models/product_model.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Stanje kompleta po veličini i ukupno stanje futrole', () async {
    final store = ProductsProvider();
    final stream = StreamController<List<ProductModel>>(sync: true);
    store.fetchProducts(source: stream.stream);
    final sizes = {'S': 0, 'M': 12, 'L': 3};
    final data = <String, dynamic>{
      'productTitle': 'Komplet',
      'productCategory': 'Kompleti',
      'productPrice': '500 RSD',
      'productImage': 'assets/example.png',
      'stock': 15,
      'stockBySize': sizes,
    };
    stream.add([
      ProductModel.fromData('set', data),
      ProductModel.fromData(
        'bag',
        {...data, 'productCategory': 'Futrole'}..remove('stockBySize'),
      ),
    ]);
    expect(store.stock('set', size: 'S'), 0);
    expect(store.stock('set', size: 'M'), 12);
    expect(store.stock('set', size: 'L'), 3);
    expect(store.stock('set'), 15);
    expect(store.stock('bag'), 15);
    expect(store.stock('bag', size: 'M'), 0);
    expect(ProductModel.totalStock(ProductModel.splitStock(100)), 100);
    expect(
      () => ProductModel.totalStock({'S': -1, 'M': 2, 'L': 3}),
      throwsArgumentError,
    );
    store.dispose();
    await stream.close();
  });
  test('Izmena čuva galeriju bez menjanja zaliha i datuma', () {
    const item = ProductModel(
      productId: 'test',
      productTitle: 'Torba',
      productCategory: 'Torbe',
      productPrice: '1.200 RSD',
      productDescription: 'Opis',
      images: ['naslovna', 'druga'],
    );
    final fields = item.editableFields();
    expect(fields.containsKey('stock'), isFalse);
    expect(fields.containsKey('productQuantity'), isFalse);
    expect(fields.containsKey('createdAt'), isFalse);
    expect(fields['images'], ['druga']);
    final data = item.newDocument(12);
    data['createdAt'] = Timestamp.now();
    expect(data['stock'], 12);
    final loaded = ProductModel.fromData('test', data);
    expect(loaded.images, item.images);
    expect(loaded.productQuantity, '12');
    expect(loaded.productDescription, 'Opis');
  });
  final product = ProductModel.fromData('nova', {
    'productTitle': 'Nova torba',
    'productCategory': 'Torbe',
    'productPrice': '1.200 RSD',
    'productImage': 'assets/cover.png',
    'images': ['assets/detail.png', 'assets/cover.png'],
    'productQuantity': '3',
    'productDescription': 'Opis iz baze',
    'createdAt': Timestamp.fromMillisecondsSinceEpoch(1000),
  });

  test('Katalog iz baze popunjava galeriju, kategorije i pretragu', () async {
    final store = ProductsProvider();
    final stream = StreamController<List<ProductModel>>(sync: true);
    store.fetchProducts(source: stream.stream);
    expect(store.loading, isTrue);
    stream.add([product]);
    expect(store.loading, isFalse);
    expect(store.latestProducts.single.productId, 'nova');
    expect(store.categories, contains('Torbe'));
    expect(store.stock('nova'), 3);
    final matches = store.searchQuery(
      searchText: ' TORBA ',
      passedList: store.findByCategory(categoryName: 'torbe'),
    );
    expect(matches.single.images, ['assets/cover.png', 'assets/detail.png']);
    expect(matches.single.productDescription, 'Opis iz baze');
    stream.add([]);
    expect(store.getProducts, isEmpty);
    expect(store.findByProductId('nova'), isNull);
    store.dispose();
    expect(stream.hasListener, isFalse);
    await stream.close();
  });

  test('Posle greške moguće je ponovo učitati katalog', () async {
    final store = ProductsProvider();
    store.fetchProducts(source: Stream.error(StateError('offline')));
    await Future<void>.delayed(Duration.zero);
    expect(store.loadFailed, isTrue);
    store.fetchProducts(source: Stream.value([product]));
    await Future<void>.delayed(Duration.zero);
    expect(store.loadFailed, isFalse);
    expect(store.getProducts.single, product);
    store.dispose();
  });
}
