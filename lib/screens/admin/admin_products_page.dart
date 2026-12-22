import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/models.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import '../../widgets/product_widgets.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final _searchCtrl = TextEditingController();
  String query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final myProducts = store.managedProducts;
    final items = myProducts.where((p) {
      final q = query.trim().toLowerCase();
      return q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 78),
        child: FloatingActionButton.extended(
          backgroundColor: BrandColors.blue,
          foregroundColor: Colors.white,
          onPressed: () => showProductEditorSheet(context),
          icon: const Icon(Icons.add),
          label: const Text('Add Product'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Product Showcase',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${myProducts.length} items',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => query = v),
                  decoration: InputDecoration(
                    hintText: 'Search inventory by name, brand or category…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => query = '');
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 168),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = items[i];
                final stockColor = p.stock == 0
                    ? BrandColors.danger
                    : (p.stock <= 2 ? BrandColors.warning : BrandColors.mint);

                return BrandCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: ProductImage(product: p, iconSize: 30),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                ConditionBadge(
                                  condition: p.condition,
                                  grade: p.grade,
                                  compact: true,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: stockColor.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    p.stock == 0 ? 'Out of stock' : 'Qty: ${p.stock}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: stockColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${money(p.price)} · ${p.brand} · ${p.category}'
                              '${p.batteryHealth != null ? ' · Bat ${p.batteryHealth}%' : ''}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: () =>
                                showProductEditorSheet(context, existing: p),
                            icon: const Icon(Icons.edit_outlined, size: 20),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            onPressed: () => _confirmDelete(context, store, p),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: BrandColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppStore store,
    Product p,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Product?'),
        content: Text('Delete "${p.name}" from the storefront showcase?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BrandColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await store.deleteProduct(p.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${p.name} removed from storefront.')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Delete failed: $e')),
          );
        }
      }
    }
  }
}

Future<void> showProductEditorSheet(
  BuildContext context, {
  Product? existing,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ProductEditorSheet(existing: existing),
  );
}

class _ProductEditorSheet extends StatefulWidget {
  final Product? existing;
  const _ProductEditorSheet({this.existing});

  @override
  State<_ProductEditorSheet> createState() => _ProductEditorSheetState();
}

class _ProductEditorSheetState extends State<_ProductEditorSheet> {
  late final _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
  late final _brandCtrl = TextEditingController(text: widget.existing?.brand ?? '');
  late final _priceCtrl = TextEditingController(
    text: widget.existing?.price.round().toString() ?? '',
  );
  late final _oldPriceCtrl = TextEditingController(
    text: widget.existing?.oldPrice.round().toString() ?? '',
  );
  late final _stockCtrl = TextEditingController(
    text: (widget.existing?.stock ?? 3).toString(),
  );
  late final _batteryCtrl = TextEditingController(
    text: widget.existing?.batteryHealth?.toString() ?? '',
  );
  late final _warrantyCtrl = TextEditingController(
    text: (widget.existing?.warrantyMonths ?? 6).toString(),
  );
  late final _gradeCtrl = TextEditingController(
    text: widget.existing?.grade ?? 'A+',
  );
  late final _descCtrl = TextEditingController(
    text: widget.existing?.description ?? '',
  );

  late String category = widget.existing?.category ?? 'Mobiles';
  late ProductCondition condition =
      widget.existing?.condition ?? ProductCondition.preOwned;
  late List<String> checks =
      List.of(widget.existing?.checksPassed ?? kInspectionChecks);
  late List<String> imageUrls = List.of(widget.existing?.imageUrls ?? const []);
  final _imageUrlCtrl = TextEditingController();
  final _picker = ImagePicker();
  bool pickingMedia = false;

  static const int _maxImages = 5;
  static const int _maxEncodedLength = 340000;

  static const _editableCategories = [
    'Mobiles',
    'Laptops',
    'Audio',
    'Wearables',
    'Accessories',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _priceCtrl.dispose();
    _oldPriceCtrl.dispose();
    _stockCtrl.dispose();
    _batteryCtrl.dispose();
    _warrantyCtrl.dispose();
    _gradeCtrl.dispose();
    _descCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeviceImages() async {
    if (pickingMedia) return;
    if (imageUrls.length >= _maxImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 5 photos per product.')),
      );
      return;
    }

    setState(() => pickingMedia = true);
    try {
      final picked = await _picker.pickMultiImage(
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 65,
      );
      if (picked.isEmpty) return;

      final remaining = _maxImages - imageUrls.length;
      var added = 0;
      var skippedTooLarge = 0;

      for (final file in picked.take(remaining)) {
        final bytes = await file.readAsBytes();
        final lowerName = file.name.toLowerCase();
        final mime = lowerName.endsWith('.png')
            ? 'image/png'
            : (lowerName.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
        final dataUrl = 'data:$mime;base64,${base64Encode(bytes)}';
        if (dataUrl.length > _maxEncodedLength) {
          skippedTooLarge++;
          continue;
        }
        imageUrls.add(dataUrl);
        added++;
      }

      if (!mounted) return;
      setState(() {});
      if (skippedTooLarge > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added $added photo(s). $skippedTooLarge skipped (too large — try smaller photo or URL).',
            ),
          ),
        );
      } else if (added > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$added photo(s) attached!')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick image: $e')),
      );
    } finally {
      if (mounted) setState(() => pickingMedia = false);
    }
  }

  void _addImageUrl() {
    final raw = _imageUrlCtrl.text.trim();
    if (raw.isEmpty) return;
    if (imageUrls.length >= _maxImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 5 photos per product.')),
      );
      return;
    }
    if (!raw.startsWith('https://') && !raw.startsWith('http://')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid https:// image URL.')),
      );
      return;
    }
    setState(() {
      imageUrls.add(raw);
      _imageUrlCtrl.clear();
    });
  }

  void _setAsCover(int index) {
    if (index <= 0 || index >= imageUrls.length) return;
    setState(() {
      final item = imageUrls.removeAt(index);
      imageUrls.insert(0, item);
    });
  }

  IconData _iconForCategory(String cat) {
    switch (cat) {
      case 'Laptops':
        return Icons.laptop_mac;
      case 'Audio':
        return Icons.earbuds;
      case 'Wearables':
        return Icons.watch;
      case 'Accessories':
        return Icons.electrical_services;
      default:
        return Icons.phone_iphone;
    }
  }

  Color _colorForCategory(String cat) {
    switch (cat) {
      case 'Laptops':
        return const Color(0xFF0EA5E9);
      case 'Audio':
        return BrandColors.mint;
      case 'Wearables':
        return const Color(0xFFF97316);
      case 'Accessories':
        return const Color(0xFF22C55E);
      default:
        return BrandColors.sky;
    }
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final brand = _brandCtrl.text.trim();
    final price = double.tryParse(_priceCtrl.text.trim());
    final oldPrice = double.tryParse(_oldPriceCtrl.text.trim()) ?? (price ?? 0);
    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 1;
    final warranty = int.tryParse(_warrantyCtrl.text.trim()) ?? 6;
    final battery = int.tryParse(_batteryCtrl.text.trim());

    if (name.isEmpty || brand.isEmpty || price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter name, brand, and a valid price.')),
      );
      return;
    }

    final store = StoreScope.of(context);
    final seller = store.currentSellerProfile;
    final existing = widget.existing;
    final product = Product(
      id: existing?.id ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
      sellerId: existing?.sellerId ?? seller?.id ?? 'seller_tmc',
      sellerName: existing?.sellerName ??
          seller?.storeName ??
          'The Mobile Chapter Official',
      sellerCity: existing?.sellerCity ?? seller?.city ?? 'Pune',
      name: name,
      brand: brand,
      category: category,
      description: _descCtrl.text.trim().isEmpty
          ? 'Quality-checked $brand product listed by The Mobile Chapter.'
          : _descCtrl.text.trim(),
      price: price,
      oldPrice: oldPrice < price ? price : oldPrice,
      rating: existing?.rating ?? 4.8,
      reviews: existing?.reviews ?? 1,
      icon: existing?.icon ?? _iconForCategory(category),
      color: existing?.color ?? _colorForCategory(category),
      specs: {
        'Condition': '${condition.label} · ${_gradeCtrl.text.trim()}',
        if (battery != null) 'Battery Health': '$battery%',
        'Warranty': '$warranty months',
        'Category': category,
      },
      options: existing?.options ??
          const [Color(0xFF1F2937), Color(0xFF2F7BFF), Color(0xFFE5E7EB)],
      condition: condition,
      grade: _gradeCtrl.text.trim().isEmpty ? 'A' : _gradeCtrl.text.trim(),
      batteryHealth: battery,
      warrantyMonths: warranty,
      stock: stock < 0 ? 0 : stock,
      checksPassed: checks,
      isFeatured: existing?.isFeatured ?? false,
      imageUrls: List.of(imageUrls),
    );

    try {
      if (existing == null) {
        await store.addProduct(product);
      } else {
        await store.updateProduct(product);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? '${product.name} published to Customer storefront!'
                : '${product.name} updated live!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save product: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        16,
        18,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEdit ? 'Edit Product' : 'Showcase New Product',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            // Media Uploader (Gallery/Device + Image URL)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.perm_media_outlined,
                        size: 18,
                        color: BrandColors.sky,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Product Photos (${imageUrls.length}/$_maxImages)',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: pickingMedia ? null : _pickDeviceImages,
                        icon: pickingMedia
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.upload_file, size: 17),
                        label: const Text('Upload Photo'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (imageUrls.isEmpty)
                    Container(
                      height: 76,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: BrandColors.sky.withValues(alpha: 0.35),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: pickingMedia ? null : _pickDeviceImages,
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: BrandColors.sky,
                              size: 26,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tap to upload product photos (JPG, PNG, WebP)',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: BrandColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: imageUrls.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final url = imageUrls[i];
                          return Stack(
                            children: [
                              GestureDetector(
                                onTap: () => _setAsCover(i),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 88,
                                    height: 88,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: i == 0
                                            ? BrandColors.mint
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: ProductMediaView(
                                      source: url,
                                      fallback: const Icon(Icons.broken_image),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 3,
                                right: 3,
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => imageUrls.removeAt(i)),
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Colors.black87,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 3,
                                left: 3,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: i == 0
                                        ? BrandColors.mint
                                        : Colors.black54,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    i == 0 ? 'COVER' : 'Tap=Cover',
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _imageUrlCtrl,
                          decoration: const InputDecoration(
                            isDense: true,
                            hintText: 'Or paste image URL (https://…)',
                            prefixIcon: Icon(Icons.link, size: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _addImageUrl,
                        child: const Text('Add URL'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Product name *'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _brandCtrl,
                    decoration: const InputDecoration(labelText: 'Brand *'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _editableCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => category = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<ProductCondition>(
                    initialValue: condition,
                    decoration: const InputDecoration(labelText: 'Condition'),
                    items: ProductCondition.values
                        .map(
                          (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => condition = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _gradeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Grade',
                      hintText: 'A+, A, Sealed',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Sale Price (₹) *'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _oldPriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'MRP / Old Price'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stock Qty'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _batteryCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Battery %',
                      hintText: 'Optional',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _warrantyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Warranty (mo)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Condition notes / Description'),
            ),
            const SizedBox(height: 12),
            const Text(
              '4-Point Inspection Passed',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: kInspectionChecks.map((check) {
                final sel = checks.contains(check);
                return FilterChip(
                  label: Text(check),
                  selected: sel,
                  onSelected: (on) => setState(() {
                    if (on) {
                      checks.add(check);
                    } else {
                      checks.remove(check);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.publish),
                label: Text(isEdit ? 'Save Changes' : 'Publish to Storefront'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
