import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/core/network/dio_client.dart';
import 'package:labees/features/addresses/data/repos/addresses_repo.dart';
import 'package:labees/features/addresses/presentation/cubits/addresses_cubit.dart';
import 'package:labees/features/brands/data/apis/brands_api_service.dart';
import 'package:labees/features/brands/data/repos/brands_repo_impl.dart';
import 'package:labees/features/brands/domain/repos/brands_repo.dart';
import 'package:labees/features/brands/domain/usecases/get_all_brands.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_category_products_usecase.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_category_usecase.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_product_usecase.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/cart/data/apis/cart_api_service.dart';
import 'package:labees/features/cart/data/repos/cart_repo_impl.dart';
import 'package:labees/features/cart/domain/repos/cart_repo.dart';
import 'package:labees/features/cart/domain/usecases/add_to_cart_usecase.dart';
import 'package:labees/features/cart/domain/usecases/get_cart_usecase.dart';
import 'package:labees/features/cart/domain/usecases/remove_cart_item_usecase.dart';
import 'package:labees/features/cart/domain/usecases/update_cart_item_usecase.dart';
import 'package:labees/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:labees/features/addresses/data/apis/addresses_api_service.dart';
import 'package:labees/features/checkout/data/apis/checkout_api_service.dart';
import 'package:labees/features/checkout/data/repos/checkout_repo_impl.dart';
import 'package:labees/features/checkout/domain/repos/checkout_repo.dart';
import 'package:labees/features/checkout/domain/usecases/complete_checkout_usecase.dart';
import 'package:labees/features/checkout/presentation/cubits/checkout_cubit.dart';
import 'package:labees/features/forget_password/presentation/cubits/foreget_password_cubit.dart';
import 'package:labees/features/forget_password/data/apis/forget_password_api_service.dart';
import 'package:labees/features/forget_password/data/repos/forget_password_repo_impl.dart';
import 'package:labees/features/forget_password/domain/repos/forget_password_repo.dart';
import 'package:labees/features/help_center/data/apis/help_center_api_service.dart';
import 'package:labees/features/help_center/data/apis/order_issues_api_service.dart';
import 'package:labees/features/help_center/data/repos/help_center_repo_impl.dart';
import 'package:labees/features/help_center/domain/repos/help_center_repo.dart';
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';
import 'package:labees/features/help_center/data/repos/order_issues_repo_impl.dart';
import 'package:labees/features/help_center/domain/usecases/get_contact_info_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/validate_order_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/upload_image_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_missing_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_wrong_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_damaged_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_late_order_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/cancel_order_usecase.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/cubits/support_tickets_cubit.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/cubits/curated_home_cubit.dart';
import 'package:labees/features/discover/presentation/cubits/discover_cubit.dart';
import 'package:labees/features/login/data/apis/login_api_service.dart';
import 'package:labees/features/login/data/repos/login_repo_impl.dart';
import 'package:labees/features/login/domain/repos/login_repo.dart';
import 'package:labees/features/login/domain/usecases/login_usecase.dart';
import 'package:labees/features/orders/data/apis/orders_api_service.dart';
import 'package:labees/features/orders/data/repos/orders_repo_impl.dart';
import 'package:labees/features/orders/domain/repos/orders_repo.dart';
import 'package:labees/features/orders/domain/usecases/get_order_details_usecase.dart';
import 'package:labees/features/orders/domain/usecases/get_user_orders_usecase.dart';
import 'package:labees/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees/features/product/data/apis/product_api_service.dart';
import 'package:labees/features/product/data/repos/product_repo_impl.dart';
import 'package:labees/features/product/domain/repos/product_repo.dart';
import 'package:labees/features/product/domain/usecases/get_product_details_usecase.dart';
import 'package:labees/features/reviews/domain/usecases/get_product_reviews_usecase.dart';
import 'package:labees/features/reviews/domain/usecases/submit_review_usecase.dart';
import 'package:labees/features/reviews/domain/usecases/update_review_usecase.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/reviews/data/apis/reviews_api_service.dart';
import 'package:labees/features/reviews/data/repos/reviews_repo_impl.dart';
import 'package:labees/features/reviews/domain/repos/reviews_repo.dart';
import 'package:labees/features/favorite/data/apis/favorites_api_service.dart';
import 'package:labees/features/favorite/data/repos/favorites_repo_impl.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';
import 'package:labees/features/favorite/domain/usecases/get_favorite_products_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/get_followed_brands_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/add_to_favorites_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/remove_from_favorites_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/follow_brand_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/unfollow_brand_usecase.dart';
import 'package:labees/features/favorite/presentation/cubits/favorites_cubit.dart';
import 'package:labees/features/profile/data/apis/profile_api_service.dart';
import 'package:labees/features/profile/data/repos/profile_repo_impl.dart';
import 'package:labees/features/profile/domain/repos/profile_repo.dart';
import 'package:labees/features/profile/domain/usecases/change_password_usecase.dart';
import 'package:labees/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:labees/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees/features/signup/data/apis/signup_api_service.dart';
import 'package:labees/features/signup/data/repos/signup_repo_impl.dart';
import 'package:labees/features/signup/domain/repos/signup_repo.dart';
import 'package:labees/features/signup/domain/usecases/signup_usecase.dart';
import 'package:labees/features/login/presentation/cubit/login_cubit.dart';
import 'package:labees/features/signup/presentation/cubits/signup_cubit.dart';
import 'package:labees/features/home/data/apis/home_api_service.dart';
import 'package:labees/features/home/data/repos/home_repository.dart';
import 'package:labees/features/notifications/data/apis/notifications_api_service.dart';
import 'package:labees/features/notifications/data/repos/notifications_repo_impl.dart';
import 'package:labees/features/notifications/domain/repos/notifications_repo.dart';
import 'package:labees/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:labees/features/notifications/domain/usecases/mark_all_as_read_usecase.dart';
import 'package:labees/features/notifications/presentation/cubits/notifications_cubit.dart';

final getIt = GetIt.instance;

void setupGetIt() {
  // Dio
  Dio dio = DioClient.getDio();

  // Login
  getIt.registerLazySingleton<LoginApiService>(
    () => LoginApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<LoginRepo>(() => LoginRepoImpl(getIt()));
  getIt.registerLazySingleton<LoginUsecase>(() => LoginUsecase(getIt()));
  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt()));

  // Signup
  getIt.registerLazySingleton<SignupApiService>(
    () => SignupApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<SignupRepo>(() => SignupRepoImpl(getIt()));
  getIt.registerLazySingleton<SignupUsecase>(() => SignupUsecase(getIt()));
  getIt.registerFactory<SignupCubit>(() => SignupCubit(getIt()));

  // Forget Password
  getIt.registerLazySingleton<ForgetPasswordApiService>(
    () => ForgetPasswordApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<ForgetPasswordRepo>(
    () => ForgetPasswordRepoImpl(getIt()),
  );
  getIt.registerFactory<ForgetPasswordCubit>(
    () => ForgetPasswordCubit(getIt()),
  );
  // getIt.registerLazySingleton<ForgetPasswordUsecase>(() => ForgetPasswordUsecase(getIt()));

  // Product
  getIt.registerLazySingleton<ProductApiService>(
    () => ProductApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<ProductRepo>(() => ProductRepoImpl(getIt()));
  getIt.registerLazySingleton<GetProductDetailsUsecase>(
    () => GetProductDetailsUsecase(getIt()),
  );

  // Reviews (T115 - US5)
  getIt.registerLazySingleton<ReviewsApiService>(
    () => ReviewsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<ReviewsRepo>(() => ReviewsRepoImpl(getIt()));
  getIt.registerLazySingleton<GetProductReviewsUsecase>(
    () => GetProductReviewsUsecase(getIt()),
  );
  getIt.registerLazySingleton<SubmitReviewUsecase>(
    () => SubmitReviewUsecase(getIt()),
  );
  getIt.registerLazySingleton<UpdateReviewUsecase>(
    () => UpdateReviewUsecase(getIt()),
  );

  // Product - Updated to use favorites from favorite feature (T075) and reviews (T115)
  getIt.registerFactory<ProductCubit>(
    () => ProductCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );

  // Profile
  getIt.registerLazySingleton<ProfileApiService>(
    () => ProfileApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<ProfileRepo>(() => ProfileRepoImpl(getIt()));
  getIt.registerLazySingleton<ChangePasswordUsecase>(
    () => ChangePasswordUsecase(getIt()),
  );
  getIt.registerLazySingleton<UpdateProfileUsecase>(
    () => UpdateProfileUsecase(getIt()),
  );
  getIt.registerLazySingleton<GetProfileUsecase>(
    () => GetProfileUsecase(getIt()),
  );
  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(getIt(), getIt(), getIt()),
  );

  // Brands
  getIt.registerLazySingleton<BrandsApiService>(
    () => BrandsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<BrandsRepo>(() => BrandsRepoImpl(getIt()));
  getIt.registerLazySingleton<GetAllBrandsUsecase>(
    () => GetAllBrandsUsecase(getIt()),
  );
  getIt.registerLazySingleton<GetBrandProductUsecase>(
    () => GetBrandProductUsecase(getIt()),
  );
  getIt.registerLazySingleton<GetBrandCategoryUsecase>(
    () => GetBrandCategoryUsecase(getIt()),
  );
  getIt.registerLazySingleton<GetBrandCategoryProductsUsecase>(
    () => GetBrandCategoryProductsUsecase(getIt()),
  );
  getIt.registerFactory<BrandsCubit>(
    () => BrandsCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );

  // Cart
  getIt.registerLazySingleton<CartApiService>(
    () => CartApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<CartRepo>(() => CartRepoImpl(getIt()));
  getIt.registerLazySingleton<GetCartUsecase>(() => GetCartUsecase(getIt()));
  getIt.registerLazySingleton<AddToCartUsecase>(
    () => AddToCartUsecase(getIt()),
  );
  getIt.registerLazySingleton<UpdateCartItemUsecase>(
    () => UpdateCartItemUsecase(getIt()),
  );
  getIt.registerLazySingleton<RemoveCartItemUsecase>(
    () => RemoveCartItemUsecase(getIt()),
  );
  getIt.registerFactory<CartCubit>(
    () => CartCubit(getIt(), getIt(), getIt(), getIt()),
  );

  // Addresses
  getIt.registerLazySingleton<AddressesApiService>(
    () => AddressesApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<AddressesRepo>(() => AddressesRepo(getIt()));
  getIt.registerFactory<AddressesCubit>(() => AddressesCubit(getIt()));

  // Checkout
  getIt.registerLazySingleton<CheckoutApiService>(
    () => CheckoutApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<CheckoutRepo>(() => CheckoutRepoImpl(getIt()));
  getIt.registerLazySingleton<CompleteCheckoutUsecase>(
    () => CompleteCheckoutUsecase(getIt()),
  );
  getIt.registerFactory<CheckoutCubit>(() => CheckoutCubit(getIt(), getIt()));

  // Orders
  getIt.registerLazySingleton<OrdersApiService>(
    () => OrdersApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<OrdersRepo>(() => OrdersRepoImpl(getIt()));
  getIt.registerLazySingleton<GetUserOrdersUsecase>(
    () => GetUserOrdersUsecase(getIt()),
  );
  getIt.registerLazySingleton<GetOrderDetailsUsecase>(
    () => GetOrderDetailsUsecase(getIt()),
  );
  getIt.registerFactory<OrdersCubit>(() => OrdersCubit(getIt(), getIt()));

  // Home
  getIt.registerLazySingleton<HomeApiService>(
    () => HomeApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<HomeRepo>(() => HomeRepo(getIt()));
  getIt.registerFactory<HomeCubit>(() => HomeCubit(getIt(), getIt()));
  getIt.registerFactory<CuratedHomeCubit>(() => CuratedHomeCubit(getIt()));

  // Discover feed (full-screen scroll) — reuses HomeRepo for products.
  getIt.registerFactory<DiscoverCubit>(() => DiscoverCubit(getIt()));

  // Notifications
  getIt.registerLazySingleton<NotificationsApiService>(
    () => NotificationsApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<NotificationsRepo>(
    () => NotificationsRepoImpl(getIt()),
  );
  getIt.registerLazySingleton<GetNotificationsUsecase>(
    () => GetNotificationsUsecase(getIt()),
  );
  getIt.registerLazySingleton<MarkAllAsReadUsecase>(
    () => MarkAllAsReadUsecase(getIt()),
  );
  getIt.registerFactory<NotificationsCubit>(
    () => NotificationsCubit(getIt(), getIt()),
  );

  // Favorites (T056-T077 - US3)
  getIt.registerLazySingleton<FavoritesApiService>(
    () => FavoritesApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<FavoritesRepo>(() => FavoritesRepoImpl(getIt()));
  getIt.registerLazySingleton<GetFavoriteProductsUsecase>(
    () => GetFavoriteProductsUsecase(getIt()),
  );
  getIt.registerLazySingleton<GetFollowedBrandsUsecase>(
    () => GetFollowedBrandsUsecase(getIt()),
  );
  getIt.registerLazySingleton<AddToFavoritesUsecase>(
    () => AddToFavoritesUsecase(getIt()),
  );
  getIt.registerLazySingleton<RemoveFromFavoritesUsecase>(
    () => RemoveFromFavoritesUsecase(getIt()),
  );
  getIt.registerLazySingleton<FollowBrandUsecase>(
    () => FollowBrandUsecase(getIt()),
  );
  getIt.registerLazySingleton<UnfollowBrandUsecase>(
    () => UnfollowBrandUsecase(getIt()),
  );
  getIt.registerFactory<FavoritesCubit>(() => FavoritesCubit(getIt(), getIt()));

  // Help Center
  getIt.registerLazySingleton<HelpCenterApiService>(
    () => HelpCenterApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<HelpCenterRepo>(
    () => HelpCenterRepoImpl(getIt()),
  );
  getIt.registerLazySingleton<GetContactInfoUsecase>(
    () => GetContactInfoUsecase(getIt()),
  );

  // Order Issues
  getIt.registerLazySingleton<OrderIssuesApiService>(
    () => OrderIssuesApiService(dio, baseUrl: ApiConstants.baseUrl),
  );
  getIt.registerLazySingleton<OrderIssuesRepo>(
    () => OrderIssuesRepoImpl(getIt()),
  );
  getIt.registerLazySingleton<ValidateOrderUsecase>(
    () => ValidateOrderUsecase(getIt()),
  );
  getIt.registerLazySingleton<UploadImageUsecase>(
    () => UploadImageUsecase(getIt()),
  );
  getIt.registerLazySingleton<ReportMissingItemUsecase>(
    () => ReportMissingItemUsecase(getIt()),
  );
  getIt.registerLazySingleton<ReportWrongItemUsecase>(
    () => ReportWrongItemUsecase(getIt()),
  );
  getIt.registerLazySingleton<ReportDamagedItemUsecase>(
    () => ReportDamagedItemUsecase(getIt()),
  );
  getIt.registerLazySingleton<ReportLateOrderUsecase>(
    () => ReportLateOrderUsecase(getIt()),
  );
  getIt.registerLazySingleton<CancelOrderUsecase>(
    () => CancelOrderUsecase(getIt()),
  );

  getIt.registerFactory<HelpCenterCubit>(
    () => HelpCenterCubit(
      getIt<GetContactInfoUsecase>(),
      getIt<ValidateOrderUsecase>(),
      getIt<UploadImageUsecase>(),
      getIt<ReportMissingItemUsecase>(),
      getIt<ReportWrongItemUsecase>(),
      getIt<ReportDamagedItemUsecase>(),
      getIt<ReportLateOrderUsecase>(),
      getIt<CancelOrderUsecase>(),
      getIt<OrdersRepo>(),
    ),
  );
  getIt.registerFactory<SupportTicketsCubit>(
    () => SupportTicketsCubit(getIt<HelpCenterRepo>()),
  );
}
