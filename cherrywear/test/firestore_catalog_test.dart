import 'dart:async';

import 'package:cherrywear/models/product_model.dart';
import 'package:cherrywear/providers/products_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
