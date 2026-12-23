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

int loyaltyLevel(int orders) => orders < 5 ? 0 : (orders < 11 ? 1 : 2);

class ClubPrice {
  final num subtotal;
  final int previousOrders;
  const ClubPrice(this.subtotal, this.previousOrders);
  int get level => loyaltyLevel(previousOrders);
  int get shipping => level > 0 ? 0 : shippingCost(subtotal);
  int get discount => level == 2 ? (subtotal / 10).round() : 0;
  num get total => subtotal - discount + shipping;
  String get benefit => level == 2
      ? 'Cherry Queen · 10% popusta: −${formatRsd(discount)}'
      : 'Cherry Lover · Besplatna dostava';
}
