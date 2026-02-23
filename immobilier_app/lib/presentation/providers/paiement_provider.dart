import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:immobilier_app/data/models/paiement_model.dart';
import 'package:immobilier_app/data/repositories/paiement_repository.dart';

class PaiementProvider with ChangeNotifier {
  final PaiementRepository _paiementRepository;

  List<PaiementModel> _paiements = [];
  List<PaiementModel> _filteredPaiements = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _currentFilter = 'all';

  PaiementProvider(this._paiementRepository);

  // Getters
  List<PaiementModel> get paiements => _paiements;
  List<PaiementModel> get filteredPaiements => _filteredPaiements;
  bool get isLoading => _isLoading;
  String? get error => _error;
  PaiementModel? get currentPaiement =>
      _paiements.isNotEmpty ? _paiements.first : null;

  List<PaiementModel> get pendingPaiements =>
      _paiements.where((paiement) => paiement.isPending).toList();

  List<PaiementModel> get paidPaiements =>
      _paiements.where((paiement) => paiement.isPaid).toList();

  List<PaiementModel> get overduePaiements =>
      _paiements.where((paiement) => paiement.isOverdue).toList();

  List<PaiementModel> get recentPaiements => _paiements.take(5).toList();

  double get currentMonthRevenue {
    final now = DateTime.now();
    return _paiements
        .where((p) =>
            p.isPaid &&
            p.paymentDate != null &&
            p.paymentDate!.month == now.month &&
            p.paymentDate!.year == now.year)
        .fold(0.0, (sum, p) => sum + p.montant);
  }

  // Load paiements from repository
  Future<void> loadPaiements() async {
    _setLoading(true);
    _error = null;

    try {
      final paiements = await _paiementRepository.getPaiements();
      _paiements = paiements;
      _applyFilters();
    } catch (e) {
      _error = 'Erreur lors du chargement des paiements';
    } finally {
      _setLoading(false);
    }
  }

  // Refresh paiements
  Future<void> refreshPaiements() async {
    await loadPaiements();
  }

  // Add new paiement
  Future<bool> addPaiement(PaiementModel paiement) async {
    _setLoading(true);
    _error = null;

    try {
      final created = await _paiementRepository.createPaiement(paiement);
      _paiements.insert(0, created);
      _applyFilters();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de l\'ajout du paiement';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update existing paiement
  Future<bool> updatePaiement(PaiementModel paiement) async {
    _setLoading(true);
    _error = null;

    try {
      final updated = await _paiementRepository.updatePaiement(
        paiement.paiementId,
        paiement,
      );
      final index =
          _paiements.indexWhere((p) => p.paiementId == paiement.paiementId);
      if (index != -1) {
        _paiements[index] = updated;
        _applyFilters();
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = 'Erreur lors de la mise à jour du paiement';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Mark paiement as paid
  Future<bool> markAsPaid(String paiementId) async {
    _setLoading(true);
    _error = null;

    try {
      final updated = await _paiementRepository.markAsPaid(paiementId);
      if (updated != null) {
        final index = _paiements.indexWhere((p) => p.paiementId == paiementId);
        if (index != -1) {
          _paiements[index] = updated;
          _applyFilters();
          notifyListeners();
        }
      }
      return true;
    } catch (e) {
      _error = 'Erreur lors du marquage du paiement';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Search paiements
  void searchPaiements(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  // Filter paiements
  void filterPaiements(String filter) {
    _currentFilter = filter;
    _applyFilters();
  }

  // Apply both search and filter
  void _applyFilters() {
    List<PaiementModel> result = _paiements;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((paiement) {
        return paiement.reference.toLowerCase().contains(_searchQuery) ||
            paiement.notes?.toLowerCase().contains(_searchQuery) == true;
      }).toList();
    }

    // Apply status filter
    if (_currentFilter != 'all') {
      result = result.where((paiement) {
        if (_currentFilter == 'pending') return paiement.isPending;
        if (_currentFilter == 'paid') return paiement.isPaid;
        if (_currentFilter == 'overdue') return paiement.isOverdue;
        return paiement.status == _currentFilter;
      }).toList();
    }

    // Sort by due date (oldest first)
    result.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });

    _filteredPaiements = result;
    notifyListeners();
  }

  // Get paiement by ID
  PaiementModel? getPaiementById(String paiementId) {
    try {
      return _paiements.firstWhere(
        (paiement) => paiement.paiementId == paiementId,
      );
    } catch (e) {
      return null;
    }
  }

  // Get paiements by contrat ID
  List<PaiementModel> getPaiementsByContratId(String contratId) {
    return _paiements
        .where((paiement) => paiement.contratId == contratId)
        .toList();
  }

  // Get paiements by tenant ID
  List<PaiementModel> getPaiementsByTenantId(String tenantId) {
    return _paiements
        .where((paiement) => paiement.tenantId == tenantId)
        .toList();
  }

  // Get statistics
  Map<String, dynamic> getStatistics() {
    final now = DateTime.now();
    final thisMonthPaiements = _paiements
        .where((p) =>
            p.datePaiement.month == now.month &&
            p.datePaiement.year == now.year)
        .toList();

    return {
      'total': _paiements.length,
      'pending': pendingPaiements.length,
      'paid': paidPaiements.length,
      'overdue': overduePaiements.length,
      'totalAmount': _paiements.fold(0.0, (sum, p) => sum + p.montant),
      'thisMonthTotal':
          thisMonthPaiements.fold(0.0, (sum, p) => sum + p.montant),
      'thisMonthPending': thisMonthPaiements.where((p) => p.isPending).length,
    };
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Load local paiements
  Future<void> loadLocalPaiements() async {
    _setLoading(true);
    try {
      final localPaiements = await _paiementRepository.getLocalPaiements();
      _paiements = localPaiements;
      _applyFilters();
    } catch (e) {
      _error = 'Erreur lors du chargement local';
    } finally {
      _setLoading(false);
    }
  }

  // Sync with server
  Future<void> syncWithServer() async {
    await _paiementRepository.syncLocalPaiements();
    await loadPaiements();
  }

  // Generate receipt
  Future<Uint8List?> generateReceipt(String paiementId) async {
    _setLoading(true);
    try {
      final receipt = await _paiementRepository.generateReceipt(paiementId);
      return receipt;
    } catch (e) {
      _error = 'Erreur lors de la génération du reçu';
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Get upcoming paiements
  List<PaiementModel> getUpcomingPaiements({int days = 7}) {
    final now = DateTime.now();
    final limit = now.add(Duration(days: days));

    return _paiements
        .where((p) =>
            p.isPending &&
            p.dueDate != null &&
            p.dueDate!.isAfter(now) &&
            p.dueDate!.isBefore(limit))
        .toList();
  }

  // Check for overdue paiements
  bool hasOverduePaiements() {
    return overduePaiements.isNotEmpty;
  }
}
