/// Prépare la photo d'un ticket avant l'envoi à l'IA.
///
/// La photo reste en mémoire : elle n'est jamais écrite dans Firestore ni
/// envoyée ailleurs qu'au service de lecture. La compression réduit la quantité
/// de données transmises et accélère la réponse.
library;

import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Photo prête à être envoyée : octets et type MIME.
class ImageTicket {
  const ImageTicket({required this.octets, required this.mimeType});

  final Uint8List octets;
  final String mimeType;
}

/// Lit [fichier], le compresse en JPEG (environ 1280 px, qualité 80) et renvoie
/// les octets à envoyer. En cas d'échec de la compression, renvoie l'original.
Future<ImageTicket> preparerImageTicket(XFile fichier) async {
  final brut = await fichier.readAsBytes();
  try {
    final compresse = await FlutterImageCompress.compressWithList(
      brut,
      minWidth: 1280,
      minHeight: 1280,
      quality: 80,
      format: CompressFormat.jpeg,
    );
    if (compresse.isNotEmpty) {
      return ImageTicket(octets: compresse, mimeType: 'image/jpeg');
    }
  } catch (_) {
    // Certaines plateformes (web, formats exotiques) ne savent pas compresser :
    // on envoie alors la photo d'origine.
  }
  return ImageTicket(octets: brut, mimeType: _typeMime(fichier));
}

String _typeMime(XFile fichier) {
  final type = fichier.mimeType;
  if (type != null && type.startsWith('image/')) return type;

  final nom = fichier.name.toLowerCase();
  if (nom.endsWith('.png')) return 'image/png';
  if (nom.endsWith('.webp')) return 'image/webp';
  if (nom.endsWith('.heic') || nom.endsWith('.heif')) return 'image/heic';
  return 'image/jpeg';
}
