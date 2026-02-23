import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';

class ViewDocumentPage extends StatelessWidget {
  final String documentId;

  const ViewDocumentPage({super.key, required this.documentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voir le document'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              // TODO: Implement download
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Implement share
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.description, size: 100, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Document ID: $documentId',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('Visualisation du document'),
          ],
        ),
      ),
    );
  }
}
