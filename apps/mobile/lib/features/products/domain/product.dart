import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
abstract class Product with _$Product {
  const factory Product({
    required int id,
    required String name,
    required double price,
    required String expiration,
    required Map<String, double> exchangeRates,
    required String uploadedAt,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
}

@freezed
abstract class ProductsPage with _$ProductsPage {
  const factory ProductsPage({
    required List<Product> data,
    required PaginationMeta pagination,
  }) = _ProductsPage;

  factory ProductsPage.fromJson(Map<String, dynamic> json) => _$ProductsPageFromJson(json);
}

@freezed
abstract class PaginationMeta with _$PaginationMeta {
  const factory PaginationMeta({
    required int total,
    required int page,
    required int limit,
    required int totalPages,
  }) = _PaginationMeta;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) => _$PaginationMetaFromJson(json);
}
