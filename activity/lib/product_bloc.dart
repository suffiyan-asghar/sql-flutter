import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'api_service.dart';
import 'database_helper.dart';
import 'product.dart';

sealed class ProductEvent {}

class LoadProducts extends ProductEvent {}

class FilterByCategory extends ProductEvent {
  FilterByCategory(this.category);
  final String? category;
}

class SearchProducts extends ProductEvent {
  SearchProducts(this.query);
  final String query;
}

class ProductState {
  const ProductState({
    this.allProducts = const [],
    this.category,
    this.query = '',
    this.loading = true,
    this.error = false,
  });
  final List<Product> allProducts;
  final String? category;
  final String query;
  final bool loading;
  final bool error;

  List<Product> get visibleProducts => allProducts
      .where(
        (product) =>
            (category == null || product.category == category) &&
            product.title.toLowerCase().contains(query.trim().toLowerCase()),
      )
      .toList();

  List<String> get categories =>
      (allProducts.map((p) => p.category).toSet().toList()..sort());

  ProductState copyWith({
    List<Product>? allProducts,
    String? category,
    bool clearCategory = false,
    String? query,
    bool? loading,
    bool? error,
  }) => ProductState(
    allProducts: allProducts ?? this.allProducts,
    category: clearCategory ? null : category ?? this.category,
    query: query ?? this.query,
    loading: loading ?? this.loading,
    error: error ?? this.error,
  );
}

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc({
    required this.api,
    required DatabaseHelper database,
    String? initialCategory,
  }) : _db = database,
       super(ProductState(category: initialCategory)) {
    on<LoadProducts>(_loadProducts);
    on<FilterByCategory>(
      (event, emit) => emit(
        state.copyWith(
          category: event.category,
          clearCategory: event.category == null,
        ),
      ),
    );
    on<SearchProducts>(
      (event, emit) => emit(state.copyWith(query: event.query)),
    );
  }
  final ApiService api;
  final DatabaseHelper _db;
  bool _loading = false;

  Future<void> _loadProducts(
    LoadProducts event,
    Emitter<ProductState> emit,
  ) async {
    if (_loading) return;
    _loading = true;
    try {
      try {
        final cached = await _db.getCachedProducts();
        if (cached.isNotEmpty) {
          emit(
            state.copyWith(allProducts: cached, loading: false, error: false),
          );
        } else if (state.allProducts.isEmpty) {
          emit(state.copyWith(loading: true, error: false));
        }
      } catch (error) {
        debugPrint('Could not read product cache: $error');
      }
      try {
        final fresh = await api.fetchAllProducts();
        try {
          await _db.cacheProducts(fresh);
          debugPrint('Cached ${fresh.length} products.');
        } catch (error) {
          debugPrint('Could not save product cache: $error');
        }
        // Do not rebuild for an unchanged background refresh.
        final changed =
            state.allProducts.length != fresh.length ||
            Iterable<int>.generate(fresh.length).any(
              (index) => !mapEquals(
                state.allProducts[index].toMap(),
                fresh[index].toMap(),
              ),
            );
        if (changed || state.loading || state.error) {
          emit(
            state.copyWith(allProducts: fresh, loading: false, error: false),
          );
        }
      } catch (_) {
        emit(state.copyWith(loading: false, error: state.allProducts.isEmpty));
      }
    } finally {
      _loading = false;
    }
  }
}
