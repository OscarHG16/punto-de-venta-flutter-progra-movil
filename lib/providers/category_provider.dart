import 'package:flutter/foundation.dart';
import '../models/category_dto.dart';
import '../services/category_service.dart';

/// Provider para manejar el estado de las categorías
class CategoryProvider extends ChangeNotifier {
  final CategoryService _categoryService = CategoryService();

  // Estado
  List<CategoryDTO> _categories = [];
  bool _isLoading = false;
  String? _error;
  String? _currentCompanyId;

  // Getters
  List<CategoryDTO> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasCategories => _categories.isNotEmpty;

  /// Cargar categorías desde Firebase
  Future<void> loadCategories(
    String companyId, {
    bool forceRefresh = false,
  }) async {
    if (_categories.isNotEmpty &&
        !forceRefresh &&
        _currentCompanyId == companyId) {
      return;
    }

    _currentCompanyId = companyId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _categoryService.getActiveCategories(companyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error al cargar categorías: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refrescar categorías (pull-to-refresh)
  Future<void> refreshCategories(String companyId) async {
    return loadCategories(companyId, forceRefresh: true);
  }

  /// Agregar una nueva categoría
  void addCategory(CategoryDTO category) {
    _categories.add(category);
    notifyListeners();
  }

  /// Actualizar una categoría existente
  void updateCategory(CategoryDTO category) {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      notifyListeners();
    }
  }

  /// Eliminar una categoría
  void removeCategory(String categoryId) {
    _categories.removeWhere((c) => c.id == categoryId);
    notifyListeners();
  }

  /// Buscar categoría por ID
  CategoryDTO? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((c) => c.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  /// Limpiar datos
  void clear() {
    _categories = [];
    _isLoading = false;
    _error = null;
    _currentCompanyId = null;
    notifyListeners();
  }
}
