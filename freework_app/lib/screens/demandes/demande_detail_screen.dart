import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';

// Define colors locally
const Color _navy = Color(0xFF1E3A8A);
const Color _orange = Color(0xFFFF6B35);
const Color _white = Color(0xFFFFFFFF);
const Color _ink = Color(0xFF0F172A);
const Color _muted = Color(0xFF64748B);
const Color _border = Color(0xFFE2E8F0);
const Color _bg = Color(0xFFF0F4FF);
const Color _error = Color(0xFFDC2626);
const Color _success = Color(0xFF16A34A);

class DemandeDetailScreen extends StatefulWidget {
  final int id;

  const DemandeDetailScreen({super.key, required this.id});

  @override
  State<DemandeDetailScreen> createState() => _DemandeDetailScreenState();
}

class _DemandeDetailScreenState extends State<DemandeDetailScreen> {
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
        SnackBar(
          content: const Text('Candidature envoyée ✓'),
          backgroundColor: _success,
        ),
      );
    } catch (e) {
      setState(() => _applying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: _error),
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
                color: _navy,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _prixCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Votre prix (DZD)',
                prefixIcon: Icon(Icons.attach_money_outlined),
                border: OutlineInputBorder(),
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
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _applying ? null : _apply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  foregroundColor: _white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _applying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: _white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Envoyer la candidature'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    Color bgColor;
    String label;

    switch (status.toLowerCase()) {
      case 'ouverte':
        color = _success;
        bgColor = const Color(0xFFDCFCE7);
        label = 'Ouverte';
        break;
      case 'en_cours':
        color = _orange;
        bgColor = const Color(0xFFFFEDD5);
        label = 'En cours';
        break;
      case 'termine':
        color = _muted;
        bgColor = const Color(0xFFF1F5F9);
        label = 'Terminée';
        break;
      default:
        color = _navy;
        bgColor = const Color(0xFFEFF6FF);
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: _navy)),
      );
    }

    if (_data == null) {
      return const Scaffold(body: Center(child: Text('Introuvable')));
    }

    final d = _data!;
    final auth = context.read<AuthProvider>();
    final props = (d['propositions'] as List?) ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la demande'),
        backgroundColor: _white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildStatusBadge(d['statut'] ?? 'ouverte'),
                const Spacer(),
                Text(
                  d['date_publication'] ?? '',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              d['description'] ?? '',
              style: const TextStyle(fontSize: 16, color: _ink, height: 1.6),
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
              style: const TextStyle(color: _muted),
            ),

            // Propositions (client sees them, can accept)
            if (auth.isClient && props.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Candidatures (${props.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _navy,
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
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _showApplySheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: _white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Postuler à cette offre'),
                ),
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
        color: _bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _navy),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: _muted)),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600, color: _ink),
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
                    style: const TextStyle(color: _navy, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
            if (p['message'] != null) ...[
              const SizedBox(height: 8),
              Text(
                p['message'],
                style: const TextStyle(color: _muted, fontSize: 13),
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: _white,
                  ),
                  child: const Text('Accepter ce freelancer'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}