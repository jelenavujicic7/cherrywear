import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalOrder {
  final DateTime created;
  final List<String> items;
  final String shipping;
  final String total;

  LocalOrder({
    required this.created,
    required this.items,
    required this.shipping,
    required this.total,
  });

  String encode() => jsonEncode({
    'created': created.toIso8601String(),
    'items': items,
    'shipping': shipping,
    'total': total,
  });

  factory LocalOrder.decode(String value) {
    final data = jsonDecode(value) as Map<String, dynamic>;
    return LocalOrder(
      created: DateTime.parse(data['created']),
      items: List<String>.from(data['items']),
      shipping: data['shipping'],
      total: data['total'],
    );
  }
}

class LocalOrders {
  static String _key(String email) =>
      'cherrywear.orders.${email.trim().toLowerCase()}';

  static Future<List<LocalOrder>> load(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList(_key(email)) ?? [];
    return entries.map(LocalOrder.decode).toList();
  }

  static Future<bool> save(String email, LocalOrder order) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _key(email);
    return prefs.setStringList(key, [
      order.encode(),
      ...?prefs.getStringList(key),
    ]);
  }
}
