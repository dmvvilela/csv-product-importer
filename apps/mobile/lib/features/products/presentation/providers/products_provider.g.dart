// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'products_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(products)
final productsProvider = ProductsFamily._();

final class ProductsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProductsPage>,
          ProductsPage,
          FutureOr<ProductsPage>
        >
    with $FutureModifier<ProductsPage>, $FutureProvider<ProductsPage> {
  ProductsProvider._({
    required ProductsFamily super.from,
    required ({String? search, String? sortBy, String? sortOrder, int page})
    super.argument,
  }) : super(
         retry: null,
         name: r'productsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productsHash();

  @override
  String toString() {
    return r'productsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ProductsPage> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProductsPage> create(Ref ref) {
    final argument =
        this.argument
            as ({String? search, String? sortBy, String? sortOrder, int page});
    return products(
      ref,
      search: argument.search,
      sortBy: argument.sortBy,
      sortOrder: argument.sortOrder,
      page: argument.page,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProductsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productsHash() => r'a269e58c84ce1e6fc50d609aac48c3a1d53a375f';

final class ProductsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ProductsPage>,
          ({String? search, String? sortBy, String? sortOrder, int page})
        > {
  ProductsFamily._()
    : super(
        retry: null,
        name: r'productsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ProductsProvider call({
    String? search,
    String? sortBy,
    String? sortOrder,
    int page = 1,
  }) => ProductsProvider._(
    argument: (
      search: search,
      sortBy: sortBy,
      sortOrder: sortOrder,
      page: page,
    ),
    from: this,
  );

  @override
  String toString() => r'productsProvider';
}
