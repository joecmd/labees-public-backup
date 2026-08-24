import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/core/network/dio_client.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/routing/app_router.dart';
import 'package:labees_dashboard/features/admin/data/apis/admin_api_service.dart';
import 'package:labees_dashboard/features/banners/data/apis/banners_api_service.dart';
import 'package:labees_dashboard/features/coupons/data/apis/coupons_api_service.dart';
import 'package:labees_dashboard/features/coupons/data/repos/coupons_repo_impl.dart';
import 'package:labees_dashboard/features/coupons/presentation/cubits/coupons_cubit.dart';
import 'package:labees_dashboard/features/labels/data/apis/labels_api_service.dart';
import 'package:labees_dashboard/features/labels/data/repos/labels_repo_impl.dart';
import 'package:labees_dashboard/features/labels/presentation/cubits/labels_cubit.dart';
import 'package:labees_dashboard/features/banners/data/repos/banners_repo_impl.dart';
import 'package:labees_dashboard/features/banners/presentation/cubits/banners_cubit.dart';
import 'package:labees_dashboard/features/home_sections/data/apis/home_sections_api_service.dart';
import 'package:labees_dashboard/features/home_sections/data/repos/home_sections_repo.dart';
import 'package:labees_dashboard/features/home_sections/presentation/cubits/home_sections_cubit.dart';
import 'package:labees_dashboard/features/notifications/data/apis/push_api_service.dart';
import 'package:labees_dashboard/features/notifications/data/repos/push_repo_impl.dart';
import 'package:labees_dashboard/features/notifications/presentation/cubits/push_cubit.dart';
import 'package:labees_dashboard/features/admin/data/repos/admin_dashboard_repo_impl.dart';
import 'package:labees_dashboard/features/admin/presentation/cubits/admin_dashboard_cubit.dart';
import 'package:labees_dashboard/features/auth/data/apis/auth_api_service.dart';
import 'package:labees_dashboard/features/auth/data/repos/auth_repo_impl.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:labees_dashboard/features/users/data/apis/users_api_service.dart';
import 'package:labees_dashboard/features/users/data/apis/vendor_detail_api_service.dart';
import 'package:labees_dashboard/features/users/data/apis/customer_detail_api_service.dart';
import 'package:labees_dashboard/features/users/data/repos/customer_detail_repo_impl.dart';
import 'package:labees_dashboard/features/users/data/apis/admin_detail_api_service.dart';
import 'package:labees_dashboard/features/users/data/repos/admin_detail_repo_impl.dart';
import 'package:labees_dashboard/features/users/data/repos/users_repo_impl.dart';
import 'package:labees_dashboard/features/users/data/repos/vendor_detail_repo_impl.dart';
import 'package:labees_dashboard/features/orders/data/apis/orders_api_service.dart';
import 'package:labees_dashboard/features/orders/data/apis/vendor_orders_api_service.dart';
import 'package:labees_dashboard/features/orders/data/repos/orders_repo_impl.dart';
import 'package:labees_dashboard/features/orders/data/repos/vendor_orders_repo_impl.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees_dashboard/features/returns/data/apis/returns_api_service.dart';
import 'package:labees_dashboard/features/returns/data/repos/returns_repo_impl.dart';
import 'package:labees_dashboard/features/returns/presentation/cubits/returns_cubit.dart';
import 'package:labees_dashboard/features/profile/data/apis/profile_api_service.dart';
import 'package:labees_dashboard/features/profile/data/repos/profile_repo_impl.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/settings/data/apis/settings_api_service.dart';
import 'package:labees_dashboard/features/settings/data/repos/settings_repo_impl.dart';
import 'package:labees_dashboard/features/settings/presentation/cubits/settings_cubit.dart';
import 'package:labees_dashboard/features/vendor/data/apis/vendor_dashboard_api_service.dart';
import 'package:labees_dashboard/features/vendor/data/repos/vendor_dashboard_repo_impl.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';
import 'package:labees_dashboard/features/vendor/presentation/cubits/vendor_dashboard_cubit.dart';
import 'package:labees_dashboard/features/products/data/apis/products_api_service.dart';
import 'package:labees_dashboard/features/products/data/repos/products_repo_impl.dart';
import 'package:labees_dashboard/features/products/presentation/cubits/products_cubit.dart';
import 'package:labees_dashboard/features/geocoding/data/apis/geocoding_api_service.dart';
import 'package:labees_dashboard/features/geocoding/data/repos/geocoding_repo_impl.dart';
import 'package:labees_dashboard/features/store/data/apis/store_api_service.dart';
import 'package:labees_dashboard/features/store/data/repos/store_repo_impl.dart';
import 'package:labees_dashboard/features/store/presentation/cubits/store_cubit.dart';
import 'package:labees_dashboard/features/reviews/data/apis/reviews_api_service.dart';
import 'package:labees_dashboard/features/reviews/data/repos/reviews_repo_impl.dart';
import 'package:labees_dashboard/features/reviews/presentation/cubits/reviews_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/categories/data/apis/categories_api_service.dart';
import 'package:labees_dashboard/features/categories/data/repos/categories_repo_impl.dart';
import 'package:labees_dashboard/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:labees_dashboard/features/support/data/apis/support_api_service.dart';
import 'package:labees_dashboard/features/support/data/repos/support_repo_impl.dart';
import 'package:labees_dashboard/features/support/presentation/cubits/support_cubit.dart';
import 'package:labees_dashboard/features/settlements/data/apis/settlements_api_service.dart';
import 'package:labees_dashboard/features/settlements/data/repos/settlements_repo_impl.dart';
import 'package:labees_dashboard/features/settlements/presentation/cubits/settlements_cubit.dart';
import 'package:labees_dashboard/features/vendor_invitations/data/vendor_invitations_repo.dart';
import 'package:labees_dashboard/features/vendor_invitations/presentation/vendor_invitations_cubit.dart';

final getIt = GetIt.instance;

void setupGetIt() {
  // Dio — will be referenced by future API service registrations
  Dio dio = DioClient.getDio();

  // Router — singleton; referenced by DioClient's 401 interceptor via GetIt.instance
  getIt.registerLazySingleton<GoRouter>(() => appRouter);

  // Shared upload service — used by products, store, and profile features
  getIt.registerLazySingleton<UploadApiService>(
    () => UploadApiService(dio, baseUrl: ApiConstants.baseUrl),
  );

  // Vendor Dashboard feature
  // Domain layer omitted: pure pass-through — no business logic required.
  getIt.registerLazySingleton<VendorDashboardApiService>(
    () => VendorDashboardApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<BrandService>(
    () => BrandService(getIt<VendorDashboardApiService>()),
  );
  getIt.registerLazySingleton<VendorDashboardRepoImpl>(
    () => VendorDashboardRepoImpl(getIt<VendorDashboardApiService>()),
  );
  getIt.registerFactory<VendorDashboardCubit>(
    () => VendorDashboardCubit(
      getIt<VendorDashboardRepoImpl>(),
      getIt<BrandService>(),
    ),
  );

  // Auth feature
  // Domain layer omitted: pure pass-through — no business logic required.
  getIt.registerLazySingleton<AuthApiService>(
    () => AuthApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<AuthRepoImpl>(
    () => AuthRepoImpl(getIt<AuthApiService>()),
  );
  getIt.registerFactory<AuthCubit>(
    () => AuthCubit(getIt<AuthRepoImpl>(), getIt<BrandService>()),
  );

  // Banners feature (admin banner manager)
  getIt.registerLazySingleton<BannersApiService>(
    () => BannersApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<BannersRepoImpl>(
    () =>
        BannersRepoImpl(getIt<BannersApiService>(), getIt<UploadApiService>()),
  );
  getIt.registerFactory<BannersCubit>(
    () => BannersCubit(getIt<BannersRepoImpl>()),
  );

  // Curated mobile-home sections (popular brands, hot picks, latest drops)
  getIt.registerLazySingleton<HomeSectionsApiService>(
    () => HomeSectionsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<HomeSectionsRepo>(
    () => HomeSectionsRepo(
      getIt<HomeSectionsApiService>(),
      getIt<UploadApiService>(),
    ),
  );
  getIt.registerFactory<HomeSectionsCubit>(
    () => HomeSectionsCubit(getIt<HomeSectionsRepo>()),
  );

  // Coupons feature (vendor)
  getIt.registerLazySingleton<CouponsApiService>(
    () => CouponsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<CouponsRepoImpl>(
    () => CouponsRepoImpl(getIt<CouponsApiService>()),
  );
  getIt.registerFactory<CouponsCubit>(
    () => CouponsCubit(getIt<CouponsRepoImpl>()),
  );

  // Product labels feature (vendor)
  getIt.registerLazySingleton<LabelsApiService>(
    () => LabelsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<LabelsRepoImpl>(
    () => LabelsRepoImpl(getIt<LabelsApiService>()),
  );
  getIt.registerFactory<LabelsCubit>(
    () => LabelsCubit(getIt<LabelsRepoImpl>()),
  );

  // Push composer feature (admin broadcast)
  getIt.registerLazySingleton<PushApiService>(
    () => PushApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<PushRepoImpl>(
    () => PushRepoImpl(getIt<PushApiService>()),
  );
  getIt.registerFactory<PushCubit>(() => PushCubit(getIt<PushRepoImpl>()));

  getIt.registerLazySingleton<SupportApiService>(
    () => SupportApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<SupportRepoImpl>(
    () => SupportRepoImpl(getIt<SupportApiService>()),
  );
  getIt.registerFactory<SupportCubit>(
    () => SupportCubit(getIt<SupportRepoImpl>(), getIt<UsersRepoImpl>()),
  );

  getIt.registerLazySingleton<SettlementsApiService>(
    () => SettlementsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<SettlementsRepoImpl>(
    () => SettlementsRepoImpl(getIt<SettlementsApiService>()),
  );
  getIt.registerFactory<SettlementsCubit>(
    () => SettlementsCubit(getIt<SettlementsRepoImpl>()),
  );

  getIt.registerLazySingleton<VendorInvitationsRepo>(
    () => VendorInvitationsRepo(dio),
  );
  getIt.registerFactory<VendorInvitationsCubit>(
    () => VendorInvitationsCubit(getIt<VendorInvitationsRepo>()),
  );

  // Admin Dashboard feature
  // Domain layer omitted: pure pass-through — no business logic required.
  getIt.registerLazySingleton<AdminApiService>(
    () => AdminApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<AdminDashboardRepoImpl>(
    () => AdminDashboardRepoImpl(getIt<AdminApiService>()),
  );
  getIt.registerFactory<AdminDashboardCubit>(
    () => AdminDashboardCubit(getIt<AdminDashboardRepoImpl>()),
  );

  // Users feature
  // Domain layer omitted: pure pass-through — no business logic required.
  // lazySingleton so the PagingController survives route pop/push cycles.
  getIt.registerLazySingleton<UsersApiService>(
    () => UsersApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<UsersRepoImpl>(
    () => UsersRepoImpl(
      getIt<UsersApiService>(),
      getIt<AdminApiService>(),
      getIt<UploadApiService>(),
    ),
  );
  getIt.registerLazySingleton<VendorDetailApiService>(
    () => VendorDetailApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<VendorDetailRepoImpl>(
    () => VendorDetailRepoImpl(getIt<VendorDetailApiService>()),
  );
  getIt.registerLazySingleton<CustomerDetailApiService>(
    () => CustomerDetailApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<CustomerDetailRepoImpl>(
    () => CustomerDetailRepoImpl(getIt<CustomerDetailApiService>()),
  );
  getIt.registerLazySingleton<AdminDetailApiService>(
    () => AdminDetailApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<AdminDetailRepoImpl>(
    () => AdminDetailRepoImpl(getIt<AdminDetailApiService>()),
  );
  getIt.registerLazySingleton<UsersCubit>(
    () => UsersCubit(
      getIt<UsersRepoImpl>(),
      getIt<VendorDetailRepoImpl>(),
      getIt<CustomerDetailRepoImpl>(),
      getIt<AdminDetailRepoImpl>(),
      getIt<CategoriesRepoImpl>(),
      getIt<StoreRepoImpl>(),
    ),
  );

  // Orders feature
  // Domain layer omitted: pure pass-through — no business logic required.
  // lazySingleton so the PagingController survives route pop/push cycles.
  getIt.registerLazySingleton<OrdersApiService>(
    () => OrdersApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<OrdersRepoImpl>(
    () => OrdersRepoImpl(getIt<OrdersApiService>()),
  );
  getIt.registerLazySingleton<VendorOrdersApiService>(
    () => VendorOrdersApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<VendorOrdersRepoImpl>(
    () => VendorOrdersRepoImpl(getIt<VendorOrdersApiService>()),
  );
  getIt.registerLazySingleton<OrdersCubit>(
    () => OrdersCubit(
      getIt<OrdersRepoImpl>(),
      getIt<VendorOrdersRepoImpl>(),
      getIt<BrandService>(),
    ),
  );

  // Returns feature
  // Domain layer omitted: pure pass-through — no business logic required.
  // lazySingleton so the PagingController survives route pop/push cycles.
  getIt.registerLazySingleton<ReturnsApiService>(
    () => ReturnsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<ReturnsRepoImpl>(
    () => ReturnsRepoImpl(getIt<ReturnsApiService>()),
  );
  getIt.registerLazySingleton<ReturnsCubit>(
    () => ReturnsCubit(getIt<ReturnsRepoImpl>(), getIt<BrandService>()),
  );

  // Profile feature
  // Domain layer omitted: pure pass-through — no business logic required.
  getIt.registerLazySingleton<ProfileApiService>(
    () => ProfileApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<ProfileRepoImpl>(
    () =>
        ProfileRepoImpl(getIt<ProfileApiService>(), getIt<UploadApiService>()),
  );
  // lazySingleton so the same ProfileCubit (and its fetched profile data)
  // is shared between the sidebar header and dashboard greeting (US10, US13).
  getIt.registerLazySingleton<ProfileCubit>(
    () => ProfileCubit(getIt<ProfileRepoImpl>(), getIt<UploadApiService>()),
    dispose: (cubit) => cubit.close(),
  );

  // Products feature
  // Domain layer omitted: pure pass-through — no business logic required.
  getIt.registerLazySingleton<ProductsApiService>(
    () => ProductsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<ProductsRepoImpl>(
    () => ProductsRepoImpl(
      getIt<ProductsApiService>(),
      getIt<UploadApiService>(),
    ),
  );
  getIt.registerFactory<ProductsCubit>(
    () => ProductsCubit(
      getIt<ProductsRepoImpl>(),
      getIt<BrandService>(),
      getIt<CategoriesRepoImpl>(),
      getIt<LabelsRepoImpl>(),
    ),
  );

  // Geocoding feature (address search + reverse; backend proxy to Nominatim)
  // Domain layer omitted: pure pass-through — no business logic required.
  getIt.registerLazySingleton<GeocodingApiService>(
    () => GeocodingApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<GeocodingRepoImpl>(
    () => GeocodingRepoImpl(getIt<GeocodingApiService>()),
  );

  // Store feature
  // Domain layer omitted: pure pass-through — no business logic required.
  getIt.registerLazySingleton<StoreApiService>(
    () => StoreApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<StoreRepoImpl>(
    () => StoreRepoImpl(getIt<StoreApiService>(), getIt<UploadApiService>()),
  );
  getIt.registerFactory<StoreCubit>(
    () => StoreCubit(
      getIt<StoreRepoImpl>(),
      getIt<BrandService>(),
      getIt<ProductsRepoImpl>(),
      getIt<CategoriesRepoImpl>(),
      getIt<GeocodingRepoImpl>(),
    ),
  );

  // Reviews feature
  // Domain layer omitted: pure pass-through — no business logic required.
  // lazySingleton so both PagingControllers survive route pop/push cycles.
  getIt.registerLazySingleton<ReviewsApiService>(
    () => ReviewsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<ReviewsRepoImpl>(
    () => ReviewsRepoImpl(getIt<ReviewsApiService>()),
  );
  getIt.registerFactory<ReviewsCubit>(
    () => ReviewsCubit(
      getIt<ReviewsRepoImpl>(),
      getIt<BrandService>(),
      getIt<ProductsRepoImpl>(),
    ),
  );

  // Settings feature
  // Domain layer omitted: pure pass-through — no business logic required.
  getIt.registerLazySingleton<SettingsApiService>(
    () => SettingsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<SettingsRepoImpl>(
    () => SettingsRepoImpl(getIt<SettingsApiService>()),
  );
  getIt.registerFactory<SettingsCubit>(
    () => SettingsCubit(getIt<SettingsRepoImpl>()),
  );

  // Categories feature
  // Domain layer omitted: pure pass-through — no business logic required.
  // lazySingleton so the PagingController survives route pop/push cycles.
  getIt.registerLazySingleton<CategoriesApiService>(
    () => CategoriesApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<CategoriesRepoImpl>(
    () => CategoriesRepoImpl(
      getIt<CategoriesApiService>(),
      getIt<UploadApiService>(),
    ),
  );
  getIt.registerLazySingleton<CategoriesCubit>(
    () => CategoriesCubit(getIt<CategoriesRepoImpl>()),
  );
}
