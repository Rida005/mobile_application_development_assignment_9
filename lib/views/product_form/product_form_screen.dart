import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';

/// ProductFormScreen — shared screen for both Add and Edit workflows.
///
/// Mode detection:
/// - If [product] is null → Add mode (POST a new product).
/// - If [product] is non-null → Edit mode (PUT the existing product).
///
/// Key behaviours:
/// - Validates both fields before saving.
/// - Shows a loading indicator on the save button while the request is in flight.
/// - Checks [mounted] before calling [Navigator.pop] after any async operation.
/// - In edit mode, the form is pre-filled with [product]'s current values.
class ProductFormScreen extends StatefulWidget {
  /// The product to edit. Null when adding a new product.
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;

  bool _isSaving = false;

  /// True when we received a non-null [widget.product] (Edit mode).
  bool get _isEditing => widget.product != null;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    // Pre-fill controllers in edit mode; leave empty in add mode.
    _nameCtrl = TextEditingController(text: widget.product?.name ?? '');
    _priceCtrl = TextEditingController(
      text: widget.product != null
          ? widget.product!.price.toStringAsFixed(2)
          : '',
    );
  }

  @override
  void dispose() {
    // Always dispose controllers to free resources and avoid memory leaks.
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  // ── Save logic ─────────────────────────────────────────────────────────────

  Future<void> _save() async {
    // 1. Validate all fields — returns false if any validator returns non-null.
    if (!_formKey.currentState!.validate()) return;

    // 2. Disable the button to prevent double-submission.
    setState(() => _isSaving = true);

    // 3. Build the Product object from the form values.
    //    In edit mode, carry over the existing id so the provider can match
    //    the correct item in its list and the service can build the right URL.
    final product = Product(
      id: widget.product?.id,                       // null for add, set for edit
      name: _nameCtrl.text.trim(),
      price: double.parse(_priceCtrl.text.trim()),  // safe: validated above
    );

    try {
      final provider = context.read<ProductProvider>();

      if (_isEditing) {
        // 4a. Edit mode — PUT the updated product.
        await provider.updateProduct(product);
      } else {
        // 4b. Add mode — POST the new product.
        await provider.addProduct(product);
      }

      // 5. Only navigate back if the widget is still in the tree.
      //    The user might have tapped Back while the request was in flight.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? '"${product.name}" updated successfully.'
                  : '"${product.name}" added to catalog.',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      // Error is already stored in the provider's errorMessage.
      // Re-enable the button so the user can try again.
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save. Please try again.'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEditing ? 'Edit Product' : 'Add Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header card ──
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CATALOG MANAGEMENT',
                      style: AppTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isEditing ? 'Modify Product' : 'Define New Product',
                      style: AppTheme.headingMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Form fields card ──
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Product Name ──
                    _FieldLabel(label: 'PRODUCT NAME'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Enterprise Cloud Module',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Product name is required.';
                        }
                        if (value.trim().length < 2) {
                          return 'Name must be at least 2 characters.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // ── Price ──
                    _FieldLabel(label: 'PRICE'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _save(),
                      decoration: const InputDecoration(
                        prefixText: '\$ ',
                        prefixStyle: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        hintText: '0.00',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Price is required.';
                        }
                        // double.tryParse returns null instead of throwing —
                        // safer than double.parse for user input.
                        final parsed = double.tryParse(value.trim());
                        if (parsed == null) {
                          return 'Enter a valid number (e.g. 29.99).';
                        }
                        if (parsed < 0) {
                          return 'Price cannot be negative.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // ── Info hint ──
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accentLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _isEditing
                                  ? 'Updating product details will synchronize changes across all active inventory dashboards and analytics reports instantly.'
                                  : 'Ensure product pricing aligns with current regional tax regulations and platform fees.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.accent,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Save button ──
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEditing ? 'Save Changes' : 'Save Product',
                        style: const TextStyle(fontSize: 15),
                      ),
              ),

              const SizedBox(height: 12),

              // ── Cancel button ──
              OutlinedButton(
                onPressed: _isSaving ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable label for form fields (all-caps, letter-spaced style).
class _FieldLabel extends StatelessWidget {
  final String label;

  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label, style: AppTheme.labelSmall);
  }
}
