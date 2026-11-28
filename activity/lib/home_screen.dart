import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'product.dart';
import 'product_bloc.dart';
import 'settings_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.settings,
    required this.isDark,
    required this.onThemeChanged,
  });
  final SettingsService settings;
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Product Explorer'),
      actions: [
        const Icon(Icons.dark_mode_outlined),
        Switch(value: isDark, onChanged: onThemeChanged),
        IconButton(
          tooltip: 'Refresh products',
          icon: const Icon(Icons.refresh),
          onPressed: () => context.read<ProductBloc>().add(LoadProducts()),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search products',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (query) =>
                  context.read<ProductBloc>().add(SearchProducts(query)),
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.error) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'No saved products yet. Connect to load them.',
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () =>
                              context.read<ProductBloc>().add(LoadProducts()),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }
                final categories = {
                  ...state.categories,
                  if (state.category != null) state.category!,
                };
                final products = state.visibleProducts;
                return Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        spacing: 8,
                        children: [
                          for (final category in <String?>[null, ...categories])
                            ChoiceChip(
                              label: Text(category ?? 'All'),
                              selected: state.category == category,
                              onSelected: (_) async {
                                context.read<ProductBloc>().add(
                                  FilterByCategory(category),
                                );
                                await settings.setLastCategory(category);
                              },
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text('${products.length} products'),
                      ),
                    ),
                    Expanded(
                      child: products.isEmpty
                          ? const Center(
                              child: Text('No products match your filters.'),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) => GridView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount:
                                          (constraints.maxWidth / 190)
                                              .floor()
                                              .clamp(1, 6),
                                      mainAxisExtent: 300,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                    ),
                                itemCount: products.length,
                                itemBuilder: (context, index) =>
                                    _ProductCard(product: products[index]),
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final Product product;
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(product.title),
          content: SingleChildScrollView(child: Text(product.description)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Image.network(
                  product.image,
                  fit: BoxFit.contain,
                  errorBuilder: (_, error, stackTrace) =>
                      const Icon(Icons.shopping_bag_outlined, size: 64),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(
              product.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text('Rating: ${product.rating.toStringAsFixed(1)} / 5'),
          ],
        ),
      ),
    ),
  );
}
