import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/product_provider.dart';
import 'views/home/home_screen.dart';

/// App entry point.
///
/// [MultiProvider] wraps the entire widget tree, making [ProductProvider]
/// available to every screen without manual prop-drilling.
///
/// [ChangeNotifierProvider] both creates AND disposes the provider:
/// - Creates: calls the factory when first accessed.
/// - Disposes: calls [ChangeNotifier.dispose] when the provider leaves the tree.
void main() {
  runApp(const ProductCatalogApp());
}

class ProductCatalogApp extends StatelessWidget {
  const ProductCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ProductProvider is registered at the root so any screen can read it.
        // Use context.read<ProductProvider>() to call methods.
        // Use context.watch<ProductProvider>() or Consumer<ProductProvider>
        // inside build() to react to state changes.
        ChangeNotifierProvider(create: (_) => ProductProvider()),

        // Add more providers here as the app grows, e.g.:
        // ChangeNotifierProvider(create: (_) => CartProvider()),
        // ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'Product Catalog',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const HomeScreen(),
      ),
    );
  }
}
