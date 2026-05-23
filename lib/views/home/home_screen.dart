import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../product_form/product_form_screen.dart';
import 'widgets/empty_state.dart';
import 'widgets/loading_state.dart';
import 'widgets/product_card.dart';

/// HomeScreen — the root screen of the Product Catalog Manager.
///
/// Responsibilities:
/// - Trigger the initial product fetch in [initState].
/// - Use [Consumer<ProductProvider>] to react to every state change.
/// - Render the correct sub-state: loading → error → empty → list.
/// - Navigate to [ProductFormScreen] for Add and Edit operations.
/// - Show a confirmation dialog before deleting a product.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Use Future.microtask to defer the context.read() call until the widget
    // is fully mounted and Provider's InheritedWidget is attached to the tree.
    // Alternative: WidgetsBinding.instance.addPostFrameCallback((_) { ... })
    Future.microtask(
      () => context.read<ProductProvider>().fetchProducts(),
    );
  }

  // ── Navigation helpers ─────────────────────────────────────────────────────

  /// Opens the Add Product form (no product argument = add mode).
  void _openAddForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductFormScreen(),
      ),
    );
  }

  /// Opens the Edit Product form with the existing [product] pre-filled.
  void _openEditForm(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(product: product),
      ),
    );
  }

  // ── Delete confirmation dialog ─────────────────────────────────────────────

  /// Shows a confirmation dialog before deleting [product].
  /// Only calls [deleteProduct] after the user confirms.
  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Product',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
            children: [
              const TextSpan(text: 'Are you sure you want to delete '),
              TextSpan(
                text: '"${product.name}"',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const TextSpan(text: '? This action cannot be undone.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(88, 40),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<ProductProvider>().deleteProduct(product.id!);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${product.name}" deleted.'),
            backgroundColor: AppColors.textPrimary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          // Refresh button — allows manual re-fetch at any time
          Consumer<ProductProvider>(
            builder: (_, provider, __) {
              return IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh',
                onPressed: provider.isLoading
                    ? null
                    : () => context.read<ProductProvider>().fetchProducts(),
              );
            },
          ),
        ],
      ),

      // ── Body: Consumer rebuilds this subtree on every notifyListeners() ──
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          // ── 1. Loading state ──
          if (provider.isLoading) {
            return const SingleChildScrollView(
              child: LoadingState(),
            );
          }

          // ── 2. Error state ──
          if (provider.hasError) {
            return _ErrorState(
              message: provider.errorMessage!,
              onRetry: () => context.read<ProductProvider>().fetchProducts(),
            );
          }

          // ── 3. Empty state ──
          if (provider.isEmpty) {
            return EmptyState(onAddProduct: _openAddForm);
          }

          // ── 4. Product list ──
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context.read<ProductProvider>().fetchProducts(),
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 100),
              itemCount: provider.products.length,
              itemBuilder: (context, index) {
                final product = provider.products[index];
                return ProductCard(
                  product: product,
                  onEdit: () => _openEditForm(product),
                  onDelete: () => _confirmDelete(context, product),
                );
              },
            ),
          );
        },
      ),

      // ── FAB: Add Product ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddForm,
        icon: const Icon(Icons.add),
        label: const Text(
          'ADD PRODUCT',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ── Error State Widget ─────────────────────────────────────────────────────

/// Shown when the provider reports an error (e.g. network failure).
class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 36,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 160,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(160, 46)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
