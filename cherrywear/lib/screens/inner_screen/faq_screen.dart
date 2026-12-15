import 'package:flutter/material.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  static const questions = [
    (
      'Kako da izaberem veličinu kompleta?',
      'Na stranici kompleta postoji „Vodič za veličine“. Tamo možeš da vidiš kako se mere grudi, struk i kukovi. ',
    ),
    (
      'Koliko košta poštarina?',
      'Za proizvode u vrednosti do 6.000 RSD poštarina je 300 RSD. Za iznose preko 6.000 RSD poštarina je na naš račun.',
    ),
    (
      'Da li je moguća zamena ukoliko nam veličina ne odgovara?',
      'Naravno, ukoliko je proizvod neoštećen zamena je moguća',
    ),
    (
      'Da li podržavate povrat novca, ukoliko nam se proizvod ne dopada?',
      'Da, povrat je moguće ostvariti najkasnije 3 dana od kada paket stigne. Proizvod mora biti upotpunosti očuvan, i troškove poštarine snosi kupac',
    ),
    (
      'Da li je moguće lično preuzimanje proizvoda',
      'Da, lično preuzimanje je moguće ukoliko se nalazite u Novom Sadu, na adresi koju možete pogledati u odeljku Adresa.'
    )
  ];

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Često postavljana pitanja'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final (question, answer) in questions)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      key: PageStorageKey(question),
                      title: Text(question),
                      textColor: primary,
                      iconColor: primary,
                      collapsedIconColor: primary,
                      shape: const Border(),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                      children: [
                        Text(answer, style: const TextStyle(height: 1.5)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
