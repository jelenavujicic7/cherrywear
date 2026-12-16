import 'package:flutter/foundation.dart';

// Local development only. Production roles require server authentication.
final class StaffAccount {
  static const adminEmail = 'admin@cherrywear.rs';
  static const ownerEmail = 'vlasnik@cherrywear.rs';
  final String email;
  final String name;
  const StaffAccount._(this.email, this.name);

  static bool reserved(String email) {
    final address = email.trim().toLowerCase();
    return address == adminEmail || address == ownerEmail;
  }

  static StaffAccount? authenticate(String email, String password) {
    if (!kDebugMode) return null;
    final address = email.trim().toLowerCase();
    if (address == adminEmail && password == 'Admin!26') {
      return const StaffAccount._(adminEmail, 'Admin');
    }
    if (address == ownerEmail && password == 'Vlasnik!26') {
      return const StaffAccount._(ownerEmail, 'Vlasnik');
    }
    return null;
  }
}
