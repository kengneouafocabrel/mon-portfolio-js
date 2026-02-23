import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_button.dart';

class GenerateDocumentPage extends StatefulWidget {
  const GenerateDocumentPage({super.key});

  @override
  State<GenerateDocumentPage> createState() => _GenerateDocumentPageState();
}

class _GenerateDocumentPageState extends State<GenerateDocumentPage> {
  String _selectedType = 'contract';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Générer un document'),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Type de document',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                    value: 'contract', child: Text('Contrat de location')),
                DropdownMenuItem(
                    value: 'receipt', child: Text('Quittance de loyer')),
                DropdownMenuItem(
                    value: 'inventory', child: Text('État des lieux')),
                DropdownMenuItem(value: 'notice', child: Text('Préavis')),
              ],
              onChanged: (value) => setState(() => _selectedType = value!),
            ),
            const Spacer(),
            CustomButton(
              text: 'Générer',
              onPressed: () {
                // TODO: Implement document generation
                context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
