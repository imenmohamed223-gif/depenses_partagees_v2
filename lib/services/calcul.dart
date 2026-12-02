import '../models/modeles.dart';

/// Solde de chaque membre, en millimes.
/// Positif : on lui doit de l'argent. Négatif : il doit de l'argent.
Map<String, int> calculerSoldes(
  List<String> membres,
  List<Depense> depenses,
  List<Remboursement> remboursements,
) {
  final soldes = {for (final m in membres) m: 0};

  for (final d in depenses) {
    soldes[d.payeur] = (soldes[d.payeur] ?? 0) + d.montant;
    d.parts.forEach((uid, part) {
      soldes[uid] = (soldes[uid] ?? 0) - part;
    });
  }

  // Celui qui rembourse voit son solde monter, celui qui reçoit le voit baisser.
  for (final r in remboursements) {
    soldes[r.de] = (soldes[r.de] ?? 0) + r.montant;
    soldes[r.a] = (soldes[r.a] ?? 0) - r.montant;
  }

  return soldes;
}

/// Liste des virements à effectuer (au plus n - 1 pour n membres).
List<Virement> calculerVirements(Map<String, int> soldes) {
  final restes = Map<String, int>.from(soldes);
  final virements = <Virement>[];

  while (true) {
    String? debiteur;
    String? creancier;

    restes.forEach((uid, solde) {
      if (solde < 0 && (debiteur == null || solde < restes[debiteur]!)) {
        debiteur = uid;
      }
      if (solde > 0 && (creancier == null || solde > restes[creancier]!)) {
        creancier = uid;
      }
    });

    if (debiteur == null || creancier == null) break;

    final dette = -restes[debiteur]!;
    final credit = restes[creancier]!;
    final montant = dette < credit ? dette : credit;

    virements.add(Virement(de: debiteur!, a: creancier!, montant: montant));
    restes[debiteur!] = restes[debiteur]! + montant;
    restes[creancier!] = restes[creancier]! - montant;
  }

  return virements;
}
