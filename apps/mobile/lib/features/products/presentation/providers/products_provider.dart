import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/products_repository.dart';
import '../../domain/product.dart';

part 'products_provider.g.dart';

@riverpod
Future<ProductsPage> products(
  Ref ref, {
  String? search,
  String? sortBy,
  String? sortOrder,
  int page = 1,
}) {
  final repo = ref.watch(productsRepositoryProvider);
  return repo.getProducts(
    search: search,
    sortBy: sortBy,
    sortOrder: sortOrder,
    page: page,
  );
}
