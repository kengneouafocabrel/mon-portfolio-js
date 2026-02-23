import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:immobilier_app/data/models/user_model.dart';
import 'package:immobilier_app/data/models/bien_model.dart';
import 'package:immobilier_app/data/models/contrat_model.dart';
import 'package:immobilier_app/data/models/paiement_model.dart';

class StorageService {
  static const String _userBox = 'user_box';
  static const String _biensBox = 'biens_box';
  static const String _contratsBox = 'contrats_box';
  static const String _paiementsBox = 'paiements_box';
  static const String _settingsBox = 'settings_box';
  static const String _documentsBox = 'documents_box';

  late Box _userBoxInstance;
  late Box _biensBoxInstance;
  late Box _contratsBoxInstance;
  late Box _paiementsBoxInstance;
  late Box _settingsBoxInstance;
  late Box _documentsBoxInstance;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      if (!kIsWeb) {
        final appDocumentDir = await getApplicationDocumentsDirectory();
        Hive.init(appDocumentDir.path);
      } else {
        await Hive.initFlutter();
      }

      // Register adapters
      // TODO: Generate Hive adapters with build_runner
      // Hive.registerAdapter(UserModelAdapter());
      // Hive.registerAdapter(BienModelAdapter());
      // Hive.registerAdapter(ContratModelAdapter());
      // Hive.registerAdapter(PaiementModelAdapter());

      // Open boxes en parallèle pour accélérer
      await Future.wait([
        Hive.openBox(_userBox).then((box) => _userBoxInstance = box),
        Hive.openBox(_biensBox).then((box) => _biensBoxInstance = box),
        Hive.openBox(_contratsBox).then((box) => _contratsBoxInstance = box),
        Hive.openBox(_paiementsBox).then((box) => _paiementsBoxInstance = box),
        Hive.openBox(_settingsBox).then((box) => _settingsBoxInstance = box),
        Hive.openBox(_documentsBox).then((box) => _documentsBoxInstance = box),
      ]);

      _initialized = true;
    } catch (e) {
      print('Error initializing storage: $e');
      // Initialiser avec des boxes vides en cas d'erreur
      _initialized = false;
    }
  }

  // User Management
  Future<void> saveUser(UserModel user) async {
    await _userBoxInstance.put('current_user', user.toJson());
  }

  Future<UserModel?> getUser() async {
    final userJson = _userBoxInstance.get('current_user');
    if (userJson != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(userJson));
    }
    return null;
  }

  Future<void> clearUser() async {
    await _userBoxInstance.clear();
  }

  // Biens Management
  Future<void> saveBiens(List<BienModel> biens) async {
    final biensJson = biens.map((bien) => bien.toJson()).toList();
    await _biensBoxInstance.put('all_biens', biensJson);
  }

  Future<List<BienModel>> getBiens() async {
    final biensJson = _biensBoxInstance.get('all_biens');
    if (biensJson != null && biensJson is List) {
      return biensJson
          .map((json) => BienModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    }
    return [];
  }

  Future<void> saveBien(BienModel bien) async {
    final biens = await getBiens();
    final index = biens.indexWhere((b) => b.bienId == bien.bienId);

    if (index != -1) {
      biens[index] = bien;
    } else {
      biens.add(bien);
    }

    await saveBiens(biens);
  }

  Future<void> deleteBien(String bienId) async {
    final biens = await getBiens();
    biens.removeWhere((bien) => bien.bienId == bienId);
    await saveBiens(biens);
  }

  // Contrats Management
  Future<void> saveContrats(List<ContratModel> contrats) async {
    final contratsJson = contrats.map((contrat) => contrat.toJson()).toList();
    await _contratsBoxInstance.put('all_contrats', contratsJson);
  }

  Future<List<ContratModel>> getContrats() async {
    final contratsJson = _contratsBoxInstance.get('all_contrats');
    if (contratsJson != null && contratsJson is List) {
      return contratsJson
          .map((json) => ContratModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    }
    return [];
  }

  // Paiements Management
  Future<void> savePaiements(List<PaiementModel> paiements) async {
    final paiementsJson =
        paiements.map((paiement) => paiement.toJson()).toList();
    await _paiementsBoxInstance.put('all_paiements', paiementsJson);
  }

  Future<List<PaiementModel>> getPaiements() async {
    final paiementsJson = _paiementsBoxInstance.get('all_paiements');
    if (paiementsJson != null && paiementsJson is List) {
      return paiementsJson
          .map(
              (json) => PaiementModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    }
    return [];
  }

  // Documents Management
  Future<void> saveDocument(
      String documentId, Map<String, dynamic> document) async {
    await _documentsBoxInstance.put(documentId, document);
  }

  Future<Map<String, dynamic>?> getDocument(String documentId) async {
    return _documentsBoxInstance.get(documentId);
  }

  Future<void> deleteDocument(String documentId) async {
    await _documentsBoxInstance.delete(documentId);
  }

  Future<List<Map<String, dynamic>>> getAllDocuments() async {
    final keys = _documentsBoxInstance.keys;
    final documents = <Map<String, dynamic>>[];

    for (final key in keys) {
      final document = _documentsBoxInstance.get(key);
      if (document != null) {
        documents.add({
          'id': key,
          ...Map<String, dynamic>.from(document),
        });
      }
    }

    return documents;
  }

  // Settings Management
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBoxInstance.put(key, value);
  }

  Future<dynamic> getSetting(String key, {dynamic defaultValue}) async {
    return _settingsBoxInstance.get(key, defaultValue: defaultValue);
  }

  Future<bool> getBoolSetting(String key, {bool defaultValue = false}) async {
    return await getSetting(key, defaultValue: defaultValue) as bool;
  }

  Future<String> getStringSetting(String key,
      {String defaultValue = ''}) async {
    return await getSetting(key, defaultValue: defaultValue) as String;
  }

  // Cache Management
  Future<void> clearCache() async {
    await _biensBoxInstance.clear();
    await _contratsBoxInstance.clear();
    await _paiementsBoxInstance.clear();
    await _documentsBoxInstance.clear();
  }

  Future<void> clearAll() async {
    await _userBoxInstance.clear();
    await _biensBoxInstance.clear();
    await _contratsBoxInstance.clear();
    await _paiementsBoxInstance.clear();
    await _settingsBoxInstance.clear();
    await _documentsBoxInstance.clear();
  }

  // Statistics
  Future<int> getBiensCount() async {
    final biens = await getBiens();
    return biens.length;
  }

  Future<int> getActiveContratsCount() async {
    final contrats = await getContrats();
    return contrats.where((c) => c.isActive).length;
  }

  Future<double> getTotalRentDue() async {
    final paiements = await getPaiements();
    return paiements
        .where((p) => p.isPending)
        .fold<double>(0.0, (sum, p) => sum + p.montant);
  }

  // Backup and Restore
  Future<String> createBackup() async {
    final backupData = {
      'user': _userBoxInstance.get('current_user'),
      'biens': _biensBoxInstance.get('all_biens'),
      'contrats': _contratsBoxInstance.get('all_contrats'),
      'paiements': _paiementsBoxInstance.get('all_paiements'),
      'settings': _settingsBoxInstance.toMap(),
      'documents': _documentsBoxInstance.toMap(),
      'timestamp': DateTime.now().toIso8601String(),
    };

    return jsonEncode(backupData);
  }

  Future<void> restoreBackup(String backupJson) async {
    final backupData = jsonDecode(backupJson);

    await _userBoxInstance.put('current_user', backupData['user']);
    await _biensBoxInstance.put('all_biens', backupData['biens']);
    await _contratsBoxInstance.put('all_contrats', backupData['contrats']);
    await _paiementsBoxInstance.put('all_paiements', backupData['paiements']);

    if (backupData['settings'] != null) {
      final settings = Map<String, dynamic>.from(backupData['settings']);
      for (final entry in settings.entries) {
        await _settingsBoxInstance.put(entry.key, entry.value);
      }
    }

    if (backupData['documents'] != null) {
      final documents = Map<String, dynamic>.from(backupData['documents']);
      for (final entry in documents.entries) {
        await _documentsBoxInstance.put(entry.key, entry.value);
      }
    }
  }

  // File Size Management
  Future<int> getTotalStorageSize() async {
    final boxes = [
      _userBoxInstance,
      _biensBoxInstance,
      _contratsBoxInstance,
      _paiementsBoxInstance,
      _settingsBoxInstance,
      _documentsBoxInstance,
    ];

    int totalSize = 0;
    for (final box in boxes) {
      totalSize += await box.length;
    }

    return totalSize;
  }

  Future<void> optimizeStorage() async {
    await _userBoxInstance.compact();
    await _biensBoxInstance.compact();
    await _contratsBoxInstance.compact();
    await _paiementsBoxInstance.compact();
    await _settingsBoxInstance.compact();
    await _documentsBoxInstance.compact();
  }

  void dispose() {
    _userBoxInstance.close();
    _biensBoxInstance.close();
    _contratsBoxInstance.close();
    _paiementsBoxInstance.close();
    _settingsBoxInstance.close();
    _documentsBoxInstance.close();
  }
}
