import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../services/api_service.dart';

class MyPropositionsScreen extends StatefulWidget {
  const MyPropositionsScreen({super.key});

  @override
  State<MyPropositionsScreen> createState() => _MyPropositionsScreenState();
}

class _MyPropositionsScreenState extends State<MyPropositionsScreen> {

  List<dynamic> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.getMyPropositions();

      if (!mounted) return;

      setState(() {
        _items = data;
        _loading = false;
      });

    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: kPrimary),
      );
    }

    if (_items.isEmpty) {
      return const Center(
        child: Text("Aucune candidature envoyée"),
      );
    }

    return ListView.builder(
      itemCount: _items.length,
      itemBuilder: (context, i) {

        final p = _items[i];
        final demande = p['demande'];
        final accepted = p['accepted'] == true;

        return Card(
          margin: const EdgeInsets.all(10),
          child: ListTile(
            title: Text(demande?['description'] ?? ""),
            subtitle: Text(
              accepted ? "Accepté" : "En attente",
              style: TextStyle(
                color: accepted ? Colors.green : Colors.orange,
              ),
            ),
          ),
        );

      },
    );
  }
}