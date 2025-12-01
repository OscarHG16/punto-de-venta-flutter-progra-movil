import 'package:flutter/foundation.dart';
import '../models/customer_dto.dart';
import '../services/customer_service.dart';

/// Provider para manejar el estado de los clientes
class CustomerProvider extends ChangeNotifier {
  final CustomerService _customerService = CustomerService();

  // Estado
  List<CustomerDTO> _customers = [];
  bool _isLoading = false;
  String? _error;
  String? _currentCompanyId;

  // Getters
  List<CustomerDTO> get customers => _customers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasCustomers => _customers.isNotEmpty;

  /// Cargar clientes desde Firebase
  Future<void> loadCustomers(
    String companyId, {
    bool forceRefresh = false,
  }) async {
    if (_customers.isNotEmpty &&
        !forceRefresh &&
        _currentCompanyId == companyId) {
      return;
    }

    _currentCompanyId = companyId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _customers = await _customerService.getActiveCustomers(companyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error al cargar clientes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refrescar clientes (pull-to-refresh)
  Future<void> refreshCustomers(String companyId) async {
    return loadCustomers(companyId, forceRefresh: true);
  }

  /// Agregar un nuevo cliente
  void addCustomer(CustomerDTO customer) {
    _customers.add(customer);
    notifyListeners();
  }

  /// Actualizar un cliente existente
  void updateCustomer(CustomerDTO customer) {
    final index = _customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      _customers[index] = customer;
      notifyListeners();
    }
  }

  /// Eliminar un cliente
  void removeCustomer(String customerId) {
    _customers.removeWhere((c) => c.id == customerId);
    notifyListeners();
  }

  /// Buscar clientes
  List<CustomerDTO> searchCustomers(String query) {
    if (query.isEmpty) return _customers;

    final lowerQuery = query.toLowerCase();
    return _customers.where((customer) {
      return (customer.name?.toLowerCase().contains(lowerQuery) ?? false) ||
          (customer.email?.toLowerCase().contains(lowerQuery) ?? false) ||
          (customer.phone?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Limpiar datos
  void clear() {
    _customers = [];
    _isLoading = false;
    _error = null;
    _currentCompanyId = null;
    notifyListeners();
  }
}
