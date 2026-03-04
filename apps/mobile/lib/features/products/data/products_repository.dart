import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../domain/product.dart';

part 'products_repository.g.dart';

@riverpod
ProductsRepository productsRepository(Ref ref) {
  return ProductsRepository(ref.watch(dioProvider));
}

class ProductsRepository {
  final Dio _dio;

  ProductsRepository(this._dio);

  Future<ProductsPage> getProducts({
    String? search,
    String? sortBy,
    String? sortOrder,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products',
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
        'page': page,
        'limit': limit,
      },
    );

    return ProductsPage.fromJson(response.data!);
  }
}
