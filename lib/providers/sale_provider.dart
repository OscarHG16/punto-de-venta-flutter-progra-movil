import 'package:flutter/foundation.dart';
import '../models/sale_dto.dart';
import '../services/sale_service.dart';

/// Provider para manejar el estado de las ventas
class SaleProvider extends ChangeNotifier {
  final SaleService _saleService = SaleService();

  // Estado
  List<SaleDTO> _sales = [];
  bool _isLoading = false;
  String? _error;
  String? _currentCompanyId;

  // Getters
  List<SaleDTO> get sales => _sales;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasSales => _sales.isNotEmpty;

  /// Cargar ventas desde Firebase
  Future<void> loadSales(String companyId, {bool forceRefresh = false}) async {
    if (_sales.isNotEmpty && !forceRefresh && _currentCompanyId == companyId) {
      return;
    }

    _currentCompanyId = companyId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _sales = await _saleService.getAll(companyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error al cargar ventas: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refrescar ventas (pull-to-refresh)
  Future<void> refreshSales(String companyId) async {
    return loadSales(companyId, forceRefresh: true);
  }

  /// Agregar una nueva venta
  void addSale(SaleDTO sale) {
    _sales.insert(0, sale); // Insertar al inicio para que aparezca primero
    notifyListeners();
  }

  /// Actualizar una venta existente
  void updateSale(SaleDTO sale) {
    final index = _sales.indexWhere((s) => s.id == sale.id);
    if (index != -1) {
      _sales[index] = sale;
      notifyListeners();
    }
  }

  /// Eliminar una venta
  void removeSale(String saleId) {
    _sales.removeWhere((s) => s.id == saleId);
    notifyListeners();
  }

  /// Filtrar ventas por fecha
  List<SaleDTO> filterByDateRange(DateTime start, DateTime end) {
    return _sales.where((sale) {
      if (sale.saleDate == null) return false;
      return sale.saleDate!.isAfter(start) && sale.saleDate!.isBefore(end);
    }).toList();
  }

  /// Limpiar datos
  void clear() {
    _sales = [];
    _isLoading = false;
    _error = null;
    _currentCompanyId = null;
    notifyListeners();
  }
}
