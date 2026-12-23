import 'package:cherrywear/services/pricing.dart';
import 'package:cherrywear/models/order_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Club pogodnosti počinju posle 5 i 11 porudžbina', () {
    expect(const ClubPrice(5000, 4).total, 5300);
    expect(const ClubPrice(5000, 5).total, 5000);
    expect(const ClubPrice(5000, 10).total, 5000);
    expect(const ClubPrice(5000, 11).total, 4500);
    expect(const ClubPrice(6100, 0).shipping, 0);
  });
  test('Porudžbina čuva veličine, obračunava poklon i poštarinu', () {
    final order = OrdersModel.fromMap('one', {
      'userId': 'ana',
      'userEmail': 'ana@example.org',
      'orderDate': Timestamp.now(),
      'delivery': 'Ana',
      'payment': 'Gotovina pouzećem',
      'status': 'U obradi',
      'giftWrap': true,
      'giftMessage': 'Srećno!',
      'lines': {
        'set': {
          'productTitle': 'Komplet',
          'productPrice': '2.500 RSD',
          'quantity': 2,
          'sizes': {'S': 1, 'M': 0, 'L': 1},
        },
        'bag': {
          'productTitle': 'Futrola',
          'productPrice': '1.000 RSD',
          'quantity': 1,
        },
      },
    });
    expect(order.quantities, {'set:S': 1, 'set:L': 1, 'bag': 1});
    expect(order.shipping, '300 RSD');
    expect(order.total, '6.500 RSD');
    expect(order.items.last, contains('Srećno!'));
  });
}
