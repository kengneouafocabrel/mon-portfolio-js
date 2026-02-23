import 'package:flutter/material.dart';
import 'package:immobilier_app/data/models/bien_model.dart';
import 'package:immobilier_app/data/repositories/bien_repository.dart';

class BienProvider with ChangeNotifier {
  final BienRepository _bienRepository;

  List<BienModel> _biens = [];
  List<BienModel> _filteredBiens = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _currentFilter = 'all';

  BienProvider(this._bienRepository);

  // Getters
  List<BienModel> get biens => _biens;
  List<BienModel> get filteredBiens => _filteredBiens;
  bool get isLoading => _isLoading;
  String? get error => _error;
  BienModel? get currentBien => _biens.isNotEmpty ? _biens.first : null;

  List<BienModel> get availableBiens =>
      _biens.where((bien) => bien.isAvailable).toList();

  List<BienModel> get occupiedBiens =>
      _biens.where((bien) => bien.isOccupied).toList();

  // Load biens from repository
  Future<void> loadBiens() async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _bienRepository.getBiens();
      if (response.success && response.data != null) {
        _biens = response.data!;
        _applyFilters();
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = 'Erreur lors du chargement des biens';
    } finally {
      _setLoading(false);
    }
  }

  // Refresh biens
  Future<void> refreshBiens() async {
    await loadBiens();
  }

  // Add new bien
  Future<bool> addBien(BienModel bien) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _bienRepository.createBien(bien);
      if (response.success && response.data != null) {
        _biens.insert(0, response.data!);
        _applyFilters();
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de l\'ajout du bien';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Alias for addBien
  Future<bool> createBien(BienModel bien) => addBien(bien);

  // Update existing bien
  Future<bool> updateBien(BienModel bien) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _bienRepository.updateBien(bien.bienId, bien);
      if (response.success && response.data != null) {
        final index = _biens.indexWhere((b) => b.bienId == bien.bienId);
        if (index != -1) {
          _biens[index] = response.data!;
          _applyFilters();
          notifyListeners();
        }
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la mise à jour du bien';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete bien
  Future<bool> deleteBien(String bienId) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _bienRepository.deleteBien(bienId);
      if (response.success) {
        _biens.removeWhere((bien) => bien.bienId == bienId);
        _applyFilters();
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la suppression du bien';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Search biens
  void searchBiens(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  // Filter biens
  void filterBiens(String filter) {
    _currentFilter = filter;
    _applyFilters();
  }

  // Apply both search and filter
  void _applyFilters() {
    List<BienModel> result = _biens;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((bien) {
        return bien.address.toLowerCase().contains(_searchQuery) ||
            bien.city.toLowerCase().contains(_searchQuery) ||
            bien.reference.toLowerCase().contains(_searchQuery) ||
            bien.type.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    // Apply status filter
    if (_currentFilter != 'all') {
      result = result.where((bien) {
        return bien.status == _currentFilter;
      }).toList();
    }

    _filteredBiens = result;
    notifyListeners();
  }

  // Get bien by ID
  BienModel? getBienById(String bienId) {
    try {
      return _biens.firstWhere(
        (bien) => bien.bienId == bienId,
      );
    } catch (e) {
      return null;
    }
  }

  // Get statistics
  Map<String, dynamic> getStatistics() {
    return {
      'total': _biens.length,
      'available': availableBiens.length,
      'occupied': occupiedBiens.length,
      'underMaintenance': _biens.where((b) => b.isUnderMaintenance).length,
      'totalRent': _biens.fold(0.0, (sum, bien) => sum + bien.totalAmount),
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

  // Load local biens
  Future<void> loadLocalBiens() async {
    _setLoading(true);
    try {
      final localBiens = await _bienRepository.getLocalBiens();
      _biens = localBiens;
      _applyFilters();
    } catch (e) {
      _error = 'Erreur lors du chargement local';
    } finally {
      _setLoading(false);
    }
  }

  // Sync with server
  Future<void> syncWithServer() async {
    await _bienRepository.syncLocalBiens();
    await loadBiens();
  }
}
