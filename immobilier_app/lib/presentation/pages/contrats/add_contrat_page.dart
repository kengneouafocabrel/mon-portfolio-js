import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/presentation/providers/contrat_provider.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_button.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_textfield.dart';
import 'package:provider/provider.dart';

class AddContratPage extends StatefulWidget {
  const AddContratPage({super.key});

  @override
  State<AddContratPage> createState() => _AddContratPageState();
}

class _AddContratPageState extends State<AddContratPage> {
  final _formKey = GlobalKey<FormState>();
  final _referenceController = TextEditingController();

  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // TODO: Implement contrat creation
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau contrat'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _referenceController,
                hintText: 'Référence',
                prefixIcon: Icons.tag,
              ),
              const SizedBox(height: 24),
              Consumer<ContratProvider>(
                builder: (context, provider, _) {
                  return CustomButton(
                    text: 'Créer le contrat',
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
