import 'package:flutter/material.dart';

/// Message affiché quand une liste est vide ou qu'une erreur empêche de la
/// charger. Les [actions] permettent de proposer quoi faire ensuite.
class EtatVide extends StatelessWidget {
  const EtatVide({
    super.key,
    required this.icone,
    required this.titre,
    this.message,
    this.actions = const [],
  });

  final IconData icone;
  final String titre;
  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              titre,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 24),
              for (final action in actions) ...[
                action,
                const SizedBox(height: 8),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
