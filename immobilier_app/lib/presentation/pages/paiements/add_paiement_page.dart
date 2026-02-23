import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/presentation/providers/paiement_provider.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_button.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_textfield.dart';
import 'package:provider/provider.dart';

class AddPaiementPage extends StatefulWidget {
  const AddPaiementPage({super.key});

  @override
  State<AddPaiementPage> createState() => _AddPaiementPageState();
}

class _AddPaiementPageState extends State<AddPaiementPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // TODO: Implement paiement creation
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau paiement'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _amountController,
                hintText: 'Montant',
                prefixIcon: Icons.euro,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              Consumer<PaiementProvider>(
                builder: (context, provider, _) {
                  return CustomButton(
                    text: 'Enregistrer le paiement',
                    onPressed: _handleSubmit,
                    isLoading: provider.isLoading,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
