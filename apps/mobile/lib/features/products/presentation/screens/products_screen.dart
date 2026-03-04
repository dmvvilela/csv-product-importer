import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  @override
  void dispose() {
    _searchController.dispose();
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search products…',
              leading: const Icon(Icons.search),
              trailing: _search.isNotEmpty
                  ? [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _search = '';
                            _page = 1;
                          });
                        },
                      )
                    ]
                  : null,
              onChanged: (value) => setState(() {
                _search = value;
                _page = 1;
              }),
            ),
          ),
          const SizedBox(height: 8),
          _SortBar(sortBy: _sortBy, sortOrder: _sortOrder, onSort: _toggleSort),
          const Divider(height: 1),
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (page) => _ProductsListView(
                page: page,
                currentPage: _page,
                onPageChange: (p) => setState(() => _page = p),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SortBar extends StatelessWidget {
  final String? sortBy;
  final String sortOrder;
  final void Function(String) onSort;

  const _SortBar({required this.sortBy, required this.sortOrder, required this.onSort});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text('Sort by:', style: TextStyle(fontSize: 12)),
          const SizedBox(width: 8),
          for (final col in ['name', 'price', 'expiration'])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(col[0].toUpperCase() + col.substring(1)),
                    if (sortBy == col) ...[
                      const SizedBox(width: 4),
                      Icon(
                        sortOrder == 'asc' ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 14,
                      ),
                    ],
                  ],
                ),
                selected: sortBy == col,
                onSelected: (_) => onSort(col),
              ),
            ),
        ],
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
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text('No products found', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text(
                '${page.pagination.total} products',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: page.data.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _ProductCard(product: page.data[i]),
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
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currencies = ['eur', 'gbp', 'jpy', 'cad', 'aud'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(
              children: [
                _InfoChip(icon: Icons.attach_money, label: '\$${product.price.toStringAsFixed(2)}', color: colorScheme.primary),
                const SizedBox(width: 8),
                _InfoChip(icon: Icons.calendar_today_outlined, label: product.expiration, color: colorScheme.secondary),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
        style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontFamily: 'monospace'),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Page $currentPage of $totalPages', style: Theme.of(context).textTheme.bodySmall),
          Row(
            children: [
              IconButton.outlined(
                onPressed: currentPage > 1 ? () => onPageChange(currentPage - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                onPressed: currentPage < totalPages ? () => onPageChange(currentPage + 1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
