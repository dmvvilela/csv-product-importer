import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/gradient_scaffold.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/products_provider.dart';
import '../../domain/product.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  String? _sortBy;
  String _sortOrder = 'asc';
  int _page = 1;
  ProductsPage? _lastPage;
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _toggleSort(String column) {
    setState(() {
      if (_sortBy == column) {
        _sortOrder = _sortOrder == 'asc' ? 'desc' : 'asc';
      } else {
        _sortBy = column;
        _sortOrder = 'asc';
      }
      _page = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(
      productsProvider(
        search: _search.isNotEmpty ? _search : null,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        page: _page,
      ),
    );

    // Cache the last successful page so we can show it during transitions
    productsAsync.whenData((p) {
      if (_lastPage != p) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _lastPage = p);
        });
      }
    });

    final displayPage = productsAsync.value ?? _lastPage;
    final isLoading = productsAsync.isLoading && displayPage != null;

    return GradientScaffold(
      headerContent: _Header(
        searchController: _searchController,
        search: _search,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        onSearchChanged: (v) {
          _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 400), () {
            if (mounted) setState(() { _search = v; _page = 1; });
          });
        },
        onSearchCleared: () {
          _searchController.clear();
          setState(() {
            _search = '';
            _page = 1;
          });
        },
        onSort: _toggleSort,
      ),
      body: switch ((displayPage, productsAsync)) {
        (null, _) when productsAsync.isLoading =>
          const Center(child: CircularProgressIndicator()),
        (null, _) =>
          Center(child: Text('Error: ${productsAsync.error}')),
        (final page?, _) => AnimatedOpacity(
          opacity: isLoading ? 0.4 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: _ProductsListView(
            page: page,
            currentPage: _page,
            onPageChange: (p) => setState(() => _page = p),
          ),
        ),
      },
    );
  }
}

class _Header extends StatelessWidget {
  final TextEditingController searchController;
  final String search;
  final String? sortBy;
  final String sortOrder;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final void Function(String) onSort;

  const _Header({
    required this.searchController,
    required this.search,
    required this.sortBy,
    required this.sortOrder,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BackButton(color: Colors.white),
              const Text(
                'Products',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Search bar embedded in the gradient
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search products…',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Colors.white.withValues(alpha: 0.7), size: 20),
                suffixIcon: search.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close, color: Colors.white.withValues(alpha: 0.7), size: 18),
                        onPressed: onSearchCleared,
                      )
                    : null,
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                filled: false,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Sort chips on the gradient
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text(
                  'Sort:',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                ),
                const SizedBox(width: 8),
                for (final col in ['name', 'price', 'expiration'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _GradientChip(
                      label: col[0].toUpperCase() + col.substring(1),
                      selected: sortBy == col,
                      sortOrder: sortBy == col ? sortOrder : null,
                      onTap: () => onSort(col),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientChip extends StatelessWidget {
  final String label;
  final bool selected;
  final String? sortOrder;
  final VoidCallback onTap;

  const _GradientChip({
    required this.label,
    required this.selected,
    required this.sortOrder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: selected ? 1 : 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? const Color(0xFF6366F1) : Colors.white,
              ),
            ),
            if (sortOrder != null) ...[
              const SizedBox(width: 4),
              Icon(
                sortOrder == 'asc' ? Icons.arrow_upward : Icons.arrow_downward,
                size: 12,
                color: selected ? const Color(0xFF6366F1) : Colors.white,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProductsListView extends StatelessWidget {
  final ProductsPage page;
  final int currentPage;
  final void Function(int) onPageChange;

  const _ProductsListView({
    required this.page,
    required this.currentPage,
    required this.onPageChange,
  });

  @override
  Widget build(BuildContext context) {
    if (page.data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('No products found', style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Row(
            children: [
              Text(
                () {
                  final from = (page.pagination.page - 1) * page.pagination.limit + 1;
                  final to = (from + page.data.length - 1).clamp(1, page.pagination.total);
                  return 'Showing $from–$to of ${_fmtNum(page.pagination.total)}';
                }(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
            ],
          ),
        ),
        Expanded(
          child: Scrollbar(
            thumbVisibility: true,
            child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: page.data.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _ProductCard(product: page.data[i]),
          ),
          ),
        ),
        if (page.pagination.totalPages > 1)
          _Pagination(
            currentPage: currentPage,
            totalPages: page.pagination.totalPages,
            onPageChange: onPageChange,
          ),
      ],
    );
  }

  static String _fmtNum(int n) => n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const currencies = ['eur', 'gbp', 'jpy', 'cad', 'aud', 'chf', 'brl'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _InfoChip(
                  icon: Icons.attach_money,
                  label: '\$${product.price.toStringAsFixed(2)}',
                  color: colorScheme.primary,
                ),
                _InfoChip(
                  icon: Icons.calendar_today_outlined,
                  label: product.expiration,
                  color: colorScheme.secondary,
                ),
                _InfoChip(
                  icon: Icons.upload_outlined,
                  label: product.uploadedAt.substring(0, 10),
                  color: Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final c in currencies)
                  if (product.exchangeRates[c] != null)
                    _RateChip(
                      currency: c.toUpperCase(),
                      value: (product.price * product.exchangeRates[c]!).toStringAsFixed(2),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _RateChip extends StatelessWidget {
  final String currency;
  final String value;

  const _RateChip({required this.currency, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$currency $value',
        style: TextStyle(
          fontSize: 11,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}

class _Pagination extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final void Function(int) onPageChange;

  const _Pagination({required this.currentPage, required this.totalPages, required this.onPageChange});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.indigo.withValues(alpha: 0.35),
            AppColors.violet.withValues(alpha: 0.35),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 8, 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Page $currentPage of $totalPages',
                style: const TextStyle(color: AppColors.indigo, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: currentPage > 1 ? () => onPageChange(currentPage - 1) : null,
                    icon: const Icon(Icons.chevron_left, color: AppColors.indigo),
                    disabledColor: AppColors.indigo,
                  ),
                  IconButton(
                    onPressed: currentPage < totalPages ? () => onPageChange(currentPage + 1) : null,
                    icon: const Icon(Icons.chevron_right, color: AppColors.indigo),
                    disabledColor: AppColors.indigo,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
