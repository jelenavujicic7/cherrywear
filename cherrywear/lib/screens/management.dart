import '../providers/order_provider.dart';

import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/account_session.dart';
import '../providers/products_provider.dart';
import '../services/local_orders.dart';

Future<String?> _pick({bool product = false}) async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1200,
    maxHeight: 1200,
    imageQuality: 78,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  // One banner or a gallery of four product images must fit in one document.
  final limit = product ? 165000 : 690000;
  for (final side in [if (!product) 1200, 720, 480, 320, 192]) {
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(bytes),
      getTargetSize: (width, height) {
        final scale = (side / (width > height ? width : height)).clamp(
          0.0,
          1.0,
        );
        return ui.TargetImageSize(
          width: (width * scale).round().clamp(1, side),
          height: (height * scale).round().clamp(1, side),
        );
      },
    );
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        if (bytes.length <= limit) return base64Encode(bytes);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        if (png != null && png.lengthInBytes <= limit) {
          return base64Encode(
            png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
          );
        }
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }
  throw const FormatException('Izaberite manju fotografiju.');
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

class _SizeStockFields extends StatefulWidget {
  const _SizeStockFields(this.counts);
  final Map<String, int> counts;
  @override
  State<_SizeStockFields> createState() => _SizeStockFieldsState();
}

class _SizeStockFieldsState extends State<_SizeStockFields> {
  @override
  Widget build(BuildContext context) {
    final total = widget.counts.values.fold<int>(0, (a, b) => a + b);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final size in ProductsProvider.setSizes)
          TextFormField(
            key: ValueKey(size),
            initialValue: widget.counts[size].toString(),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Količina za $size'),
            validator: (v) {
              if (!RegExp(r'^[0-9]{1,8}$').hasMatch(v ?? '')) {
                return 'Unesite ceo broj od 0 do 99999999.';
              }
              if (total > 99999999) return 'Ukupno najviše 99999999 komada.';
              return null;
            },
            onChanged: (v) =>
                setState(() => widget.counts[size] = int.tryParse(v) ?? 0),
          ),
        const SizedBox(height: 12),
        Text('Ukupno: $total', style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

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
                  subtitle: Text(
                    [
                      '${p.productCategory} · ${p.productPrice}',
                      if (p.hasSizes)
                        [
                          for (final size in ProductsProvider.setSizes)
                            '$size: ${store.stock(id, size: size)}',
                        ].join('   '),
                    ].join('\n'),
                  ),
                  trailing: IconButton(
                    tooltip: 'Izmeni proizvod',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => edit(p),
                  ),
                ),
                if (!owner)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text('Na stanju: ${store.stock(id)}'),
                  ),
                if (owner)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: Text('Na stanju: ${store.stock(id)}'),
                        onPressed: () => _run(context, () async {
                          if (p.hasSizes) {
                            final counts = {
                              for (final size in ProductsProvider.setSizes)
                                size: store.stock(id, size: size),
                            };
                            final key = GlobalKey<FormState>();
                            final save = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                scrollable: true,
                                title: Text(p.productTitle),
                                content: Form(
                                  key: key,
                                  child: _SizeStockFields(counts),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Odustani'),
                                  ),
                                  FilledButton(
                                    onPressed: () {
                                      if (key.currentState!.validate()) {
                                        Navigator.pop(ctx, true);
                                      }
                                    },
                                    child: const Text('Sačuvaj'),
                                  ),
                                ],
                              ),
                            );
                            if (save == true) {
                              await store.setSizeStock(id, counts);
                            }
                            return;
                          }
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
                                    maxLength: 8,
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
  String name = '', price = '', description = '';
  int initialStock = 0;
  final initialSizes = ProductModel.splitStock(0);
  Future<void> pickProductImage({required bool replace}) async {
    final image = await _pick(product: true);
    if (!mounted || image == null || busy) return;
    setState(
      () => images = replace ? [image, ...images.skip(1)] : [...images, image],
    );
  }

  bool busy = false;
  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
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
          productDescription: description,
          productTitle: name,
          productCategory: category,
          productPrice: '$price RSD',
          images: images,
          rating: p?.rating,
          reviewCount: p?.reviewCount ?? 0,
        ),
        editing: p != null,
        initialStock: category == ProductsProvider.setsCategory
            ? 0
            : initialStock,
        initialSizes: p == null && category == ProductsProvider.setsCategory
            ? initialSizes
            : null,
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
    body: AbsorbPointer(
      absorbing: busy,
      child: Form(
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
              onPressed: () =>
                  _run(context, () => pickProductImage(replace: true)),
            ),
            if (images.isNotEmpty)
              Wrap(
                spacing: 8,
                children: [
                  for (int i = 0; i < images.length; i++)
                    Stack(
                      children: [
                        Image(
                          image: shopImage(images[i]),
                          width: 84,
                          height: 92,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: IconButton.filled(
                            tooltip: 'Ukloni sliku ${i + 1}',
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () => setState(
                              () => images = [...images]..removeAt(i),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            if (images.isNotEmpty && images.length < 4)
              TextButton.icon(
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Dodaj sliku u galeriju'),
                onPressed: () =>
                    _run(context, () => pickProductImage(replace: false)),
              ),
            TextFormField(
              initialValue: p?.productTitle,
              decoration: const InputDecoration(labelText: 'Naziv'),
              maxLength: 70,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Unesite naziv.' : null,
              onSaved: (v) => name = v!.trim(),
            ),
            TextFormField(
              initialValue: p?.productDescription,
              decoration: const InputDecoration(
                labelText: 'Opis proizvoda',
                hintText:
                    'Unesi opis koji će kupac videti na stranici proizvoda',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              maxLength: 1500,
              onSaved: (v) => description = v!.trim(),
            ),
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: const InputDecoration(labelText: 'Kategorija'),
              items: [
                for (final c in context.watch<ProductsProvider>().categories)
                  if (p == null ||
                      p!.hasSizes == (c == ProductsProvider.setsCategory))
                    DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => category = v!),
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
            if (p == null && context.watch<AccountSession>().role == Role.owner)
              if (category == ProductsProvider.setsCategory)
                _SizeStockFields(initialSizes)
              else
                TextFormField(
                  initialValue: '0',
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  decoration: const InputDecoration(
                    labelText: 'Početna količina',
                  ),
                  validator: (v) => RegExp(r'^[0-9]+$').hasMatch(v ?? '')
                      ? null
                      : 'Unesite ceo broj od 0 naviše.',
                  onSaved: (v) => initialStock = int.parse(v!),
                )
            else if (p == null)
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
          Text(
            session.role == Role.admin
                ? 'Baneri se smenjuju svakih 5 sekundi. Izaberite široku sliku. Preporučeni format je 1200 × 520 px.'
                : 'Baneri se smenjuju na početnoj stranici svakih 5 sekundi.',
          ),
          const SizedBox(height: 16),
          if (session.role == Role.admin)
            FilledButton.icon(
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Dodaj baner'),
              onPressed: store.savingBanner
                  ? null
                  : () => _run(context, () async {
                      final image = await _pick();
                      if (image != null) await store.addBanner(image);
                    }),
            ),
          if (store.savingBanner) const LinearProgressIndicator(),
          if (store.bannersFailed)
            TextButton(
              onPressed: () => store.fetchBanners(),
              child: const Text('Ponovi učitavanje banera'),
            )
          else if (images.isEmpty && !store.savingBanner)
            const Center(child: Text('Trenutno nema banera.')),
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
                    onPressed: store.savingBanner
                        ? null
                        : () => _run(context, () async {
                            final id = store.bannerId(i);
                            if (await _confirm(context, 'baner')) {
                              await store.deleteBanner(i, id: id);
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
  late final provider = context.read<OrderProvider?>();
  late var orders =
      provider
          ?.fetchOrder(all: true)
          .map(
            (rows) => rows.map((o) => (email: o.email, order: o)).toList(),
          ) ??
      LocalOrders.all(session).asStream();
  @override
  Widget build(BuildContext context) {
    if (context.watch<AccountSession>().role != Role.owner) {
      return const Scaffold();
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Sve porudžbine')),
      body: StreamBuilder(
        stream: orders,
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
                    Text('Poštarina: ${o.shipping}'),
                    if (o.payment != null) Text(o.payment!),
                    if (o.delivery != null) Text(o.delivery!),
                    DropdownButtonFormField<String>(
                      key: ValueKey((o.orderId, o.status)),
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
                          if (provider != null) {
                            await provider!.changeStatus(o.orderId, value!);
                            return;
                          }
                          await LocalOrders.changeStatus(
                            session,
                            entry.email,
                            date,
                            value!,
                          );
                        } finally {
                          if (mounted && provider == null) {
                            setState(
                              () =>
                                  orders = LocalOrders.all(session).asStream(),
                            );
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
