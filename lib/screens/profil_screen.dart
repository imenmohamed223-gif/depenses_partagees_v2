import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../widgets/dialogue_texte.dart';

/// Profil de l'utilisateur connecté : nom, e-mail et déconnexion (F1).
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late final AuthService _auth = context.read<AuthService>();

  late Future<Map<String, dynamic>?> _profil = _chargerProfil();

  Future<Map<String, dynamic>?> _chargerProfil() {
    final uid = _auth.utilisateurActuel?.uid;
    if (uid == null) return Future.value();
    return _auth.lireProfil(uid);
  }

  Future<void> _modifierNom() async {
    final user = _auth.utilisateurActuel;
    if (user == null) return;

    final nom = await demanderTexte(
      context: context,
      titre: 'Modifier mon nom',
      label: 'Nom',
      valeurInitiale: user.displayName ?? '',
      texteValider: 'Enregistrer',
      valider: (valeur) => valeur.trim().isEmpty ? 'Entrez votre nom' : null,
    );
    if (nom == null || !mounted) return;

    try {
      await _auth.modifierNom(nom);
      if (!mounted) return;
      setState(() => _profil = _chargerProfil());
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Nom mis à jour.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de modifier le nom : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.utilisateurActuel;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Utilisateur déconnecté.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profil,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return const Center(
              child: Text('Impossible de charger le profil.'),
            );
          }
          final profil = snap.data ?? {};
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const CircleAvatar(
                radius: 40,
                child: Icon(Icons.person, size: 40),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.badge),
                title: const Text('Nom'),
                subtitle: Text(profil['nom'] ?? user.displayName ?? '—'),
                trailing: IconButton(
                  tooltip: 'Modifier mon nom',
                  icon: const Icon(Icons.edit),
                  onPressed: _modifierNom,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('E-mail'),
                subtitle: Text(profil['email'] ?? user.email ?? '—'),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
                onPressed: () async {
                  await _auth.deconnecter();
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
