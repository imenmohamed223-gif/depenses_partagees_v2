import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../repositories/utilisateur_repository.dart';

/// Nom lisible d'un membre, avec un nom de secours tant que le profil n'est
/// pas chargé (ou s'il n'a pas de nom).
String nomDe(Map<String, String> noms, String uid) {
  final nom = noms[uid];
  if (nom != null && nom.isNotEmpty) return nom;
  final court = uid.length >= 4 ? uid.substring(0, 4) : uid;
  return 'Membre $court';
}

/// Charge les noms des membres puis reconstruit [builder] avec ces noms.
///
/// Le chargement se fait une fois par liste de uids : les reconstructions
/// suivantes (saisie dans un formulaire, arrivée d'une dépense…) ne relancent
/// pas de lecture Firestore.
class NomsMembres extends StatefulWidget {
  const NomsMembres({super.key, required this.uids, required this.builder});

  final List<String> uids;
  final Widget Function(Map<String, String> noms) builder;

  @override
  State<NomsMembres> createState() => _NomsMembresState();
}

class _NomsMembresState extends State<NomsMembres> {
  late Future<Map<String, String>> _future = _charger();

  Future<Map<String, String>> _charger() {
    return UtilisateurRepository().noms(widget.uids);
  }

  @override
  void didUpdateWidget(covariant NomsMembres oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.uids, widget.uids)) {
      _future = _charger();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: _future,
      builder: (context, snapshot) {
        // Pendant le chargement, on affiche les noms de secours.
        return widget.builder(snapshot.data ?? const {});
      },
    );
  }
}
