String formatRsd(num amount) {
  final formatted = amount
      .toStringAsFixed(0)
      .replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (match) => '${match[1]}.',
      );
  return '$formatted RSD';
}

int parseRsd(String price) =>
    int.parse(price.replaceAll('.', '').replaceAll(' RSD', ''));
const shippingThreshold = 6000;
int shippingCost(num subtotal) =>
    subtotal > shippingThreshold || subtotal == 0 ? 0 : 300;
