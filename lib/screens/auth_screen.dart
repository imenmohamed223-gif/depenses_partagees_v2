import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';

/// Un seul écran pour se connecter OU créer un compte.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mdpCtrl = TextEditingController();
  late final AuthService _auth = context.read<AuthService>();

  bool _modeInscription = false;
  bool _chargement = false;
  bool _mdpVisible = false;
  String? _erreur;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _emailCtrl.dispose();
    _mdpCtrl.dispose();
    super.dispose();
  }

  Future<void> _valider() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      if (_modeInscription) {
        await _auth.inscrire(
          nom: _nomCtrl.text,
          email: _emailCtrl.text,
          motDePasse: _mdpCtrl.text,
        );
      } else {
        await _auth.connecter(
          email: _emailCtrl.text,
          motDePasse: _mdpCtrl.text,
        );
      }
    } catch (e) {
      setState(() => _erreur = AuthService.messageErreur(e));
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  /// Envoie le lien de réinitialisation à l'adresse saisie (F1).
  Future<void> _motDePasseOublie() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      setState(
        () => _erreur = 'Saisis ton adresse e-mail pour recevoir le lien.',
      );
      return;
    }

    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      await _auth.reinitialiserMotDePasse(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Un e-mail de réinitialisation a été envoyé à $email.'),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _erreur = AuthService.messageErreur(e));
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.account_balance_wallet, size: 72),
                  const SizedBox(height: 12),
                  Text(
                    'Dépenses partagées',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 32),
                  if (_modeInscription) ...[
                    TextFormField(
                      controller: _nomCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nom',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Entrez votre nom'
                          : null,
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'E-mail invalide'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _mdpCtrl,
                    obscureText: !_mdpVisible,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _mdpVisible ? 'Masquer' : 'Afficher',
                        icon: Icon(
                          _mdpVisible ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _mdpVisible = !_mdpVisible),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? '6 caractères minimum'
                        : null,
                  ),
                  if (!_modeInscription)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _chargement ? null : _motDePasseOublie,
                        child: const Text('Mot de passe oublié ?'),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (_erreur != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _erreur!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  FilledButton(
                    onPressed: _chargement ? null : _valider,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _chargement
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _modeInscription
                                  ? 'Créer mon compte'
                                  : 'Se connecter',
                            ),
                    ),
                  ),
                  TextButton(
                    onPressed: _chargement
                        ? null
                        : () => setState(() {
                            _modeInscription = !_modeInscription;
                            _erreur = null;
                          }),
                    child: Text(
                      _modeInscription
                          ? 'J\'ai déjà un compte : se connecter'
                          : 'Pas de compte ? S\'inscrire',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
