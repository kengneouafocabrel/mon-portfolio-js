import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/presentation/providers/paiement_provider.dart';
import 'package:immobilier_app/presentation/widgets/common/error_view.dart';
import 'package:immobilier_app/presentation/widgets/common/loading_indicator.dart';
import 'package:provider/provider.dart';

class PaiementDetailPage extends StatefulWidget {
  final String paiementId;

  const PaiementDetailPage({super.key, required this.paiementId});

  @override
  State<PaiementDetailPage> createState() => _PaiementDetailPageState();
}

class _PaiementDetailPageState extends State<PaiementDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaiementProvider>().getPaiementById(widget.paiementId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du paiement'),
        backgroundColor: AppColors.primary,
      ),
      body: Consumer<PaiementProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingIndicator();
          }

          if (provider.error != null) {
            return ErrorView(
              message: provider.error!,
              onRetry: () => provider.getPaiementById(widget.paiementId),
            );
          }

          final paiement = provider.currentPaiement;
          if (paiement == null) {
            return const ErrorView(message: 'Paiement non trouvé');
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informations du paiement',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                // TODO: Add paiement details
                Text('Montant: ${paiement.montant} €'),
              ],
            ),
          );
        },
      ),
    );
  }
}
