on<LoadProducts>((event, emit) async {
 final cached = await _db.getCachedProducts();
 if (cached.isNotEmpty) {
 emit(state.copyWith(
 loading: false,
 allProducts: cached,
 visibleProducts: cached,
 ));
 } else {
 emit(state.copyWith(loading: true));
 }
 try {
 final fresh = await _api.fetchAllProducts();
 await _db.cacheProducts(fresh);
 emit(state.copyWith(
 loading: false,
 allProducts: fresh,
 visibleProducts: fresh,
 ));
 } catch (_) {
 // No internet and nothing cached yet —
 // only then does the user actually see an error.
 if (cached.isEmpty) {
 emit(state.copyWith(loading: false, error: true));
 }
 }
});