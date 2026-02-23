import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/presentation/providers/contrat_provider.dart';
import 'package:immobilier_app/presentation/widgets/common/error_view.dart';
import 'package:immobilier_app/presentation/widgets/common/loading_indicator.dart';
import 'package:provider/provider.dart';

class ContratDetailPage extends StatefulWidget {
  final String contratId;

  const ContratDetailPage({super.key, required this.contratId});

  @override
  State<ContratDetailPage> createState() => _ContratDetailPageState();
}

class _ContratDetailPageState extends State<ContratDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContratProvider>().getContratById(widget.contratId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du contrat'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Navigate to edit contrat
            },
          ),
        ],
      ),
      body: Consumer<ContratProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingIndicator();
          }

          if (provider.error != null) {
            return ErrorView(
              message: provider.error!,
              onRetry: () => provider.getContratById(widget.contratId),
            );
          }

          final contrat = provider.currentContrat;
          if (contrat == null) {
            return const ErrorView(message: 'Contrat non trouvé');
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informations générales',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                // TODO: Add contrat details
                Text('Référence: ${contrat.contractNumber}'),
                // Add more fields based on ContratModel structure
              ],
            ),
          );
        },
      ),
    );
  }
}
