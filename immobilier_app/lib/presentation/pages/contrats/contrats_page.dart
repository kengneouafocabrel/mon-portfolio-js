import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:immobilier_app/presentation/providers/contrat_provider.dart';

class ContratsPage extends StatefulWidget {
  const ContratsPage({super.key});

  @override
  State<ContratsPage> createState() => _ContratsPageState();
}

class _ContratsPageState extends State<ContratsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContratProvider>().loadContrats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contrats'),
      ),
      body: Consumer<ContratProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.contrats.isEmpty) {
            return const Center(
              child: Text('Aucun contrat trouvé'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.contrats.length,
            itemBuilder: (context, index) {
              final contrat = provider.contrats[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('Contrat #${contrat.id}'),
                  subtitle: Text(contrat.bienId),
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
          // Navigation vers création contrat
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
