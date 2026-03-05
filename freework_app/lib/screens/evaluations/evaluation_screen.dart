import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../services/api_service.dart';

class EvaluationScreen extends StatefulWidget {
  final int freelancerId;
  final String freelancerNom;

  const EvaluationScreen({
    super.key,
    required this.freelancerId,
    required this.freelancerNom,
  });

  @override
  State<EvaluationScreen> createState() => _State();
}

class _State extends State<EvaluationScreen> {
  int _note = 0;
  final _comment = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (_note == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une note'),
          backgroundColor: kError,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await ApiService.createEvaluation(
        freelancerId: widget.freelancerId,
        note: _note,
        commentaire: _comment.text.trim().isEmpty ? null : _comment.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Évaluation envoyée ✓'),
          backgroundColor: kSuccess,
        ),
      );
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: kError),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Évaluer ${widget.freelancerNom}')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel('NOTE GLOBALE'),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return IconButton(
                  icon: Icon(
                    i < _note ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 44,
                    color: kAmber,
                  ),
                  onPressed: () => setState(() => _note = i + 1),
                );
              }),
            ),
            Center(
              child: Text(
                _note == 0
                    ? 'Appuyez sur une étoile'
                    : ['', 'Très mauvais', 'Mauvais', 'Moyen', 'Bien', 'Excellent'][_note],
                style: const TextStyle(color: kTextGrey, fontSize: 14),
              ),
            ),
            const SectionLabel('COMMENTAIRE (optionnel)'),
            TextFormField(
              controller: _comment,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Partagez votre expérience...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: "Envoyer l'évaluation",
              onPressed: _submit,
              isLoading: _loading,
            ),
          ],
        ),
      ),
    );
  }
}