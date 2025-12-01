import 'package:flutter/foundation.dart';
import '../models/product_dto.dart';
import '../services/product_service.dart';

/// Provider para manejar el estado de los productos
class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  // Estado
  List<ProductDTO> _products = [];
  bool _isLoading = false;
  String? _error;
  String? _currentCompanyId;

  // Getters
  List<ProductDTO> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasProducts => _products.isNotEmpty;

  /// Cargar productos desde Firebase
  Future<void> loadProducts(
    String companyId, {
    bool forceRefresh = false,
  }) async {
    // Si ya tenemos productos y no es refresh forzado, no recargar
    if (_products.isNotEmpty &&
        !forceRefresh &&
        _currentCompanyId == companyId) {
      return;
    }

    _currentCompanyId = companyId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _productService.getActiveProducts(companyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error al cargar productos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refrescar productos (pull-to-refresh)
  Future<void> refreshProducts(String companyId) async {
    return loadProducts(companyId, forceRefresh: true);
  }

  /// Agregar un nuevo producto
  void addProduct(ProductDTO product) {
    _products.add(product);
    notifyListeners();
  }

  /// Actualizar un producto existente
  void updateProduct(ProductDTO product) {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      notifyListeners();
    }
  }

  /// Eliminar un producto
  void removeProduct(String productId) {
    _products.removeWhere((p) => p.id == productId);
    notifyListeners();
  }

  /// Buscar productos por nombre
  List<ProductDTO> searchProducts(String query) {
    if (query.isEmpty) return _products;

    final lowerQuery = query.toLowerCase();
    return _products.where((product) {
      return (product.name?.toLowerCase().contains(lowerQuery) ?? false) ||
          (product.description?.toLowerCase().contains(lowerQuery) ?? false) ||
          (product.sku?.toLowerCase().contains(lowerQuery) ?? false) ||
          (product.barcode?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Filtrar productos por categoría
  List<ProductDTO> filterByCategory(String? categoryId) {
    if (categoryId == null) return _products;
    return _products.where((p) => p.categoryId == categoryId).toList();
  }

  /// Limpiar datos (útil al cerrar sesión)
  void clear() {
    _products = [];
    _isLoading = false;
    _error = null;
    _currentCompanyId = null;
    notifyListeners();
  }
}
