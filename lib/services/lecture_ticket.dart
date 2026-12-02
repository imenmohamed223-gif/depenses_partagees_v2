/// Lecture d'un ticket de caisse avec Firebase AI Logic (Gemini).
///
/// La clé du service Gemini n'est jamais dans l'application : Firebase AI Logic
/// s'appuie sur le projet Firebase et sur App Check. La photo est envoyée en
/// mémoire, uniquement pour la lecture, et n'est jamais enregistrée.
library;

import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../models/modeles.dart';
import '../models/ticket.dart';

/// Erreur lisible par l'utilisateur pendant la lecture du ticket.
class LectureTicketException implements Exception {
  const LectureTicketException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service d'IA : envoie la photo du ticket et renvoie un [TicketLu] vérifié.
class LectureTicketService {
  LectureTicketService({
    FirebaseAI? ia,
    this.delai = const Duration(seconds: 30),
    this.attentesEntreEssais = const [Duration(seconds: 2), Duration(seconds: 5)],
  }) : _ia = ia ?? FirebaseAI.googleAI();

  final FirebaseAI _ia;

  /// Délai maximal d'un essai.
  final Duration delai;

  /// Pauses avant chaque nouvel essai quand le service est momentanément
  /// indisponible (503, surcharge, délai dépassé). Sa longueur donne le nombre
  /// d'essais supplémentaires.
  final List<Duration> attentesEntreEssais;

  /// Modèle Gemini utilisé par Firebase AI Logic.
  ///
  /// Choix mesuré le 19/11/2026 sur un ticket de 9 articles : la version
  /// « lite » lit le ticket exactement en 2 s environ, alors que
  /// gemini-3.8-flash ne répondait pas en 90 s (et gemini-2.5-flash n'est plus
  /// proposé aux nouveaux projets). Un autre modèle peut être choisi au
  /// lancement : `flutter run --dart-define=MODELE_IA=nom-du-modele`.
  static const String modele = String.fromEnvironment(
    'MODELE_IA',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  /// Consigne donnée au modèle : catégories autorisées et format imposé.
  static String get consigne {
    final categories = libellesCategories.keys.join(', ');
    return '''
Tu lis la photo d'un ticket de caisse tunisien.
Réponds uniquement avec un objet JSON valide, sans texte autour, au format :
{"commerce": "nom du commerce", "date": "AAAA-MM-JJ", "total": 47.350, "devise": "TND", "categorie": "courses", "lignes": [{"libelle": "article", "montant": 8.400}]}

Règles :
- tous les montants sont en dinars, avec exactement 3 décimales ;
- la date est au format AAAA-MM-JJ et ne peut pas être dans le futur ;
  aujourd'hui nous sommes le ${_aujourdHui()} : lis l'année écrite sur le
  ticket, sans la deviner (un ticket est en général récent) ;
- la catégorie doit être l'une de : $categories ;
- le total est le montant total payé, toutes taxes comprises ;
- mets une ligne par article lisible ;
- n'invente aucun montant : si une valeur est illisible, laisse-la absente.
''';
  }

  static final Schema _schemaTicket = Schema.object(
    properties: {
      'commerce': Schema.string(description: 'Nom du commerce'),
      'date': Schema.string(description: 'Date au format AAAA-MM-JJ'),
      'total': Schema.number(description: 'Total payé, en dinars'),
      'devise': Schema.string(description: 'Devise ISO, TND par défaut'),
      'categorie': Schema.enumString(
        enumValues: libellesCategories.keys.toList(),
        description: 'Catégorie de la dépense',
      ),
      'lignes': Schema.array(
        items: Schema.object(
          properties: {
            'libelle': Schema.string(description: 'Nom de l’article'),
            'montant': Schema.number(
              description: 'Montant de la ligne, en dinars',
            ),
          },
          propertyOrdering: const ['libelle', 'montant'],
        ),
        description: 'Articles lus sur le ticket',
      ),
    },
    propertyOrdering: const [
      'commerce',
      'date',
      'total',
      'devise',
      'categorie',
      'lignes',
    ],
  );

  /// Lit [image] et renvoie un ticket vérifié, ou lève une
  /// [LectureTicketException] avec un message en français.
  Future<TicketLu> lireTicket(
    Uint8List image, {
    String mimeType = 'image/jpeg',
  }) async {
    final modeleIA = _ia.generativeModel(
      model: modele,
      systemInstruction: Content.system(consigne),
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _schemaTicket,
        temperature: 0.1,
        // Pas de thinkingConfig : le niveau MINIMAL est refusé par l'API
        // (400 INVALID_ARGUMENT) et le modèle « lite » répond déjà vite.
        maxOutputTokens: 4096,
      ),
    );

    final chrono = Stopwatch()..start();
    debugPrint(
      'LectureTicket : envoi de ${(image.length / 1024).round()} Ko '
      '($mimeType) au modèle $modele',
    );
    final contenu = [
      Content.multi([
        const TextPart('Lis le ticket sur cette photo.'),
        InlineDataPart(mimeType, image),
      ]),
    ];
    try {
      final reponse = await _genererAvecEssais(modeleIA, contenu, chrono);

      final texte = reponse.text;
      debugPrint(
        'LectureTicket : ${chrono.elapsedMilliseconds} ms, '
        'jetons=${reponse.usageMetadata?.totalTokenCount}, '
        'fin=${reponse.candidates.firstOrNull?.finishReason} '
        'réponse=$texte',
      );
      if (texte == null || texte.trim().isEmpty) {
        throw const LectureTicketException(
          'L’IA n’a renvoyé aucun texte. Réessaie ou saisis la dépense à la '
          'main.',
        );
      }

      final Object? decode = jsonDecode(extraireJson(texte));
      if (decode is! Map<String, dynamic>) {
        throw const LectureTicketException(
          'La réponse de l’IA n’est pas un objet JSON.',
        );
      }
      return TicketLu.depuisJson(decode);
    } on LectureTicketException {
      rethrow;
    } on TimeoutException {
      debugPrint('LectureTicket : délai dépassé après '
          '${chrono.elapsedMilliseconds} ms');
      throw const LectureTicketException(
        'Le service d’IA met trop de temps à répondre. Réessaie ou saisis la '
        'dépense à la main.',
      );
    } on FormatException catch (e) {
      debugPrint('LectureTicket : format invalide : $e');
      throw const LectureTicketException(
        'Le ticket n’a pas pu être lu correctement. Réessaie avec une photo '
        'plus nette ou saisis la dépense à la main.',
      );
    } on ServiceApiNotEnabled {
      throw const LectureTicketException(
        'Firebase AI Logic n’est pas activé pour ce projet Firebase. Active-le '
        'dans la console, puis réessaie.',
      );
    } on QuotaExceeded {
      throw const LectureTicketException(
        'Le quota gratuit de l’IA est épuisé. Réessaie plus tard ou saisis la '
        'dépense à la main.',
      );
    } on UnsupportedUserLocation {
      throw const LectureTicketException(
        'Le service d’IA n’est pas disponible dans cette région. Saisis la '
        'dépense à la main.',
      );
    } on FirebaseAIException catch (e) {
      debugPrint('LectureTicket : Firebase AI : ${e.runtimeType} : $e');
      if (estErreurTemporaire(e)) {
        throw const LectureTicketException(
          'Le service d’IA est surchargé en ce moment. Réessaie dans quelques '
          'minutes ou saisis la dépense à la main.',
        );
      }
      // Sur le web, une API désactivée ou un jeton App Check refusé arrive en
      // simple « Permission denied » (403) au lieu de ServiceApiNotEnabled.
      if (e.message.toLowerCase().contains('permission denied')) {
        throw const LectureTicketException(
          'Accès à l’IA refusé : vérifie que Firebase AI Logic est activé pour '
          'ce projet et que l’application est autorisée par App Check.',
        );
      }
      throw const LectureTicketException(
        'Le service d’IA a refusé la demande. Réessaie ou saisis la dépense à '
        'la main.',
      );
    } catch (e, pile) {
      debugPrint('LectureTicket : erreur inattendue : ${e.runtimeType} : $e\n'
          '$pile');
      throw const LectureTicketException(
        'Lecture du ticket impossible. Vérifie ta connexion puis réessaie, ou '
        'saisis la dépense à la main.',
      );
    }
  }

  /// Appelle le modèle, et réessaie après une courte pause si le service est
  /// momentanément indisponible (503, surcharge) ou trop lent.
  Future<GenerateContentResponse> _genererAvecEssais(
    GenerativeModel modeleIA,
    List<Content> contenu,
    Stopwatch chrono,
  ) async {
    for (var essai = 0; ; essai++) {
      try {
        return await modeleIA.generateContent(contenu).timeout(delai);
      } catch (e) {
        final temporaire = e is TimeoutException || estErreurTemporaire(e);
        if (!temporaire || essai >= attentesEntreEssais.length) rethrow;
        final pause = attentesEntreEssais[essai];
        debugPrint(
          'LectureTicket : essai ${essai + 1} échoué après '
          '${chrono.elapsedMilliseconds} ms (${e.runtimeType} : $e), '
          'nouvel essai dans ${pause.inSeconds} s',
        );
        await Future<void>.delayed(pause);
      }
    }
  }
}

/// Date du jour au format AAAA-MM-JJ, donnée au modèle pour qu'il ne se
/// trompe pas d'année (il a lu « 2024 » sur un ticket daté de 2026).
String _aujourdHui() {
  final d = DateTime.now();
  String deux(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${deux(d.month)}-${deux(d.day)}';
}

/// Vrai si [erreur] signale une indisponibilité passagère du service d'IA
/// (HTTP 503, modèle surchargé…) : il vaut alors la peine de réessayer.
bool estErreurTemporaire(Object erreur) {
  if (erreur is! FirebaseAIException) return false;
  final message = erreur.message.toLowerCase();
  return const [
    '503',
    'unavailable',
    'overloaded',
    'high demand',
    'try again later',
  ].any(message.contains);
}

/// Extrait l'objet JSON d'une réponse qui pourrait être entourée de texte ou
/// de balises Markdown.
String extraireJson(String texte) {
  final nettoye = texte.trim();
  final debut = nettoye.indexOf('{');
  final fin = nettoye.lastIndexOf('}');
  if (debut < 0 || fin <= debut) {
    throw const FormatException('Réponse JSON absente.');
  }
  return nettoye.substring(debut, fin + 1);
}
