import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/modeles.dart';
import '../theme/app_theme.dart';

/// Affiche le code d'invitation du groupe, avec un QR code à scanner.
Future<void> afficherInvitation(BuildContext context, Groupe groupe) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Inviter des amis'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Partage ce code d’invitation :'),
              const SizedBox(height: 12),
              SelectableText(
                groupe.codeInvitation,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 6,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 16),
              Container(
                color: Palette.surface,
                padding: const EdgeInsets.all(8),
                // Taille fixe : AlertDialog mesure la taille intrinsèque de son
                // contenu, ce que le LayoutBuilder de QrImageView ne supporte
                // pas (exception « LayoutBuilder does not support returning
                // intrinsic dimensions »).
                child: SizedBox.square(
                  dimension: 200,
                  child: QrImageView(
                    data: groupe.codeInvitation,
                    size: 200,
                    backgroundColor: Palette.surface,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                groupe.nom,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('Copier le code'),
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: groupe.codeInvitation),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Code copié.')));
              }
            },
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      );
    },
  );
}
