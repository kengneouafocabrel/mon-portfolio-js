import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({super.key});

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  String _selectedMethod = 'card';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode de paiement'),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildPaymentMethodTile(
            'Carte bancaire',
            'card',
            Icons.credit_card,
          ),
          _buildPaymentMethodTile(
            'Virement bancaire',
            'transfer',
            Icons.account_balance,
          ),
          _buildPaymentMethodTile(
            'Chèque',
            'check',
            Icons.receipt_long,
          ),
          _buildPaymentMethodTile(
            'Espèces',
            'cash',
            Icons.money,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodTile(String title, String value, IconData icon) {
    return RadioListTile<String>(
      title: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 16),
          Text(title),
        ],
      ),
      value: value,
      groupValue: _selectedMethod,
      onChanged: (val) => setState(() => _selectedMethod = val!),
      activeColor: AppColors.primary,
    );
  }
}
