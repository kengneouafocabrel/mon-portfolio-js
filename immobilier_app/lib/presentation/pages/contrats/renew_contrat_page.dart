import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/presentation/providers/contrat_provider.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_button.dart';
import 'package:provider/provider.dart';

class RenewContratPage extends StatefulWidget {
  final String contratId;

  const RenewContratPage({super.key, required this.contratId});

  @override
  State<RenewContratPage> createState() => _RenewContratPageState();
}

class _RenewContratPageState extends State<RenewContratPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Renouveler le contrat'),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Renouvellement du contrat',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Consumer<ContratProvider>(
              builder: (context, provider, _) {
                return CustomButton(
                  text: 'Renouveler',
                  onPressed: () {
                    // TODO: Implement renewal
                    context.pop();
                  },
                  isLoading: provider.isLoading,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
