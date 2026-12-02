import 'package:flutter/material.dart';

/// Palette pastel « lavande / menthe / pêche » de l'application.
///
/// Toutes les couleurs de l'interface sont centralisées ici. Les écrans et les
/// widgets n'ont plus à coder de couleur en dur : ils utilisent soit les rôles
/// de [ColorScheme] (`Theme.of(context).colorScheme`), soit ces constantes.
abstract final class Palette {
  // --- Couleurs de marque -------------------------------------------------
  static const Color primaire = Color(0xFF8B7CF6);
  static const Color primaireClair = Color(0xFFE9E5FF);
  static const Color secondaire = Color(0xFF6FCFAE);
  static const Color secondaireFonce = Color(0xFF1F7A5C);
  static const Color tertiaire = Color(0xFFFFB59E);

  // --- Fonds et surfaces --------------------------------------------------
  static const Color fond = Color(0xFFF8F7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color bordure = Color(0xFFECE9FB);
  static const Color bordureForte = Color(0xFFCFC9E6);

  // --- Textes -------------------------------------------------------------
  static const Color texte = Color(0xFF2B2A3A);
  static const Color texteSecondaire = Color(0xFF6E6B85);

  // --- Soldes -------------------------------------------------------------
  static const Color soldePositif = Color(0xFF2E9E7A);
  static const Color soldePositifFond = Color(0xFFDDF6EC);
  static const Color soldeNegatif = Color(0xFFD9576B);
  static const Color soldeNegatifFond = Color(0xFFFDE4E8);
  static const Color soldeNul = Color(0xFF8E8BA3);

  // --- États --------------------------------------------------------------
  static const Color erreur = Color(0xFFD9576B);
  static const Color erreurFonce = Color(0xFF9E2B3C);
  static const Color avertissement = Color(0xFFE8A33D);
  static const Color avertissementFond = Color(0xFFFFF1D6);
  static const Color avertissementTexte = Color(0xFF7A5417);

  // --- Écran caméra (surface volontairement sombre, hors thème) -----------
  static const Color cameraFond = Color(0xFF000000);
  static const Color cameraVoile = Color(0x8A000000);
  static const Color cameraTexte = Color(0xFFFFFFFF);
  static const Color cameraTexteSecondaire = Color(0xB3FFFFFF);

  // --- Thème sombre -------------------------------------------------------
  static const Color fondSombre = Color(0xFF1E1B2E);
  static const Color surfaceSombre = Color(0xFF2A2640);
  static const Color surfaceHauteSombre = Color(0xFF322D4D);
  static const Color bordureSombre = Color(0xFF3A3556);
  static const Color bordureForteSombre = Color(0xFF4B4570);
  static const Color texteSombre = Color(0xFFEDEBF7);
  static const Color texteSecondaireSombre = Color(0xFFA9A4C4);
  static const Color primaireClairSombre = Color(0xFF322C55);
  static const Color soldePositifSombre = Color(0xFF5FD3A8);
  static const Color soldeNegatifSombre = Color(0xFFFF8A9A);
}

/// Fonds pastel utilisés pour les avatars (initiales des membres et groupes).
const List<Color> _pastelsAvatars = [
  Color(0xFFE9E5FF), // lavande
  Color(0xFFDDF6EC), // menthe
  Color(0xFFFFE3D8), // pêche
  Color(0xFFE3EDFF), // bleu ciel
  Color(0xFFFDE8F3), // rose
  Color(0xFFFFF3D6), // jaune doux
];

/// Couleur d'avatar stable pour une clé (nom, uid…) : la même clé donne
/// toujours la même pastille.
Color couleurAvatar(String cle) {
  if (cle.isEmpty) return _pastelsAvatars.first;
  final somme = cle.codeUnits.fold<int>(0, (total, code) => total + code);
  return _pastelsAvatars[somme % _pastelsAvatars.length];
}

/// Couleurs stables pour reconnaître une catégorie d'un graphique à l'autre.
const Map<String, Color> couleursCategories = {
  'courses': Color(0xFFA5B4FC),
  'restauration': Color(0xFFFDBA9B),
  'transport': Color(0xFF93C5FD),
  'logement': Color(0xFFC4B5FD),
  'factures': Color(0xFFFDE68A),
  'loisirs': Color(0xFFF9A8D4),
  'autre': Color(0xFFCBD5E1),
};

/// Couleur d'une catégorie, avec un repli neutre pour les catégories inconnues.
Color couleurCategorie(String categorie) =>
    couleursCategories[categorie] ?? couleursCategories['autre']!;

/// Thèmes Material 3 de l'application, en clair et en sombre.
abstract final class AppTheme {
  /// Thème clair : fond lavande très clair, cartes blanches à bordure douce.
  static ThemeData get clair {
    final schema = ColorScheme.fromSeed(
      seedColor: Palette.primaire,
    ).copyWith(
      primary: Palette.primaire,
      onPrimary: Colors.white,
      primaryContainer: Palette.primaireClair,
      onPrimaryContainer: Palette.texte,
      secondary: Palette.secondaire,
      onSecondary: Palette.secondaireFonce,
      secondaryContainer: Palette.primaireClair,
      onSecondaryContainer: Palette.texte,
      tertiary: Palette.tertiaire,
      onTertiary: const Color(0xFF5A2A18),
      tertiaryContainer: const Color(0xFFFFE3D8),
      onTertiaryContainer: const Color(0xFF5A2A18),
      surface: Palette.surface,
      onSurface: Palette.texte,
      surfaceContainerLowest: Palette.surface,
      surfaceContainerLow: Palette.surface,
      surfaceContainer: Palette.fond,
      surfaceContainerHigh: Palette.fond,
      surfaceContainerHighest: Palette.fond,
      onSurfaceVariant: Palette.texteSecondaire,
      outline: Palette.soldeNul,
      outlineVariant: Palette.bordure,
      error: Palette.erreur,
      onError: Colors.white,
      errorContainer: Palette.soldeNegatifFond,
      onErrorContainer: Palette.erreurFonce,
      inverseSurface: Palette.texte,
      onInverseSurface: Palette.surface,
    );

    return _construire(
      schema: schema,
      fond: Palette.fond,
      surface: Palette.surface,
      bordure: Palette.bordure,
      bordureForte: Palette.bordureForte,
      texte: Palette.texte,
      texteSecondaire: Palette.texteSecondaire,
      primaire: Palette.primaire,
      primaireClair: Palette.primaireClair,
    );
  }

  /// Thème sombre pastel (optionnel) : fond #1E1B2E, cartes #2A2640.
  static ThemeData get sombre {
    final schema = ColorScheme.fromSeed(
      seedColor: Palette.primaire,
      brightness: Brightness.dark,
    ).copyWith(
      primary: Palette.primaire,
      onPrimary: Colors.white,
      primaryContainer: Palette.primaireClairSombre,
      onPrimaryContainer: Palette.texteSombre,
      secondary: Palette.secondaire,
      onSecondary: Palette.secondaireFonce,
      secondaryContainer: Palette.primaireClairSombre,
      onSecondaryContainer: Palette.texteSombre,
      tertiary: Palette.tertiaire,
      onTertiary: const Color(0xFF5A2A18),
      surface: Palette.surfaceSombre,
      onSurface: Palette.texteSombre,
      surfaceContainerLowest: Palette.fondSombre,
      surfaceContainerLow: Palette.surfaceSombre,
      surfaceContainer: Palette.surfaceSombre,
      surfaceContainerHigh: Palette.surfaceHauteSombre,
      surfaceContainerHighest: Palette.surfaceHauteSombre,
      onSurfaceVariant: Palette.texteSecondaireSombre,
      outline: Palette.texteSecondaireSombre,
      outlineVariant: Palette.bordureSombre,
      error: Palette.soldeNegatifSombre,
      onError: const Color(0xFF4A0F17),
      errorContainer: const Color(0xFF5A1F29),
      onErrorContainer: const Color(0xFFFFD9DE),
      inverseSurface: Palette.texteSombre,
      onInverseSurface: Palette.surfaceSombre,
    );

    return _construire(
      schema: schema,
      fond: Palette.fondSombre,
      surface: Palette.surfaceSombre,
      bordure: Palette.bordureSombre,
      bordureForte: Palette.bordureForteSombre,
      texte: Palette.texteSombre,
      texteSecondaire: Palette.texteSecondaireSombre,
      primaire: Palette.primaire,
      primaireClair: Palette.primaireClairSombre,
    );
  }
}

/// Construit le [ThemeData] commun à partir des couleurs de la palette.
ThemeData _construire({
  required ColorScheme schema,
  required Color fond,
  required Color surface,
  required Color bordure,
  required Color bordureForte,
  required Color texte,
  required Color texteSecondaire,
  required Color primaire,
  required Color primaireClair,
}) {
  final base = ThemeData(useMaterial3: true, colorScheme: schema);
  final rayonBouton = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );

  InputBorder bordureChamp(Color couleur, {double largeur = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: couleur, width: largeur),
      );

  return base.copyWith(
    scaffoldBackgroundColor: fond,
    appBarTheme: AppBarThemeData(
      backgroundColor: fond,
      foregroundColor: texte,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        color: texte,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: texte),
    ),
    cardTheme: CardThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: bordure),
      ),
    ),
    // FilledButton (et FilledButton.tonal) gardent leurs couleurs M3 issues du
    // ColorScheme : fond lavande + texte blanc, et fond lavande clair + texte
    // foncé pour la variante « tonal ». On n'impose que la forme et le gabarit.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: rayonBouton,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaire,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: rayonBouton,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaire,
        shape: rayonBouton,
        side: BorderSide(color: bordureForte),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: primaire),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaire,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: rayonBouton,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: bordureChamp(bordure),
      enabledBorder: bordureChamp(bordure),
      disabledBorder: bordureChamp(bordure),
      focusedBorder: bordureChamp(primaire, largeur: 2),
      errorBorder: bordureChamp(schema.error),
      focusedErrorBorder: bordureChamp(schema.error, largeur: 2),
      hintStyle: TextStyle(color: texteSecondaire),
      labelStyle: TextStyle(color: texteSecondaire),
      floatingLabelStyle: TextStyle(color: primaire),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: primaire,
      unselectedLabelColor: texteSecondaire,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      indicator: BoxDecoration(
        color: primaireClair,
        borderRadius: BorderRadius.circular(12),
      ),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surface,
      selectedColor: primaireClair,
      secondarySelectedColor: primaireClair,
      side: BorderSide(color: bordure),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: TextStyle(color: texte),
      secondaryLabelStyle: TextStyle(
        color: primaire,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: primaire,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: TextStyle(
        color: texte,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerTheme: DividerThemeData(color: bordure),
  );
}
