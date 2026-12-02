import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/modeles.dart';
import '../services/statistiques.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';
import 'etat_vide.dart';

/// Onglet « Statistiques » (F8) : totaux par catégorie et par mois.
class OngletStatistiques extends StatelessWidget {
  const OngletStatistiques({super.key, required this.depenses});

  final List<Depense> depenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stats = calculerStatistiques(depenses);

    if (depenses.isEmpty) {
      return const EtatVide(
        icone: Icons.bar_chart,
        titre: 'Pas encore de statistiques',
        message:
            'Ajoute une première dépense : les graphiques se rempliront '
            'automatiquement.',
      );
    }

    final categories = stats.categoriesTriees;
    final mois = stats.parMois.length > 6
        ? stats.parMois.sublist(stats.parMois.length - 6)
        : stats.parMois;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _Indicateur(
                    icone: Icons.payments,
                    libelle: 'Total',
                    valeur: formatDT(stats.total),
                  ),
                ),
                Expanded(
                  child: _Indicateur(
                    icone: Icons.receipt_long,
                    libelle: 'Dépenses',
                    valeur: '${stats.nombre}',
                  ),
                ),
                Expanded(
                  child: _Indicateur(
                    icone: Icons.show_chart,
                    libelle: 'Moyenne',
                    valeur: formatDT(stats.moyenne),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Par catégorie',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 210,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 44,
                      sectionsSpace: 2,
                      sections: [
                        for (final entree in categories)
                          PieChartSectionData(
                            value: entree.value.toDouble(),
                            color: couleurCategorie(entree.key),
                            radius: 58,
                            showTitle: entree.value * 100 >= stats.total * 5,
                            title:
                                '${(entree.value * 100 / stats.total).round()} %',
                            titleStyle: const TextStyle(
                              color: Palette.texte,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final entree in categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: couleurCategorie(entree.key),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            libellesCategories[entree.key] ?? entree.key,
                          ),
                        ),
                        Text(
                          formatDT(entree.value),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Par mois',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '6 derniers mois avec des dépenses',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 230,
                  child: _GraphiqueMois(mois: mois, theme: theme),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Indicateur extends StatelessWidget {
  const _Indicateur({
    required this.icone,
    required this.libelle,
    required this.valeur,
  });

  final IconData icone;
  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icone, color: theme.colorScheme.primary),
        const SizedBox(height: 6),
        Text(
          libelle,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            valeur,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _GraphiqueMois extends StatelessWidget {
  const _GraphiqueMois({required this.mois, required this.theme});

  final List<TotalMois> mois;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final plusGrand = mois.fold<int>(
      0,
      (maximum, element) => element.total > maximum ? element.total : maximum,
    );
    final maxY = plusGrand <= 0 ? 1.0 : (plusGrand / 1000) * 1.2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(enabled: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value <= 0) return const SizedBox.shrink();
                return Text(
                  value.toStringAsFixed(0),
                  style: theme.textTheme.bodySmall,
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= mois.length) {
                  return const SizedBox.shrink();
                }
                final total = mois[index];
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        libelleMoisCourt(total.mois),
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        '${total.annee}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var index = 0; index < mois.length; index++)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: mois[index].total / 1000,
                  width: 18,
                  color: theme.colorScheme.primary,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
