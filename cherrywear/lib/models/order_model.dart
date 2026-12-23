import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../services/pricing.dart';

class OrdersModel with ChangeNotifier {
  final String orderId;
  final String userId;
  final String email;
  static const giftFee = 200;

  factory OrdersModel.fromMap(String id, Map<String, dynamic> data) {
    final items = <String>[];
    final quantities = <String, int>{};
    var subtotal = 0;
    (data['lines'] as Map).forEach((key, line) {
      final price = line['productPrice'] as String;
      final title = line['productTitle'];
      subtotal += parseRsd(price) * (line['quantity'] as int);
      void add(String size, int count) {
        if (count == 0) return;
        quantities[size.isEmpty ? key : '$key:$size'] = count;
        final suffix = size.isEmpty ? '' : ' · $size';
        items.add('$title$suffix · $count × $price');
      }

      if (line['sizes'] == null) {
        add('', line['quantity']);
      } else {
        for (final size in ['S', 'M', 'L']) {
          add(size, line['sizes'][size]);
        }
      }
    });
    final price = ClubPrice(subtotal, data['previousOrders'] as int? ?? 0);
    final shipping = price.shipping;
    if (price.level > 0) items.add(price.benefit);
    final gift = data['giftWrap'] == true;
    if (gift) {
      items.add('Poklon pakovanje: ${formatRsd(giftFee)}');
      final message = data['giftMessage'] as String;
      if (message.isNotEmpty) items.add('Poruka za primaoca: $message');
    }
    return OrdersModel(
      orderId: id,
      userId: data['userId'],
      email: data['userEmail'],
      status: data['status'],
      created: (data['orderDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: items,
      quantities: quantities,
      delivery: data['delivery'],
      payment: data['payment'],
      shipping: shipping == 0 ? 'Besplatna' : formatRsd(shipping),
      total: formatRsd(price.total + (gift ? giftFee : 0)),
    );
  }

  static const statuses = ['Primljena', 'U obradi', 'Poslata', 'Isporučena'];
  final String status;
  final Map<String, int> quantities;
  final DateTime created;
  final List<String> items;
  final String shipping;
  final String total;
  final String? delivery;
  final String? payment;

  OrdersModel({
    this.orderId = "",
    this.userId = "",
    this.email = "",
    this.status = 'U obradi',
    this.quantities = const {},
    required this.created,
    required this.items,
    required this.shipping,
    required this.total,
    this.delivery,
    this.payment,
  });

  String encode() => jsonEncode({
    'status': status,
    'quantities': quantities,
    'created': created.toIso8601String(),
    'items': items,
    'shipping': shipping,
    'total': total,
    'delivery': delivery,
    'payment': payment,
  });

  factory OrdersModel.decode(String value) {
    final data = jsonDecode(value) as Map<String, dynamic>;
    return OrdersModel(
      status: data['status'] ?? statuses.first,
      quantities: Map<String, int>.from(data['quantities'] ?? {}),
      created: DateTime.parse(data['created']),
      items: List<String>.from(data['items']),
      shipping: data['shipping'],
      total: data['total'],
      delivery: data['delivery'],
      payment: (data['payment'] as String?)?.replaceFirst(' (demo)', ''),
    );
  }
}
