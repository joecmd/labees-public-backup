import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/home/data/apis/home_api_service.dart';
import 'package:labees/features/home/data/models/all_categories_response_model.dart';
import 'package:labees/features/home/data/models/all_products_response_model.dart';
import 'package:labees/features/home/data/models/banners_response_model.dart';
import 'package:labees/features/home/data/models/home_sections_response_model.dart';
import 'package:labees/features/home/data/models/search_response_model.dart';
import 'package:labees/features/home/data/repos/home_repository.dart';
import 'package:labees/features/home/presentation/cubits/curated_home_cubit.dart';

void main() {
  final payload = <String, dynamic>{
    'success': true,
    'data': {
      'popularBrands': [
        {
          'id': 'entry-brand',
          'section': 'popularBrands',
          'entityId': 'brand-1',
          'imageUrl': '/uploads/brand-source.png',
          'isActive': true,
          'order': 0,
          'brand': {
            'id': 'brand-1',
            'name': 'Qatar Brand',
            'imageUrl': '/uploads/brand-image.png',
            'logoUrl': '/uploads/brand-logo.png',
          },
        },
      ],
      'hotPicks': [
        {
          'id': 'entry-hot',
          'section': 'hotPicks',
          'entityId': 'product-1',
          'isActive': true,
          'order': 0,
          'product': {
            'id': 'product-1',
            'name': 'Eye Cream',
            'originalPrice': 220,
            'price': 180,
            'discount': 40,
            'discountType': 'fixed',
            'imagePaths': ['/uploads/eye-cream.png'],
            'variants': <dynamic>[],
            'brand': {'id': 'brand-1', 'name': 'Qatar Brand'},
          },
        },
      ],
      'latestDrops': <dynamic>[],
    },
  };

  test('parses curated brands and products with source imagery', () {
    final response = HomeSectionsResponseModel.fromJson(payload);

    expect(response.success, isTrue);
    expect(
      response.data!.popularBrands.single.brand!.logoUrl,
      '/uploads/brand-logo.png',
    );
    expect(response.data!.hotPicks.single.product!.name, 'Eye Cream');
    expect(response.data!.hotPicks.single.product!.price, 180);
    expect(response.data!.latestDrops, isEmpty);
  });

  test('CuratedHomeCubit exposes the three section lists', () async {
    final cubit = CuratedHomeCubit(
      _FakeHomeRepo(HomeSectionsResponseModel.fromJson(payload)),
    );
    addTearDown(cubit.close);

    await cubit.loadSections();

    expect(cubit.state, isA<CuratedHomeLoaded>());
    final data = (cubit.state as CuratedHomeLoaded).data;
    expect(data.popularBrands.single.entityId, 'brand-1');
    expect(data.hotPicks.single.entityId, 'product-1');
    expect(data.latestDrops, isEmpty);
  });
}

class _FakeHomeRepo extends HomeRepo {
  _FakeHomeRepo(this.response) : super(_UnusedHomeApiService());

  final HomeSectionsResponseModel response;

  @override
  Future<Either<ApiErrorHandler, HomeSectionsResponseModel>>
  getHomeSections() async => Right(response);
}

class _UnusedHomeApiService implements HomeApiService {
  @override
  Future<HomeSectionsResponseModel> getHomeSections() =>
      throw UnimplementedError();

  @override
  Future<BannersResponseModel> getBanners() => throw UnimplementedError();

  @override
  Future<AllCategoriesResponseModel> getCategories(bool? separated) =>
      throw UnimplementedError();

  @override
  Future<AllProductsResponseModel> getProducts(
    int page,
    int limit,
    String? categoryIds,
  ) => throw UnimplementedError();

  @override
  Future<SearchResponseModel> search(String query) =>
      throw UnimplementedError();
}
