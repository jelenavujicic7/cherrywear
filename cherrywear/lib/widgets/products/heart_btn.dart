import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/account_session.dart';
import '../require_login.dart';

class HeartButtonWidget extends StatelessWidget {
  const HeartButtonWidget({super.key, required this.productId});
  final String productId;

  Future<void> _press(BuildContext context, AccountSession session) async {
    if (session.user == null) {
      final loggedIn = await requireLogin(
        context,
        'Da biste dodali proizvod u favorite, morate da se prijavite.',
      );
      if (!loggedIn || !context.mounted || session.contains(productId)) {
        return;
      }
    }
    final saved = await session.toggle(productId);
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nije moguće sačuvati favorite.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AccountSession>();
    final selected = session.contains(productId);
    return Padding(
      padding: const EdgeInsets.all(6),
      child: IconButton.filled(
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Theme.of(context).colorScheme.primary,
        ),
        tooltip: selected ? 'Ukloni iz favorita' : 'Dodaj u favorite',
        onPressed: session.saving ? null : () => _press(context, session),
        icon: Icon(selected ? Icons.favorite : Icons.favorite_border),
      ),
    );
  }
}
