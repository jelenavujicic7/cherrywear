import 'package:flutter/material.dart';

class SizeGuide extends StatelessWidget {
  const SizeGuide({super.key, this.selectedSize});

  final String? selectedSize;

  // Probni obimi tela u cm: grudi, struk i kukovi.
  static const measurements = {
    'S': ['82–86', '64–68', '90–94'],
    'M': ['87–91', '69–73', '95–99'],
    'L': ['92–96', '74–78', '100–104'],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    TableRow row(List<String> cells, {bool header = false}) {
      return TableRow(
        decoration: BoxDecoration(
          color: header
              ? primary
              : cells.first == selectedSize
              ? primary.withValues(alpha: 0.12)
              : theme.colorScheme.surface,
        ),
        children: [
          for (final cell in cells)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
              child: Text(
                cell,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: header ? Colors.white : theme.colorScheme.onSurface,
                  fontWeight: header || cells.first == selectedSize
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
        ],
      );
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Vodič za veličine',
                    style: theme.textTheme.titleLarge?.copyWith(color: primary),
                  ),
                ),
                IconButton(
                  tooltip: 'Zatvori vodič',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Text('Obimi tela u centimetrima (cm)'),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = MediaQuery.textScalerOf(context).scale(14) * 21;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: width > constraints.maxWidth
                        ? width
                        : constraints.maxWidth,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Table(
                        border: TableBorder(
                          horizontalInside: BorderSide(
                            color: theme.dividerColor,
                          ),
                        ),
                        children: [
                          row([
                            'Veličina',
                            'Grudi',
                            'Struk',
                            'Kukovi',
                          ], header: true),
                          for (final entry in measurements.entries)
                            row([entry.key, ...entry.value]),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            const SizedBox(height: 20),
            Text('Kako da se izmeriš?', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text(
              'Drži krojački metar vodoravno i bez zatezanja. Izmeri obim grudi i kukova na najširem delu, a struka na najužem.',
              style: TextStyle(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
