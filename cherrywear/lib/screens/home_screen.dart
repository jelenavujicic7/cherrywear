import 'package:flutter/material.dart';
import 'package:cherrywear/services/assets_manager.dart';
import 'package:cherrywear/widgets/subtitle_text.dart';
import 'package:cherrywear/widgets/title_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onShowProducts});

  final VoidCallback onShowProducts;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(AssetsManager.logo),
        ),
        title: const Text('Cherrywear'),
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
                  label: 'Nekad dan počne na pilatesu, a završi se dugom '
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
                            label: 'Višnja je mlada studentkinja koja između '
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
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onShowProducts,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    iconAlignment: IconAlignment.end,
                    label: const Text('Pogledaj proizvode'),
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
