import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/seed_data.dart';
import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'product_sheet.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.state});

  final StoreState state;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final TextEditingController _searchController = TextEditingController();
  ProductCategory? _selectedCategory;
  String _query = '';

  bool get _hasFilters =>
      _query.trim().isNotEmpty || _selectedCategory != null;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = null;
    });
  }

  List<Product> _filteredProducts(StoreState state) {
    final query = _query.trim().toLowerCase();
    final result = state.activeProducts.where((product) {
      if (_selectedCategory != null &&
          product.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return product.name.toLowerCase().contains(query) ||
          product.tagline.toLowerCase().contains(query) ||
          product.category.label.toLowerCase().contains(query);
    }).toList();
    result.sort((a, b) {
      if (a.isFeatured != b.isFeatured) {
        return a.isFeatured ? -1 : 1;
      }
      return b.sold.compareTo(a.sold);
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    if (state.isLoading) {
      return const _StoreSkeleton();
    }
    final filtered = _filteredProducts(state);
    final activeCatalog = state.activeProducts;

    return CustomScrollView(
      primary: false,
      slivers: [
        SliverAppBar.large(
          title: const Text('المتجر'),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: IconButton(
                tooltip: 'عرض السلة',
                onPressed: () => state.selectTab(1),
                icon: Badge(
                  isLabelVisible: state.cartCount > 0,
                  label: Text('${state.cartCount}'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _HeroBanner(),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن لعبة أو بطاقة أو اشتراك',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'مسح البحث',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('الكل'),
                      selected: _selectedCategory == null,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedCategory = null);
                      },
                    ),
                    for (final category in productCategoryOrder)
                      ChoiceChip(
                        label: Text(category.label),
                        selected: _selectedCategory == category,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedCategory = category);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
        if (activeCatalog.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.store_mall_directory_outlined,
              title: 'المتجر قيد التحديث',
              message:
                  'لا توجد منتجات متاحة للعرض حالياً. أعد المحاولة بعد قليل أو تواصل مع الدعم.',
              actionLabel: 'إعادة المحاولة',
              onAction: state.reloadStore,
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _hasFilters ? 'نتائج البحث' : 'المنتجات المقترحة',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${filtered.length} منتج',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          if (filtered.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'لا توجد نتائج مطابقة',
                message:
                    'جرّب كلمة بحث أخرى أو اختر تصنيفاً مختلفاً لعرض المنتجات المتاحة.',
                actionLabel: 'مسح البحث والمرشحات',
                onAction: _clearFilters,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverToBoxAdapter(
                child: _ProductGrid(products: filtered, state: state),
              ),
            ),
        ],
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final secondary = Color.lerp(scheme.primary, scheme.tertiary, 0.55)!;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [scheme.primary, secondary],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -42,
              end: -34,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            PositionedDirectional(
              bottom: -70,
              start: 40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withValues(alpha: 0.07),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.onPrimary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'متجرك الرقمي الموثوق',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'متجر الخدمات الرقمية',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w900,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'شحن الألعاب والبطاقات الافتراضية والاشتراكات في دقائق، مع متابعة طلبك أولاً بأول عبر بوت الطلبات.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimary.withValues(alpha: 0.92),
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      _HeroFeature(
                        icon: Icons.bolt_rounded,
                        label: 'تسليم سريع',
                      ),
                      _HeroFeature(
                        icon: Icons.verified_user_outlined,
                        label: 'دفع آمن',
                      ),
                      _HeroFeature(
                        icon: Icons.support_agent_rounded,
                        label: 'متابعة عبر تيليجرام',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroFeature extends StatelessWidget {
  const _HeroFeature({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.onPrimary.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: scheme.onPrimary.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: scheme.onPrimary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.products, required this.state});

  final List<Product> products;
  final StoreState state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 840
            ? 4
            : width >= 600
                ? 3
                : width >= 320
                    ? 2
                    : 1;
        final rows = <Widget>[];
        for (var start = 0; start < products.length; start += columns) {
          final end = math.min(start + columns, products.length);
          final rowProducts = products.sublist(start, end);
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var column = 0; column < columns; column++) ...[
                    if (column > 0) const SizedBox(width: 12),
                    Expanded(
                      child: column < rowProducts.length
                          ? _ProductCard(
                              product: rowProducts[column],
                              state: state,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
          if (end < products.length) {
            rows.add(const SizedBox(height: 12));
          }
        }
        return Column(children: rows);
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.state});

  final Product product;
  final StoreState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    void open() => showProductSheet(context, state, product);

    return Card(
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: product.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      product.emoji,
                      style: const TextStyle(fontSize: 25),
                    ),
                  ),
                  if (product.isFeatured)
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                product.category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'يبدأ من ${formatPrice(product.minPrice)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                onPressed: open,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 46),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                label: const Text('أضف', maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreSkeleton extends StatelessWidget {
  const _StoreSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    return CustomScrollView(
      primary: false,
      slivers: [
        SliverAppBar.large(
          title: const Text('المتجر'),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: IconButton(
                tooltip: 'عرض السلة',
                onPressed: null,
                icon: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SkeletonBox(height: 214, radius: 24, color: base),
                const SizedBox(height: 16),
                _SkeletonBox(height: 56, radius: 16, color: base),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SkeletonBox(width: 78, height: 42, radius: 12, color: base),
                    _SkeletonBox(width: 110, height: 42, radius: 12, color: base),
                    _SkeletonBox(width: 120, height: 42, radius: 12, color: base),
                  ],
                ),
                const SizedBox(height: 20),
                _SkeletonBox(width: 170, height: 24, radius: 8, color: base),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SkeletonBox(height: 226, radius: 20, color: base),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SkeletonBox(height: 226, radius: 20, color: base),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SkeletonBox(height: 226, radius: 20, color: base),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SkeletonBox(height: 226, radius: 20, color: base),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    this.width,
    required this.height,
    required this.radius,
    required this.color,
  });

  final double? width;
  final double height;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
