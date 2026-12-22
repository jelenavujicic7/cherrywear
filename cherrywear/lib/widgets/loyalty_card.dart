import '../providers/order_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../screens/inner_screen/loyalty_screen.dart';
import '../services/local_orders.dart';

class LoyaltyCard extends StatelessWidget {
  const LoyaltyCard({super.key, required this.email, required this.onTap});
  final String email;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    context.watch<ProductsProvider>();
    return StreamBuilder<int>(
      key: ValueKey(email),
      stream:
          context.read<OrderProvider?>()?.fetchOrder().map(
            (rows) => rows.length,
          ) ??
          LocalOrders.count(email).asStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ListTile(title: Text('Broj porudžbina nije dostupan.'));
        }
        if (!snapshot.hasData) return const LinearProgressIndicator();
        return _card(context, snapshot.data!);
      },
    );
  }

  Widget _card(BuildContext context, int count) {
    final level = count < 5 ? 0 : (count < 11 ? 1 : 2);
    final current = LoyaltyScreen.levels[level];
    final highest = level == 2;
    final target = level == 0 ? 5 : 11;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      color: const Color(0xFFFFDFE8),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: () => onTap(level),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(current.$1, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      current.$2,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                highest
                    ? 'Ukupno porudžbina: $count'
                    : '$count/$target porudžbina',
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: highest ? 1.0 : count / target,
                minHeight: 6,
                backgroundColor: Colors.white,
                borderRadius: const BorderRadius.all(Radius.circular(6)),
              ),
              const SizedBox(height: 6),
              Text(
                highest
                    ? 'Dostignut je najviši nivo!'
                    : 'Još ${target - count} do nivoa ${LoyaltyScreen.levels[level + 1].$2}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pogledaj pogodnosti',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: primary,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, size: 18, color: primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
