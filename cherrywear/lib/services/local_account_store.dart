import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

class LocalAccountStore {
  static final _preferences = SharedPreferencesAsync();

  static Future<String?> findName(String email) async {
    final account = await _preferences.getString(_key(email));
    if (account == null) return null;

    return (jsonDecode(account) as Map<String, dynamic>)['name'] as String;
  }

  static Future<({String phone, String address})> contact(String email) async {
    final raw = await _preferences.getString(_key(email));
    final data = raw == null
        ? <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
    return (
      phone: data['phone'] as String? ?? '',
      address: data['address'] as String? ?? '',
    );
  }

  static Future<Uint8List?> photo(String email) async {
    final raw = await _preferences.getString(_key(email));
    if (raw == null) return null;
    final encoded = jsonDecode(raw)['photo'] as String?;
    return encoded == null ? null : base64Decode(encoded);
  }

  static Future<void> save({
    Uint8List? photo,
    required String email,
    required String name,
    required String address,
    required String phone,
  }) {
    return _preferences.setString(
      _key(email),
      jsonEncode({
        'email': email,
        'name': name,
        'address': address,
        'phone': phone,
        if (photo != null) 'photo': base64Encode(photo),
      }),
    );
  }

  static String _key(String email) =>
      'cherrywear.demoAccount.${email.trim().toLowerCase()}';
}
