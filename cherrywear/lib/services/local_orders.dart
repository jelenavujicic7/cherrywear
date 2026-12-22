import 'dart:convert';

import '../models/order_model.dart';

import '../providers/account_session.dart';

import 'package:shared_preferences/shared_preferences.dart';

typedef LocalOrder = OrdersModel;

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
