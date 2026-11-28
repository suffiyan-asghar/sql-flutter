# Product Explorer - Offline Storage Class Activity

Implementation of `OfflineStorage-Class-Activity-ProductExplorer.pdf`.

- `settings_service.dart`: saves dark mode and the last selected category with shared_preferences.
- `database_helper.dart`: creates the SQLite cached_products table and provides cache, read, and clear methods.
- `product_bloc.dart`: shows cached products first and refreshes from the API in the background. Preserves cached products when offline and keeps search and category filters active.
- `product.dart` and `api_service.dart`: product model and Fake Store API loading.
- `main.dart` and `home_screen.dart`: saved theme, search, category chips, product grid, and refresh controls.

Run from this directory with `flutter pub get`, then `flutter run` on Android or iOS. The standard sqflite plugin also supports macOS; Windows, Linux, and web database storage require additional setup.

Product details are cached locally. Image URLs are saved, but image files are not downloaded for offline use; unavailable images display a placeholder.
