import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:immobilier_app/presentation/providers/paiement_provider.dart';

class PaiementsPage extends StatefulWidget {
  const PaiementsPage({super.key});

  @override
  State<PaiementsPage> createState() => _PaiementsPageState();
}

class _PaiementsPageState extends State<PaiementsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaiementProvider>().loadPaiements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiements'),
      ),
      body: Consumer<PaiementProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.paiements.isEmpty) {
            return const Center(
              child: Text('Aucun paiement trouvé'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.paiements.length,
            itemBuilder: (context, index) {
              final paiement = provider.paiements[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('${paiement.montant} FCFA'),
                  subtitle: Text(paiement.datePaiement.toString()),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Navigation vers détails
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigation vers création paiement
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
