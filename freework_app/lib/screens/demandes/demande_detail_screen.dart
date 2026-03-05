import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';

class DemandeDetailScreen extends StatefulWidget {
  final int id;

  const DemandeDetailScreen({super.key, required this.id});

  @override
  State<DemandeDetailScreen> createState() => _State();
}

class _State extends State<DemandeDetailScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  final _messageCtrl = TextEditingController();
  final _prixCtrl = TextEditingController();
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await ApiService.getDemande(widget.id);
      setState(() {
        _data = d;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _apply() async {
    setState(() => _applying = true);

    try {
      await ApiService.createProposition(
        demandeId: widget.id,
        message: _messageCtrl.text.trim(),
        prixPropose: _prixCtrl.text.isEmpty ? null : double.parse(_prixCtrl.text),
      );

      if (!mounted) return;

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Candidature envoyée ✓'),
          backgroundColor: kSuccess,
        ),
      );
    } catch (e) {
      setState(() => _applying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: kError),
      );
    }
  }

  void _showApplySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Postuler',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: kNavy,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _prixCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Votre prix (DZD)',
                prefixIcon: Icon(Icons.attach_money_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Message de motivation',
                prefixIcon: Icon(Icons.message_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Envoyer la candidature',
              onPressed: _apply,
              isLoading: _applying,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: kPrimary)),
      );
    }

    if (_data == null) {
      return const Scaffold(body: Center(child: Text('Introuvable')));
    }

    final d = _data!;
    final auth = context.read<AuthProvider>();
    final props = (d['propositions'] as List?) ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la demande')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(d['statut'] ?? 'ouverte'),
                const Spacer(),
                Text(
                  d['date_publication'] ?? '',
                  style: const TextStyle(color: kTextGrey, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              d['description'] ?? '',
              style: const TextStyle(fontSize: 16, color: kTextDark, height: 1.6),
            ),
            const SizedBox(height: 20),

            // Info cards
            Row(
              children: [
                if (d['budget'] != null)
                  Expanded(
                    child: _InfoCard(
                      icon: Icons.attach_money,
                      label: 'Budget',
                      value:
                          '${double.parse(d['budget'].toString()).toStringAsFixed(0)} DZD',
                    ),
                  ),
                if (d['deadline'] != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoCard(
                      icon: Icons.calendar_today_outlined,
                      label: 'Deadline',
                      value: d['deadline'].toString(),
                    ),
                  ),
                ],
              ],
            ),
            if (d['date_expiration'] != null) ...[
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.timer_outlined,
                label: "Expiration de l'offre",
                value: d['date_expiration'].toString(),
              ),
            ],

            const SizedBox(height: 20),
            Text(
              'Client: ${d['client']?['utilisateur']?['nom'] ?? ''}',
              style: const TextStyle(color: kTextGrey),
            ),

            // Propositions (client sees them, can accept)
            if (auth.isClient && props.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Candidatures (${props.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kNavy,
                ),
              ),
              const SizedBox(height: 12),
              ...props.map((p) => _PropositionCard(
                    p: p,
                    onAccept: () async {
                      await ApiService.acceptProposition(p['id']);
                      _load();
                    },
                  )),
            ],
          ],
        ),
      ),
      bottomNavigationBar: auth.isFreelancer && d['statut'] == 'ouverte'
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: PrimaryButton(
                label: 'Postuler à cette offre',
                onPressed: _showApplySheet,
              ),
            )
          : null,
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: kPrimary),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: kTextGrey)),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PropositionCard extends StatelessWidget {
  final Map<String, dynamic> p;
  final VoidCallback onAccept;

  const _PropositionCard({required this.p, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    final nom = p['freelancer']?['utilisateur']?['nom'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                if (p['prix_propose'] != null)
                  Text(
                    '${p['prix_propose']} DZD',
                    style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
            if (p['message'] != null) ...[
              const SizedBox(height: 8),
              Text(
                p['message'],
                style: const TextStyle(color: kTextGrey, fontSize: 13),
              ),
            ],
            const SizedBox(height: 10),
            if (p['accepted'] == true)
              const Chip(
                label: Text('Accepté'),
                backgroundColor: Color(0xFFDCFCE7),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onAccept,
                  child: const Text('Accepter ce freelancer'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}