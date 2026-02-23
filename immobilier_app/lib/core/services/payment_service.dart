import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:immobilier_app/data/models/paiement_model.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PaymentService {
  final String apiKey;
  final String apiSecret;

  PaymentService()
      : apiKey = 'your_stripe_api_key',
        apiSecret = 'your_stripe_api_secret';

  Future<Map<String, dynamic>> processPayment({
    required double amount,
    required String currency,
    required String paymentMethodId,
    required String customerEmail,
    required String description,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $apiSecret',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': (amount * 100).toInt().toString(),
          'currency': currency.toLowerCase(),
          'payment_method': paymentMethodId,
          'confirm': 'true',
          'customer_email': customerEmail,
          'description': description,
          'metadata': metadata != null ? jsonEncode(metadata) : '',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'transactionId': data['id'],
          'clientSecret': data['client_secret'],
          'status': data['status'],
        };
      } else {
        return {
          'success': false,
          'error': jsonDecode(response.body)['error']['message'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> createPaymentLink({
    required double amount,
    required String currency,
    required String description,
    required Map<String, dynamic> metadata,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_links'),
        headers: {
          'Authorization': 'Bearer $apiSecret',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'line_items[0][price_data][currency]': currency.toLowerCase(),
          'line_items[0][price_data][product_data][name]': description,
          'line_items[0][price_data][unit_amount]':
              (amount * 100).toInt().toString(),
          'line_items[0][quantity]': '1',
          'metadata': jsonEncode(metadata),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'paymentLink': data['url'],
          'paymentLinkId': data['id'],
        };
      } else {
        return {
          'success': false,
          'error': jsonDecode(response.body)['error']['message'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> verifyPayment(String paymentIntentId) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.stripe.com/v1/payment_intents/$paymentIntentId'),
        headers: {
          'Authorization': 'Bearer $apiSecret',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'status': data['status'],
          'amount': data['amount'] / 100,
          'currency': data['currency'],
          'customer': data['customer'],
        };
      } else {
        return {
          'success': false,
          'error': jsonDecode(response.body)['error']['message'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Uint8List> generateReceipt(PaiementModel paiement) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'QUITTANCE DE LOYER',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'RÃ©fÃ©rence: ${paiement.reference}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  pw.Text(
                    'Immobilier Pro',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 20),

              // Payment Details
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'DÃ©tails du paiement',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    _buildDetailRow('Date', paiement.datePaiement.toString()),
                    _buildDetailRow('Montant', '${paiement.montant} â‚¬'),
                    _buildDetailRow('MÃ©thode', paiement.paymentMethod),
                    _buildDetailRow('Statut', paiement.status),
                    if (paiement.transactionId != null)
                      _buildDetailRow('Transaction', paiement.transactionId!),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Tenant Information
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Informations du locataire',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    _buildDetailRow('ID Locataire', paiement.tenantId),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Footer
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Signature',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 40),
                      pw.Text(
                        '_________________________',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                      pw.Text(
                        'PropriÃ©taire/GÃ©rant',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Date d\'Ã©mission: ${DateTime.now()}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        'Document gÃ©nÃ©rÃ© automatiquement',
                        style: const pw.TextStyle(
                          fontSize: 8,
                          color: PdfColors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return await pdf.save();
  }

  pw.Widget _buildDetailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 150,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text(value),
        ],
      ),
    );
  }

  Future<void> printReceipt(PaiementModel paiement) async {
    final pdfBytes = await generateReceipt(paiement);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
    );
  }

  Future<void> saveReceipt(PaiementModel paiement, String filePath) async {
    await generateReceipt(paiement);
    // Save PDF to file path
  }

  Map<String, String> getSupportedCurrencies() {
    return {
      'EUR': 'Euro',
      'USD': 'US Dollar',
      'GBP': 'British Pound',
      'XOF': 'CFA Franc',
    };
  }

  List<Map<String, dynamic>> getPaymentMethods() {
    return [
      {
        'id': 'card',
        'name': 'Carte bancaire',
        'icon': Icons.credit_card,
        'description': 'Visa, Mastercard, etc.',
      },
      {
        'id': 'mobile_money',
        'name': 'Mobile Money',
        'icon': Icons.phone_android,
        'description': 'Orange Money, MTN Mobile Money, etc.',
      },
      {
        'id': 'bank_transfer',
        'name': 'Virement bancaire',
        'icon': Icons.account_balance,
        'description': 'Transfert bancaire direct',
      },
      {
        'id': 'cash',
        'name': 'EspÃ¨ces',
        'icon': Icons.money,
        'description': 'Paiement en espÃ¨ces',
      },
    ];
  }

  Future<Map<String, dynamic>> validateCard({
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    required String cardHolderName,
  }) async {
    // Basic validation
    final errors = <String>[];

    if (cardNumber.length < 16) {
      errors.add('NumÃ©ro de carte invalide');
    }

    final expiryParts = expiryDate.split('/');
    if (expiryParts.length != 2) {
      errors.add('Date d\'expiration invalide');
    }

    if (cvv.length < 3) {
      errors.add('CVV invalide');
    }

    if (cardHolderName.isEmpty) {
      errors.add('Nom du titulaire requis');
    }

    if (errors.isNotEmpty) {
      return {
        'success': false,
        'errors': errors,
      };
    }

    return {
      'success': true,
      'message': 'Carte valide',
    };
  }

  Future<Map<String, dynamic>> refundPayment(
    String transactionId,
    double amount,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/refunds'),
        headers: {
          'Authorization': 'Bearer $apiSecret',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'payment_intent': transactionId,
          'amount': (amount * 100).toInt().toString(),
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'refundId': jsonDecode(response.body)['id'],
          'status': jsonDecode(response.body)['status'],
        };
      } else {
        return {
          'success': false,
          'error': jsonDecode(response.body)['error']['message'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> getPaymentStatistics() async {
    // This would normally come from your backend
    return {
      'totalPayments': 15000.0,
      'pendingPayments': 5000.0,
      'overduePayments': 2000.0,
      'averagePaymentTime': 2.5, // days
      'paymentSuccessRate': 95.5, // percentage
    };
  }
}
