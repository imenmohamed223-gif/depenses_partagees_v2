import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/code_invitation.dart';
import '../theme/app_theme.dart';

/// Scanne le QR code d'invitation et renvoie le code du groupe (F2).
///
/// L'écran ne connaît pas Firestore : il se contente de rendre un code valide
/// à l'écran « Mes groupes », qui effectue ensuite l'adhésion.
class ScannerInvitationScreen extends StatefulWidget {
  const ScannerInvitationScreen({super.key});

  @override
  State<ScannerInvitationScreen> createState() =>
      _ScannerInvitationScreenState();
}

class _ScannerInvitationScreenState extends State<ScannerInvitationScreen> {
  final _controleur = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _traite = false;
  String? _erreur;

  Future<void> _detecter(BarcodeCapture capture) async {
    if (_traite) return;

    for (final barcode in capture.barcodes) {
      final valeur = barcode.rawValue;
      if (valeur == null) continue;

      final code = normaliserCode(valeur);
      if (!codeInvitationValide(code)) {
        if (mounted) {
          setState(
            () => _erreur =
                'Ce QR code ne contient pas un code d’invitation valide.',
          );
        }
        return;
      }

      _traite = true;
      await _controleur.stop();
      if (mounted) Navigator.of(context).pop(code);
      return;
    }
  }

  Future<void> _basculerTorche() async {
    try {
      await _controleur.toggleTorch();
    } catch (_) {
      // Certains appareils ou navigateurs n'exposent pas la torche.
    }
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Palette.cameraFond,
      appBar: AppBar(
        title: const Text('Scanner le QR code'),
        actions: [
          IconButton(
            tooltip: 'Torche',
            icon: const Icon(Icons.flashlight_on),
            onPressed: _basculerTorche,
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controleur,
            onDetect: _detecter,
            errorBuilder: (context, erreur) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.no_photography,
                        color: Palette.cameraTexte,
                        size: 56,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Impossible d’ouvrir la caméra.',
                        style: TextStyle(
                          color: Palette.cameraTexte,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Autorise la caméra ou utilise la saisie manuelle du '
                        'code depuis l’écran précédent.\n\n${erreur.errorCode}',
                        style: const TextStyle(
                          color: Palette.cameraTexteSecondaire,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.keyboard),
                        label: const Text('Saisir le code à la main'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 4,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Palette.cameraVoile,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _erreur ??
                      'Place le QR code d’invitation dans le cadre. '
                          'Le code est détecté automatiquement.',
                  style: const TextStyle(color: Palette.cameraTexte),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
