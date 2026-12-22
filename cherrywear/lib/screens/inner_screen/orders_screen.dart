import '../../providers/order_provider.dart';

import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

import '../../services/local_orders.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, required this.email});
  final String email;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final orders =
      context.read<OrderProvider?>()?.fetchOrder() ??
      LocalOrders.load(widget.email).asStream();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Istorija porudžbina')),
      body: SafeArea(
        child: StreamBuilder<List<LocalOrder>>(
          stream: orders,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('Učitavanje porudžbina nije uspelo.'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final entries = snapshot.requireData;
            if (entries.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.receipt_long_outlined, size: 64, color: primary),
                    const SizedBox(height: 16),
                    const Text('Još nemaš sačuvanih porudžbina.'),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final order = entries[index];
                final date = order.created;
                final time = TimeOfDay.fromDateTime(date).format(context);
                return Card(
                  color: Colors.white,
                  child: ExpansionTile(
                    key: ValueKey(
                      order.orderId.isEmpty ? index : order.orderId,
                    ),
                    title: Text(
                      'Porudžbina #${entries.length - index}',
                      style: TextStyle(color: primary),
                    ),
                    subtitle: Text(
                      '${date.day}.${date.month}.${date.year}. • $time • ${order.status}\nUkupno: ${order.total}',
                    ),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final item in order.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(item),
                        ),
                      const Divider(),
                      Text('Poštarina: ${order.shipping}'),
                      if (order.delivery != null) ...[
                        const Divider(),
                        Text(order.delivery!),
                      ],
                      if (order.payment != null)
                        Text('Način plaćanja: ${order.payment}'),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
