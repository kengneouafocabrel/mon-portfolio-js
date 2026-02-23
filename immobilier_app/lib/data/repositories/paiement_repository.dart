import 'dart:typed_data';

import 'package:immobilier_app/core/services/api_service.dart';
import 'package:immobilier_app/core/services/storage_service.dart';
import 'package:immobilier_app/data/models/paiement_model.dart';

class PaiementRepository {
  // ignore: unused_field
  final ApiService _apiService;
  // ignore: unused_field
  final StorageService _storageService;

  PaiementRepository({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<List<PaiementModel>> getPaiements() async {
    await Future.delayed(const Duration(seconds: 1));
    return [];
  }

  Future<List<PaiementModel>> getAllPaiements() async {
    await Future.delayed(const Duration(seconds: 1));
    return [];
  }

  Future<PaiementModel?> getPaiementById(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return null;
  }

  Future<List<PaiementModel>> getPaiementsByContratId(String contratId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  Future<PaiementModel> createPaiement(PaiementModel paiement) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return paiement;
  }

  Future<PaiementModel> updatePaiement(
      String id, PaiementModel paiement) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return paiement;
  }

  Future<void> deletePaiement(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<PaiementModel?> markAsPaid(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return null;
  }

  Future<List<PaiementModel>> getLocalPaiements() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  Future<void> syncLocalPaiements() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<Uint8List?> generateReceipt(String paiementId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return null;
  }
}
