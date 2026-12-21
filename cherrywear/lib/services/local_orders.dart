import 'dart:convert';

import '../providers/account_session.dart';

import 'package:shared_preferences/shared_preferences.dart';

class LocalOrder {
  static const statuses = ['Primljena', 'U obradi', 'Poslata', 'Isporučena'];
  final String status;
  final Map<String, int> quantities;
  final DateTime created;
  final List<String> items;
  final String shipping;
  final String total;
  final String? delivery;
  final String? payment;

  LocalOrder({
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

  factory LocalOrder.decode(String value) {
    final data = jsonDecode(value) as Map<String, dynamic>;
    return LocalOrder(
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

class LocalOrders {
  static const prefix = 'cherrywear.orders.';
  static Iterable<({String email, LocalOrder order})> _entries(
    SharedPreferences prefs,
  ) sync* {
    for (final key in prefs.getKeys().where((key) => key.startsWith(prefix))) {
      for (final value in prefs.getStringList(key) ?? <String>[]) {
        yield (
          email: key.substring(prefix.length),
          order: LocalOrder.decode(value),
        );
      }
    }
  }

  static Map<String, int> sold(
    SharedPreferences prefs, {
    Map<String, DateTime> since = const {},
  }) {
    final counts = <String, int>{};
    for (final entry in _entries(prefs)) {
      entry.order.quantities.forEach((id, n) {
        final update = since[id];
        if (update == null || entry.order.created.isAfter(update)) {
          counts[id] = (counts[id] ?? 0) + n;
        }
      });
    }
    return counts;
  }

  static Future<List<({String email, LocalOrder order})>> all(
    AccountSession session,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    if (session.role != Role.owner) throw StateError('Nema pristupa.');
    return _entries(prefs).toList()
      ..sort((a, b) => b.order.created.compareTo(a.order.created));
  }

  static Future<void> changeStatus(
    AccountSession session,
    String email,
    DateTime created,
    String status,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    if (session.role != Role.owner || !LocalOrder.statuses.contains(status)) {
      throw StateError('Nema pristupa.');
    }
    final key = _key(email);
    final rows = prefs.getStringList(key)!;
    final i = rows.indexWhere(
      (row) => LocalOrder.decode(row).created == created,
    );
    final data = jsonDecode(rows[i]) as Map<String, dynamic>;
    data['status'] = status;
    rows[i] = jsonEncode(data);
    if (!await prefs.setStringList(key, rows)) {
      throw StateError('Greška pri čuvanju.');
    }
  }

  static String _key(String email) =>
      'cherrywear.orders.${email.trim().toLowerCase()}';

  static Future<int> count(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key(email))?.length ?? 0;
  }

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
