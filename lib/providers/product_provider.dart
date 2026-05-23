import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_service.dart';

/// ProductProvider — the single source of truth for product data.
///
/// Architecture notes:
/// - Extends [ChangeNotifier] so listeners (widgets) rebuild on [notifyListeners].
/// - Never holds a BuildContext. Never imports Flutter widgets.
/// - Delegates ALL network work to [ProductService] and only manages state here.
/// - Exposes immutable copies of state via getters to prevent accidental mutation.
///
/// State machine:
///  idle → loading → (success: products loaded) | (error: _errorMessage set)
///
/// Rule: call [notifyListeners] ONLY from methods, never from build().
class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  // ── Private state ──────────────────────────────────────────────────────────

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ── Public getters (read-only views into private state) ───────────────────

  /// An unmodifiable view of the current product list.
  /// Widgets must not mutate this list directly.
  List<Product> get products => List.unmodifiable(_products);

  /// True while an async operation (fetch / add / update / delete) is in progress.
  bool get isLoading => _isLoading;

  /// Non-null when the last operation failed. Null when everything is fine.
  String? get errorMessage => _errorMessage;

  /// Convenience getter — true when [_errorMessage] is set.
  bool get hasError => _errorMessage != null;

  /// True when the list is empty AND we are not currently loading.
  bool get isEmpty => !_isLoading && _products.isEmpty && !hasError;

  // ── Internal helpers ───────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // ── CRUD methods ───────────────────────────────────────────────────────────

  /// Fetches all products from the API and stores them in [_products].
  ///
  /// Flow:
  /// 1. Set loading = true and clear any previous error.
  /// 2. Await the service call.
  /// 3. On success: store the result.
  /// 4. On failure: capture the error message.
  /// 5. Always: set loading = false and notify listeners.
  Future<void> fetchProducts() async {
    _setLoading(true);
    _clearError();

    try {
      final fetchedProducts = await _service.fetchProducts();
      _products = fetchedProducts;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sends a POST request and appends the returned product to [_products].
  ///
  /// crudcrud returns the saved object with its auto-generated _id, so we
  /// add THAT object (not the input) to maintain correct id references.
  Future<void> addProduct(Product product) async {
    _clearError();

    try {
      final savedProduct = await _service.createProduct(product);
      _products = [..._products, savedProduct];
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      // Re-throw so the form screen can detect failure and NOT pop.
      rethrow;
    }
  }

  /// Sends a PUT request and replaces the matching item in [_products].
  ///
  /// We locate the item by [product.id] using [indexWhere] and replace it
  /// in-place so the list order is preserved.
  Future<void> updateProduct(Product product) async {
    _clearError();

    try {
      await _service.updateProduct(product);
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        final updated = List<Product>.from(_products);
        updated[index] = product;
        _products = updated;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  /// Sends a DELETE request and removes the matching item from [_products].
  Future<void> deleteProduct(String id) async {
    _clearError();

    try {
      await _service.deleteProduct(id);
      _products = _products.where((p) => p.id != id).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }
}
