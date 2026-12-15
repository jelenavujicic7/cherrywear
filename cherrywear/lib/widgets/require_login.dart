import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_session.dart';
import '../screens/auth/login.dart';

Future<bool> requireLogin(BuildContext context, String message) async {
  final session = context.read<AccountSession>();
  if (session.user != null) return true;
  final login = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Prijava je potrebna'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Otkaži'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('Prijavi se'),
        ),
      ],
    ),
  );
  if (login != true || !context.mounted) return false;
  await session.openAuth(context, const LoginScreen());
  return context.mounted && session.user != null;
}
