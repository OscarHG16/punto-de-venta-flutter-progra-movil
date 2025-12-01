import 'package:flutter/foundation.dart';
import '../models/product_variety_dto.dart';
import '../services/product_variety_service.dart';

/// Provider para manejar el estado de las variedades de productos
class VarietyProvider extends ChangeNotifier {
  final ProductVarietyService _varietyService = ProductVarietyService();

  // Estado
  List<ProductVarietyDTO> _varieties = [];
  bool _isLoading = false;
  String? _error;
  String? _currentCompanyId;

  // Getters
  List<ProductVarietyDTO> get varieties => _varieties;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasVarieties => _varieties.isNotEmpty;

  /// Cargar variedades desde Firebase
  Future<void> loadVarieties(
    String companyId, {
    bool forceRefresh = false,
  }) async {
    if (_varieties.isNotEmpty &&
        !forceRefresh &&
        _currentCompanyId == companyId) {
      return;
    }

    _currentCompanyId = companyId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _varieties = await _varietyService.getActiveVarieties(companyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error al cargar variedades: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refrescar variedades (pull-to-refresh)
  Future<void> refreshVarieties(String companyId) async {
    return loadVarieties(companyId, forceRefresh: true);
  }

  /// Agregar una nueva variedad
  void addVariety(ProductVarietyDTO variety) {
    _varieties.add(variety);
    notifyListeners();
  }

  /// Actualizar una variedad existente
  void updateVariety(ProductVarietyDTO variety) {
    final index = _varieties.indexWhere((v) => v.id == variety.id);
    if (index != -1) {
      _varieties[index] = variety;
      notifyListeners();
    }
  }

  /// Eliminar una variedad
  void removeVariety(String varietyId) {
    _varieties.removeWhere((v) => v.id == varietyId);
    notifyListeners();
  }

  /// Obtener variedades de un producto específico
  List<ProductVarietyDTO> getVarietiesByProduct(String productId) {
    return _varieties.where((v) => v.productId == productId).toList();
  }

  /// Limpiar datos
  void clear() {
    _varieties = [];
    _isLoading = false;
    _error = null;
    _currentCompanyId = null;
    notifyListeners();
  }
}
