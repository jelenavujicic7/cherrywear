import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';
import '../services/pricing.dart';

class OrderProvider with ChangeNotifier {
  FirebaseFirestore get db => FirebaseFirestore.instance;
  String get uid => FirebaseAuth.instance.currentUser!.uid;

  Stream<List<OrdersModel>> fetchOrder({bool all = false}) {
    Query<Map<String, dynamic>> query = db.collection('orders');
    if (!all) query = query.where('userId', isEqualTo: uid);
    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map((doc) => OrdersModel.fromMap(doc.id, doc.data()))
              .toList()
            ..sort((a, b) => b.created.compareTo(a.created)),
    );
  }

  Stream<int> orderCount() => db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((doc) => (doc.data()?['orderCount'] as int?) ?? 0)
      .distinct();

  Future<void> changeStatus(String id, String status) =>
      db.collection('orders').doc(id).update({'status': status});

  Future<bool> placeOrder(
    Iterable<CartModel> cart,
    String delivery,
    num total,
    bool giftWrap,
    String message,
  ) async {
    final user = FirebaseAuth.instance.currentUser!;
    final profile = db.collection('users').doc(user.uid);
    final order = db.collection('orders').doc();
    final ids = cart.map((e) => e.productId).toSet();
    if (ids.length > 8) {
      throw StateError('Najviše 8 različitih proizvoda po porudžbini.');
    }
    return db.runTransaction((tx) async {
      final account = await tx.get(profile);
      final count = account.data()?['orderCount'] as int? ?? 0;
      final saved = account.get('userCart') as List;
      final expected = cart.toList();
      if (saved.length != expected.length || saved.isEmpty) return false;
      for (var i = 0; i < saved.length; i++) {
        if (!mapEquals(
          Map<String, dynamic>.from(saved[i]),
          expected[i].toMap(),
        )) {
          return false;
        }
      }
      final lines = <String, Map<String, dynamic>>{};
      final updates = <String, Map<String, dynamic>>{};
      var subtotal = 0;
      for (final id in ids) {
        final doc = await tx.get(db.collection('products').doc(id));
        if (!doc.exists) return false;
        final p = ProductModel.fromFirestore(doc);
        final remaining = p.hasSizes
            ? Map<String, int>.from(p.stockBySize!)
            : null;
        final sizes = {for (final size in ProductModel.sizes) size: 0};
        var quantity = 0;
        for (final item in expected.where((e) => e.productId == id)) {
          final size = item.size;
          if (item.quantity <= 0 || p.hasSizes != (size != null)) return false;
          if (size != null) {
            if ((remaining![size] ?? 0) < item.quantity) return false;
            remaining[size] = remaining[size]! - item.quantity;
            sizes[size] = sizes[size]! + item.quantity;
          }
          quantity += item.quantity;
        }
        final stock = (doc.get('stock') as int) - quantity;
        if (stock < 0) return false;
        subtotal += parseRsd(p.productPrice) * quantity;
        lines[id] = {
          'productTitle': p.productTitle,
          'productPrice': p.productPrice,
          'quantity': quantity,
          if (p.hasSizes) 'sizes': sizes,
        };
        updates[id] = {
          'stock': stock,
          'productQuantity': '$stock',
          'lastOrderId': order.id,
          'stockBySize': ?remaining,
        };
      }
      if (ClubPrice(subtotal, count).total != total) return false;
      for (final entry in updates.entries) {
        tx.update(db.collection('products').doc(entry.key), entry.value);
      }
      tx.set(order, {
        'orderId': order.id,
        'userId': user.uid,
        'userEmail': user.email,
        'previousOrders': count,
        'orderDate': FieldValue.serverTimestamp(),
        'status': 'U obradi',
        'lines': lines,
        'delivery': delivery,
        'payment': 'Gotovina pouzećem',
        'giftWrap': giftWrap,
        'giftMessage': giftWrap ? message : '',
      });
      tx.update(profile, {
        'userCart': [],
        'orderCount': count + 1,
        'lastOrderId': order.id,
      });
      return true;
    });
  }
}
