import 'package:flutter/material.dart';
import 'package:cherrywear/services/assets_manager.dart';
import 'package:cherrywear/widgets/subtitle_text.dart';
import 'package:cherrywear/widgets/title_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSelectCategory});

  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Otvori meni',
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: Icon(Icons.menu_rounded, color: primary),
        ),
        title: Row(
          children: [
            Image.asset(AssetsManager.logo, height: 36),
            const SizedBox(width: 8),
            const Text('Cherrywear'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitlesTextWidget(
                  label: 'Moda sa dozom slatkoće',
                  fontSize: 24,
                  color: primary,
                ),
                const SizedBox(height: 10),
                const SubtitleTextWidget(
                  label:
                      'Nekad dan počne na pilatesu, a završi se dugom '
                      'šetnjom sa drugaricama. Za takve dane stvaramo '
                      'Cherrywear komplete u kojima se lako krećeš i osećaš '
                      'lepo. Prepoznaćeš ih po našem omiljenom detalju '
                      '– malim višnjama.',
                  fontSize: 16,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          AssetsManager.activewear,
                          semanticLabel: 'Višnja u sivom Cherrywear kompletu',
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitlesTextWidget(
                            label: 'Upoznaj Višnju',
                            color: primary,
                          ),
                          const SizedBox(height: 8),
                          const SubtitleTextWidget(
                            label:
                                'Višnja je mlada studentkinja koja između '
                                'predavanja i ispita gradi svoj brend. '
                                'Za Cherrywear bira ono što bi i sama rado '
                                'nosila. A kroz male višnje na kompletima '
                                'poklanja ti i delić svog imena.',
                            fontSize: 15,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                PopupMenuButton<String>(
                  tooltip: 'Izaberi kategoriju',
                  position: PopupMenuPosition.under,
                  onSelected: onSelectCategory,
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'Sve', child: Text('Svi proizvodi')),
                    PopupMenuItem(value: 'Kompleti', child: Text('Kompleti')),
                    PopupMenuItem(value: 'Futrole', child: Text('Futrole')),
                    PopupMenuItem(value: 'Neseseri', child: Text('Neseseri')),
                  ],
                  child: Ink(
                    decoration: ShapeDecoration(
                      color: primary,
                      shape: const StadiumBorder(),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Istraži kolekciju',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                TitlesTextWidget(label: 'Uskoro u ponudi', color: primary),
                const SizedBox(height: 6),
                const SubtitleTextWidget(label: 'Cherrywear neseseri'),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    AssetsManager.neseseri,
                    width: double.infinity,
                    semanticLabel: 'Neseseri u različitim dezenima',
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
