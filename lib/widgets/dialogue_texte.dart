import 'package:flutter/material.dart';

/// Demande un texte court dans une boîte de dialogue.
///
/// Renvoie le texte validé, ou `null` si l'utilisateur annule. Le contrôleur
/// est créé et libéré par la boîte de dialogue elle-même.
Future<String?> demanderTexte({
  required BuildContext context,
  required String titre,
  required String label,
  required String texteValider,
  String? valeurInitiale,
  String? hint,
  int? maxLength,
  TextCapitalization textCapitalization = TextCapitalization.sentences,
  TextInputType? keyboardType,
  String? Function(String texte)? valider,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogueTexte(
      titre: titre,
      label: label,
      texteValider: texteValider,
      valeurInitiale: valeurInitiale,
      hint: hint,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      keyboardType: keyboardType,
      valider: valider,
    ),
  );
}

class _DialogueTexte extends StatefulWidget {
  const _DialogueTexte({
    required this.titre,
    required this.label,
    required this.texteValider,
    required this.valeurInitiale,
    required this.hint,
    required this.maxLength,
    required this.textCapitalization,
    required this.keyboardType,
    required this.valider,
  });

  final String titre;
  final String label;
  final String texteValider;
  final String? valeurInitiale;
  final String? hint;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final TextInputType? keyboardType;
  final String? Function(String texte)? valider;

  @override
  State<_DialogueTexte> createState() => _DialogueTexteState();
}

class _DialogueTexteState extends State<_DialogueTexte> {
  late final TextEditingController _controller;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.valeurInitiale);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _valider() {
    final texte = _controller.text.trim();
    final erreur = widget.valider?.call(texte);
    if (erreur != null) {
      setState(() => _erreur = erreur);
      return;
    }
    Navigator.of(context).pop(texte);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titre),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        textCapitalization: widget.textCapitalization,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          errorText: _erreur,
        ),
        onChanged: (_) {
          if (_erreur != null) setState(() => _erreur = null);
        },
        onSubmitted: (_) => _valider(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _valider, child: Text(widget.texteValider)),
      ],
    );
  }
}
