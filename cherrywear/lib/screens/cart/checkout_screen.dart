import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/account_session.dart';
import '../../providers/cart_provider.dart';
import '../../providers/products_provider.dart';
import '../../services/account_validators.dart';
import '../../services/local_orders.dart';

String formatRsd(num amount) {
  final formatted = amount
      .toStringAsFixed(0)
      .replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (match) => '${match[1]}.',
      );
  return '$formatted RSD';
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.user,
    required this.shipping,
    required this.total,
  });
  final Account user;
  final String shipping;
  final num total;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final form = GlobalKey<FormState>();
  late final contact = context.read<AccountSession>().contact(
    widget.user.email,
  );
  late final names = widget.user.name.trim().split(RegExp(r'\s+'));
  String first = '',
      last = '',
      phone = '',
      address = '',
      city = '',
      postal = '';
  bool usePayPal = false;
  static const giftFee = 200;
  bool giftWrap = false;
  String giftMessage = '';
  String get total => formatRsd(widget.total + (giftWrap ? giftFee : 0));
  String get giftLine => 'Poklon pakovanje: ${formatRsd(giftFee)}';
  bool saving = false;
  bool failed = false;

  Future<void> _confirm(List<String> lines) async {
    if (saving || !form.currentState!.validate()) return;
    form.currentState!.save();
    final session = context.read<AccountSession>();
    final cart = context.read<CartProvider>();
    final items = cart.getCartitems;
    if (session.user != widget.user || items.isEmpty || cart.saving) return;
    setState(() => saving = true);
    try {
      final quantities = <String, int>{};
      for (final item in items.values) {
        final key = item.size == null
            ? item.productId
            : '${item.productId}:${item.size}';
        quantities[key] = (quantities[key] ?? 0) + item.quantity;
      }
      final order = LocalOrder(
        quantities: quantities,
        created: DateTime.now(),
        items: [
          ...lines,
          if (giftWrap) giftLine,
          if (giftWrap && giftMessage.isNotEmpty)
            'Poruka za primaoca: $giftMessage',
        ],
        shipping: widget.shipping,
        total: total,
        delivery: '$first $last\n$phone\n$address\n$postal $city',
        payment: usePayPal ? 'PayPal' : 'Gotovina pouzećem',
      );
      final saved = await context.read<ProductsProvider>().placeOrder(
        widget.user.email,
        order,
      );
      if (!mounted) return;
      if (!saved) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nema dovoljno zaliha. Proverite količine u korpi.'),
          ),
        );
        return;
      }
      final cleared =
          session.user == widget.user &&
          await cart.clearCartFromFirebase(expected: items);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cleared
                ? 'Porudžbina je sačuvana.'
                : 'Porudžbina je sačuvana, ali korpa nije ispražnjena.',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    }
  }

  Widget _field(
    String label,
    String initial,
    ValueChanged<String> save, {
    TextInputType? keyboard,
    FormFieldValidator<String>? validate,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      initialValue: initial,
      keyboardType: keyboard,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator:
          validate ??
          (value) => value!.trim().isEmpty ? 'Obavezno polje' : null,
      onSaved: (value) => save(value!.trim()),
    ),
  );

  Widget _section(String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = context.read<ProductsProvider>();
    final items = context.read<CartProvider>().getCartitems.values;
    final lines = <String>[];
    for (final item in items) {
      final product = products.findByProductId(item.productId);
      if (product == null) continue;
      final size = item.size == null ? '' : ' · ${item.size}';
      lines.add(
        '${product.productTitle}$size · ${item.quantity} × ${product.productPrice}',
      );
    }
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Završetak kupovine'),
          automaticallyImplyLeading: !saving,
        ),
        body: SafeArea(
          child: FutureBuilder(
            future: contact,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final details = snapshot.data;
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: AbsorbPointer(
                      absorbing: saving,
                      child: Form(
                        key: form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _section('Podaci za dostavu', [
                              const Text('Izmene važe samo za ovu porudžbinu.'),
                              if (snapshot.hasError)
                                const Text(
                                  'Telefon i adresu nije moguće učitati. Unesi ih ručno.',
                                ),
                              const SizedBox(height: 16),
                              _field('Ime', names.first, (v) => first = v),
                              _field(
                                'Prezime',
                                names.skip(1).join(' '),
                                (v) => last = v,
                              ),
                              _field(
                                'Broj telefona',
                                details?.phone ?? '',
                                (v) => phone = v,
                                keyboard: TextInputType.phone,
                                validate: AccountValidators.phone,
                              ),
                              _field(
                                'Ulica i broj',
                                details?.address ?? '',
                                (v) => address = v,
                                keyboard: TextInputType.streetAddress,
                              ),
                              _field('Grad', '', (v) => city = v),
                              _field(
                                'Poštanski broj',
                                '',
                                (v) => postal = v,
                                keyboard: TextInputType.number,
                                validate: (v) =>
                                    RegExp(r'^[0-9]{5}$').hasMatch(v!.trim())
                                    ? null
                                    : 'Unesi 5 cifara.',
                              ),
                            ]),
                            _section('Poklon pakovanje', [
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                secondary: Icon(
                                  Icons.card_giftcard,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                title: const Text('Želim poklon pakovanje'),
                                subtitle: Text(
                                  '+${formatRsd(giftFee)} po porudžbini',
                                ),
                                value: giftWrap,
                                onChanged: (value) =>
                                    setState(() => giftWrap = value ?? false),
                              ),
                              if (giftWrap)
                                TextFormField(
                                  decoration: const InputDecoration(
                                    labelText: 'Poruka za primaoca (opciono)',
                                    border: OutlineInputBorder(),
                                  ),
                                  maxLength: 200,
                                  minLines: 2,
                                  maxLines: 4,
                                  onSaved: (value) =>
                                      giftMessage = value!.trim(),
                                ),
                            ]),
                            _section('Način plaćanja', [
                              SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(
                                    value: false,
                                    label: Text('Gotovina'),
                                    icon: Icon(Icons.payments_outlined),
                                  ),
                                  ButtonSegment(
                                    value: true,
                                    label: Text('PayPal'),
                                    icon: Icon(
                                      Icons.account_balance_wallet_outlined,
                                    ),
                                  ),
                                ],
                                selected: {usePayPal},
                                showSelectedIcon: false,
                                onSelectionChanged: (values) =>
                                    setState(() => usePayPal = values.first),
                              ),
                              if (!usePayPal) const SizedBox(height: 12),
                              if (!usePayPal)
                                const Text(
                                  'Plaćanje gotovinom pri preuzimanju.',
                                ),
                            ]),
                            _section('Pregled porudžbine', [
                              for (final line in lines)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(line),
                                ),
                              const Divider(),
                              if (giftWrap) Text(giftLine),
                              Text('Poštarina: ${widget.shipping}'),
                              Text(
                                'Ukupno: $total',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ]),
                            if (failed)
                              const Text(
                                'Čuvanje nije uspelo. Pokušaj ponovo.',
                              ),
                            if (lines.length != items.length)
                              const Text(
                                'Ukloni nedostupne proizvode iz korpe.',
                              ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed:
                                  saving ||
                                      lines.isEmpty ||
                                      lines.length != items.length
                                  ? null
                                  : () => _confirm(lines),
                              child: Text(
                                saving ? 'Čuvanje…' : 'Sačuvaj porudžbinu',
                              ),
                            ),
                            TextButton(
                              onPressed: saving
                                  ? null
                                  : () => Navigator.pop(context),
                              child: const Text('Nazad u korpu'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
