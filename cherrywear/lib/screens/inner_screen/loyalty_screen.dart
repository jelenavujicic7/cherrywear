import 'package:flutter/material.dart';

class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key, required this.currentLevel});
  final int currentLevel;

  static const levels = [
    (
      Icons.local_florist_outlined,
      'Cherry Blossom',
      '0–4 porudžbine',
      'Početni nivo. Za porudžbine preko 6.000 RSD dostava je besplatna.',
    ),
    (
      Icons.favorite_outline_rounded,
      'Cherry Lover',
      '5–10 porudžbina',
      'Besplatna dostava bez obzira na iznos kupovine.',
    ),
    (
      Icons.workspace_premium_outlined,
      'Cherry Queen',
      '11 i više porudžbina',
      'Besplatna dostava i 10% popusta na svaku kupovinu.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final orderedLevels = [
      (currentLevel, levels[currentLevel]),
      ...levels.indexed.where((entry) => entry.$1 != currentLevel),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('CherryWear Club')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Pogodnosti članstva',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: primary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Svaka uspešna porudžbina računa se jednom, bez obzira na broj artikala.',
                ),
                const SizedBox(height: 20),
                for (final (index, (icon, name, range, benefit))
                    in orderedLevels)
                  Card(
                    elevation: 0,
                    color: index == currentLevel
                        ? const Color(0xFFFFDFE8)
                        : Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(icon, color: primary, size: 30),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (index == currentLevel)
                                      Text(
                                        'Tvoj nivo',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(color: primary),
                                      ),
                                    Text(
                                      name,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      range,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(benefit),
                        ],
                      ),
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
