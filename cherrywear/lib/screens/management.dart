import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/account_session.dart';
import '../providers/products_provider.dart';
import '../services/local_orders.dart';

Future<String?> _pick() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1200,
    maxHeight: 1200,
    imageQuality: 78,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.length > 1500000) throw Exception();
  final image = await ui.instantiateImageCodec(bytes);
  image.dispose();
  return base64Encode(bytes);
}

Future<void> _run(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Izmena nije sačuvana. Proverite podatke i pokušajte ponovo.',
          ),
        ),
      );
    }
  }
}

Future<bool> _confirm(BuildContext context, String title) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Obrisati $title?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Odustani'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Obriši'),
          ),
        ],
      ),
    ) ??
    false;

class ManageProducts extends StatelessWidget {
  const ManageProducts({super.key});
  @override
  Widget build(BuildContext context) {
    final session = context.watch<AccountSession>();
    if (!session.canEditProducts) return const Scaffold();
    final owner = session.role == Role.owner;
    final store = context.watch<ProductsProvider>();
    final products = store.getProducts;
    void edit([ProductModel? product]) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => _Editor(product: product)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Proizvodi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(),
        icon: const Icon(Icons.add),
        label: const Text('Dodaj proizvod'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
        itemCount: products.length,
        itemBuilder: (context, i) {
          final p = products[i];
          final id = p.productId;
          return Card(
            child: Column(
              children: [
                ListTile(
                  leading: Image(
                    image: shopImage(p.productImage),
                    width: 48,
                    fit: BoxFit.cover,
                  ),
                  title: Text(p.productTitle),
                  subtitle: Text('${p.productCategory} · ${p.productPrice}'),
                  trailing: IconButton(
                    tooltip: 'Izmeni proizvod',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => edit(p),
                  ),
                ),
                if (owner)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: Text('Na stanju: ${store.stock(id)}'),
                        onPressed: () => _run(context, () async {
                          final count = await showDialog<int>(
                            context: context,
                            builder: (ctx) {
                              final key = GlobalKey<FormState>();
                              int? value;
                              return AlertDialog(
                                title: Text(p.productTitle),
                                content: Form(
                                  key: key,
                                  child: TextFormField(
                                    initialValue: store.stock(id).toString(),
                                    keyboardType: TextInputType.number,
                                    autofocus: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Količina na stanju',
                                    ),
                                    validator: (s) {
                                      value = int.tryParse(s ?? '');
                                      return value == null || value! < 0
                                          ? 'Unesite ceo broj od 0 naviše.'
                                          : null;
                                    },
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Odustani'),
                                  ),
                                  FilledButton(
                                    onPressed: () {
                                      if (key.currentState!.validate()) {
                                        Navigator.pop(ctx, value);
                                      }
                                    },
                                    child: const Text('Sačuvaj'),
                                  ),
                                ],
                              );
                            },
                          );
                          if (count != null) await store.setStock(id, count);
                        }),
                      ),
                      IconButton(
                        tooltip: 'Obriši proizvod',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _run(context, () async {
                          if (await _confirm(context, p.productTitle)) {
                            await store.deleteProduct(id);
                          }
                        }),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Editor extends StatefulWidget {
  const _Editor({this.product});
  final ProductModel? product;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final form = GlobalKey<FormState>();
  late final p = widget.product;
  late String category = p?.productCategory ?? 'Kompleti';
  late List<String> images = p?.images ?? [];
  String name = '', price = '';
  bool busy = false;
  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    if (images.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Dodajte sliku proizvoda.')));
      return;
    }
    form.currentState!.save();
    setState(() => busy = true);
    await _run(context, () async {
      await context.read<ProductsProvider>().saveProduct(
        ProductModel(
          productId:
              p?.productId ?? DateTime.now().microsecondsSinceEpoch.toString(),
          productTitle: name,
          productCategory: category,
          productPrice: '$price RSD',
          images: images,
          rating: p?.rating,
          reviewCount: p?.reviewCount ?? 0,
        ),
      );
      if (mounted) Navigator.pop(context);
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(p == null ? 'Dodaj proizvod' : 'Izmeni proizvod'),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (images.isNotEmpty)
            Image(image: shopImage(images.first), height: 160),
          OutlinedButton.icon(
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(
              images.isEmpty ? 'Dodaj sliku' : 'Zameni naslovnu sliku',
            ),
            onPressed: () => _run(context, () async {
              final image = await _pick();
              if (image != null && mounted) {
                setState(() => images = [image, ...images.skip(1)]);
              }
            }),
          ),
          TextFormField(
            initialValue: p?.productTitle,
            decoration: const InputDecoration(labelText: 'Naziv'),
            maxLength: 70,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Unesite naziv.' : null,
            onSaved: (v) => name = v!.trim(),
          ),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(labelText: 'Kategorija'),
            items: [
              for (final c in ['Kompleti', 'Futrole', 'Neseseri'])
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) => category = v!,
          ),
          TextFormField(
            initialValue: p?.productPrice
                .replaceAll(' RSD', '')
                .replaceAll('.', ''),
            decoration: const InputDecoration(labelText: 'Cena u dinarima'),
            keyboardType: TextInputType.number,
            maxLength: 8,
            validator: (v) => RegExp(r'^[1-9][0-9]*$').hasMatch(v ?? '')
                ? null
                : 'Unesite pozitivnu cenu bez tačaka.',
            onSaved: (v) => price = v!.replaceAllMapped(
              RegExp(r'(\d)(?=(\d{3})+$)'),
              (m) => '${m[1]}.',
            ),
          ),
          if (p == null)
            const Text(
              'Novi proizvod će biti dostupan za kupovinu kada vlasnik unese zalihe.',
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: busy ? null : save,
            child: const Text('Sačuvaj'),
          ),
        ],
      ),
    ),
  );
}

class ManageBanners extends StatelessWidget {
  const ManageBanners({super.key});
  @override
  Widget build(BuildContext context) {
    final session = context.watch<AccountSession>();
    if (!session.canDeleteBanners) {
      return const Scaffold();
    }
    final store = context.watch<ProductsProvider>();
    final images = store.banners;
    return Scaffold(
      appBar: AppBar(title: const Text('Baneri')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Baneri se smenjuju na početnoj stranici svakih 5 sekundi. Izaberite široku sliku do 1,5 MB.',
          ),
          const SizedBox(height: 16),
          if (session.role == Role.admin)
            FilledButton.icon(
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Dodaj baner'),
              onPressed: () => _run(context, () async {
                final image = await _pick();
                if (image != null) await store.addBanner(image);
              }),
            ),
          for (int i = 0; i < images.length; i++)
            Card(
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 2.3,
                    child: Image(image: shopImage(images[i])),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Obriši baner'),
                    onPressed: () => _run(context, () async {
                      if (await _confirm(context, 'baner')) {
                        await store.deleteBanner(i);
                      }
                    }),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ManageOrders extends StatefulWidget {
  const ManageOrders({super.key});
  @override
  State<ManageOrders> createState() => _ManageOrdersState();
}

class _ManageOrdersState extends State<ManageOrders> {
  late final session = context.read<AccountSession>();
  late var orders = LocalOrders.all(session);
  @override
  Widget build(BuildContext context) {
    if (context.watch<AccountSession>().role != Role.owner) {
      return const Scaffold();
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Sve porudžbine')),
      body: FutureBuilder(
        future: orders,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Greška pri učitavanju.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.requireData;
          if (list.isEmpty) {
            return const Center(child: Text('Još nema porudžbina.'));
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final entry = list[i];
              final o = entry.order;
              final date = o.created;
              return Card(
                child: ExpansionTile(
                  key: ValueKey((entry.email, date)),
                  title: Text(entry.email),
                  subtitle: Text(
                    '${date.day}.${date.month}.${date.year}. · ${o.total} · ${o.status}',
                  ),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  childrenPadding: const EdgeInsets.all(16),
                  children: [
                    for (final line in o.items) Text(line),
                    if (o.delivery != null) Text(o.delivery!),
                    DropdownButtonFormField<String>(
                      initialValue: o.status,
                      decoration: const InputDecoration(
                        labelText: 'Status porudžbine',
                      ),
                      items: [
                        for (final s in LocalOrder.statuses)
                          DropdownMenuItem(value: s, child: Text(s)),
                      ],
                      onChanged: (value) => _run(context, () async {
                        try {
                          await LocalOrders.changeStatus(
                            session,
                            entry.email,
                            date,
                            value!,
                          );
                        } finally {
                          if (mounted) {
                            setState(() => orders = LocalOrders.all(session));
                          }
                        }
                      }),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
