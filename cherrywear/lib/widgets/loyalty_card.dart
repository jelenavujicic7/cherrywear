import 'package:flutter/material.dart';

class LoyaltyCard extends StatelessWidget {
  const LoyaltyCard({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      color: const Color(0xFFFFDFE8),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.local_florist_outlined, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cherry Blossom',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text('0/5 porudžbina'),
              const SizedBox(height: 6),
              const LinearProgressIndicator(
                value: 0,
                minHeight: 6,
                backgroundColor: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
              const SizedBox(height: 6),
              Text(
                'Još 5 do nivoa Cherry Lover',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pogledaj pogodnosti',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: primary,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, size: 18, color: primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
