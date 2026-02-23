import 'package:flutter/material.dart';
import 'package:immobilier_app/data/models/contrat_model.dart';
import 'package:immobilier_app/data/repositories/contrat_repository.dart';

class ContratProvider with ChangeNotifier {
  final ContratRepository _contratRepository;

  List<ContratModel> _contrats = [];
  List<ContratModel> _filteredContrats = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _currentFilter = 'all';

  ContratProvider(this._contratRepository);

  // Getters
  List<ContratModel> get contrats => _contrats;
  List<ContratModel> get filteredContrats => _filteredContrats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ContratModel? get currentContrat =>
      _contrats.isNotEmpty ? _contrats.first : null;

  List<ContratModel> get activeContrats =>
      _contrats.where((contrat) => contrat.isActive).toList();

  List<ContratModel> get expiredContrats =>
      _contrats.where((contrat) => contrat.isExpired).toList();

  List<ContratModel> get expiringContrats =>
      _contrats.where((contrat) => contrat.needsRenewal).toList();

  // Load contrats from repository
  Future<void> loadContrats() async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _contratRepository.getContrats();
      if (response.success && response.data != null) {
        _contrats = response.data!;
        _applyFilters();
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = 'Erreur lors du chargement des contrats';
    } finally {
      _setLoading(false);
    }
  }

  // Refresh contrats
  Future<void> refreshContrats() async {
    await loadContrats();
  }

  // Add new contrat
  Future<bool> addContrat(ContratModel contrat) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _contratRepository.createContrat(contrat);
      if (response.success && response.data != null) {
        _contrats.insert(0, response.data!);
        _applyFilters();
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de l\'ajout du contrat';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update existing contrat
  Future<bool> updateContrat(ContratModel contrat) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _contratRepository.updateContrat(
        contrat.contratId,
        contrat,
      );
      if (response.success && response.data != null) {
        final index =
            _contrats.indexWhere((c) => c.contratId == contrat.contratId);
        if (index != -1) {
          _contrats[index] = response.data!;
          _applyFilters();
          notifyListeners();
        }
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la mise à jour du contrat';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Renew contrat
  Future<bool> renewContrat({
    required String contratId,
    required DateTime newEndDate,
    double? newRentAmount,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _contratRepository.renewContrat(
        contratId,
        newEndDate,
        newRentAmount,
      );
      if (response.success && response.data != null) {
        final index = _contrats.indexWhere((c) => c.contratId == contratId);
        if (index != -1) {
          _contrats[index] = response.data!;
          _applyFilters();
          notifyListeners();
        }
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors du renouvellement du contrat';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Terminate contrat
  Future<bool> terminateContrat({
    required String contratId,
    required String reason,
    required DateTime terminationDate,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _contratRepository.terminateContrat(
        contratId,
        reason,
        terminationDate,
      );
      if (response.success && response.data != null) {
        final index = _contrats.indexWhere((c) => c.contratId == contratId);
        if (index != -1) {
          _contrats[index] = response.data!;
          _applyFilters();
          notifyListeners();
        }
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la résiliation du contrat';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Search contrats
  void searchContrats(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  // Filter contrats
  void filterContrats(String filter) {
    _currentFilter = filter;
    _applyFilters();
  }

  // Apply both search and filter
  void _applyFilters() {
    List<ContratModel> result = _contrats;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((contrat) {
        return contrat.contractNumber.toLowerCase().contains(_searchQuery) ||
            contrat.terms.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    // Apply status filter
    if (_currentFilter != 'all') {
      result = result.where((contrat) {
        if (_currentFilter == 'active') return contrat.isActive;
        if (_currentFilter == 'expired') return contrat.isExpired;
        if (_currentFilter == 'expiring') return contrat.needsRenewal;
        return contrat.status == _currentFilter;
      }).toList();
    }

    _filteredContrats = result;
    notifyListeners();
  }

  // Get contrat by ID
  ContratModel? getContratById(String contratId) {
    try {
      return _contrats.firstWhere(
        (contrat) => contrat.contratId == contratId,
      );
    } catch (e) {
      return null;
    }
  }

  // Get contrats by bien ID
  List<ContratModel> getContratsByBienId(String bienId) {
    return _contrats.where((contrat) => contrat.bienId == bienId).toList();
  }

  // Get contrats by tenant ID
  List<ContratModel> getContratsByTenantId(String tenantId) {
    return _contrats.where((contrat) => contrat.tenantId == tenantId).toList();
  }

  // Get statistics
  Map<String, dynamic> getStatistics() {
    return {
      'total': _contrats.length,
      'active': activeContrats.length,
      'expired': expiredContrats.length,
      'expiring': expiringContrats.length,
      'totalRent':
          _contrats.fold(0.0, (sum, contrat) => sum + contrat.monthlyRent),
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

  // Load local contrats
  Future<void> loadLocalContrats() async {
    _setLoading(true);
    try {
      final localContrats = await _contratRepository.getLocalContrats();
      _contrats = localContrats;
      _applyFilters();
    } catch (e) {
      _error = 'Erreur lors du chargement local';
    } finally {
      _setLoading(false);
    }
  }

  // Sync with server
  Future<void> syncWithServer() async {
    await _contratRepository.syncLocalContrats();
    await loadContrats();
  }

  // Generate PDF for contrat
  Future<Map<String, dynamic>?> generateContratPDF(String contratId) async {
    _setLoading(true);
    try {
      final response = await _contratRepository.generateContratPDF(contratId);
      if (response.success) {
        return response.data;
      }
      return null;
    } catch (e) {
      _error = 'Erreur lors de la génération du PDF';
      return null;
    } finally {
      _setLoading(false);
    }
  }
}
