# Quickstart: Vendor API Integration

**Branch**: `004-vendor-api-integration` | **Date**: 2026-06-16

Developer quick-reference for implementing the vendor API integration. Read this before writing any feature code.

---

## Prerequisites

All endpoints are `confirmed` in the backend (`mobile-dashboard-api-contracts v4.0.md`). Core infrastructure (DioClient, AppColors, AppNotifications, ErrorRetryWidget, PaginationModel) is already in place from `003-auth-admin-api-impl`.

---

## Mandatory Pre-Implementation Steps

1. **Add `yearly` to `DashboardPeriod` in `constants.dart`**:
   ```dart
   enum DashboardPeriod {
     @JsonValue('daily') daily,
     @JsonValue('weekly') weekly,
     @JsonValue('monthly') monthly,
     @JsonValue('yearly') yearly, // ADD THIS
   }
   ```

2. **Promote `UploadApiService` to core** — create `lib/core/network/upload_api_service.dart`:
   ```dart
   @RestApi(baseUrl: ApiConstants.baseUrl)
   abstract class UploadApiService {
     factory UploadApiService(Dio dio, {String baseUrl}) = _UploadApiService;

     @POST('/uploads/images')
     @MultiPart()
     Future<UploadApiResponse> uploadImage(
       @Part(name: 'image') File image,
     );
   }
   ```
   Promote `UploadResponseModel` from `profile/data/models/` to `core/network/models/upload_response_model.dart`.

3. **Register in `setupGetIt()`** (add at top of registration chain):
   ```dart
   // Upload service (shared across vendor features)
   getIt.registerLazySingleton<UploadApiService>(() => UploadApiService(dio));

   // BrandService (vendor session cache)
   getIt.registerLazySingleton<VendorDashboardApiService>(() => VendorDashboardApiService(dio));
   getIt.registerLazySingleton<BrandService>(
     () => BrandService(getIt<VendorDashboardApiService>()),
   );
   ```

---

## Implementation Order (Dependency-Safe Sequence)

```
Phase 0: Infrastructure
  1. constants.dart — add yearly to DashboardPeriod
  2. UploadApiService + UploadResponseModel → core/
  3. BrandService → vendor/data/services/

Phase 1: Vendor Dashboard (P1)
  4. VendorDashboardApiService + models + repo
  5. VendorDashboardCubit + state
  6. Wire VendorDashboardScreen

Phase 2: Vendor Orders (P1)
  7. VendorOrdersApiService + models + repo
  8. Extend OrdersState + OrdersCubit (vendor concern groups)
  9. Wire VendorOrdersScreen

Phase 3: Vendor Products (P1)
  10. ProductsApiService + models + repo
  11. ProductsCubit + state
  12. Wire ManageProductsScreen + AddEditProductScreen

Phase 4: Store Profile (P2)
  13. StoreApiService + models + repo
  14. StoreCubit + state
  15. Wire StoreProfileScreen + EditStoreProfileScreen

Phase 5: Reviews (P2)
  16. ReviewsApiService + models + repo
  17. ReviewsCubit + state
  18. Wire ProductsReviewsScreen + ProductReviewDetailScreen

Phase 6: Vendor Returns (P2)
  19. Extend ReturnsApiService (brand issues endpoint)
  20. Add VendorIssueListItemModel
  21. Extend ReturnsState + ReturnsCubit (vendor concern groups)
  22. Create VendorReturnsScreen (new screen)

Phase 7: Profile / Addresses (P3)
  23. Extend ProfileApiService (address CRUD)
  24. Add AddressModel + CreateAddressRequestModel
  25. Extend ProfileState + ProfileCubit (address concern groups)
  26. Wire EditProfileScreen address section

Phase 8: 003 AppDialogs → AppNotifications Migration
  27. Audit all 003 screens for AppDialogs item-level feedback
  28. Replace showDialogError/Success with AppNotifications.showError/Success
```

---

## Code Patterns — Required Templates

### Retrofit API Service

```dart
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class VendorDashboardApiService {
  factory VendorDashboardApiService(Dio dio, {String baseUrl}) = _VendorDashboardApiService;

  @GET('/vendor/dashboard/stats')
  Future<VendorStatsApiResponse> getStats({
    @Query('period') String? period,
  });

  @GET('/brands/me')
  Future<GetMyBrandApiResponse> getMyBrand();
}
```

### Repository Implementation

```dart
class VendorDashboardRepoImpl {
  final VendorDashboardApiService _service;
  VendorDashboardRepoImpl(this._service);

  Future<Either<ApiErrorHandler, VendorStatsData>> getStats(String? period) async {
    try {
      final response = await _service.getStats(period: period);
      return Right(response.data);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
```

### BrandService

```dart
class BrandService {
  final VendorDashboardApiService _api;
  BrandModel? _brand;

  BrandService(this._api);

  String? get brandId => _brand?.id;
  BrandModel? get brand => _brand;

  Future<Either<ApiErrorHandler, BrandModel>> init() async {
    if (_brand != null) return Right(_brand!);
    try {
      final response = await _api.getMyBrand();
      _brand = response.data.brand;
      return Right(_brand!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  void dispose() => _brand = null;
}
```

### Cubit with BrandService init

```dart
class VendorDashboardCubit extends Cubit<VendorDashboardState> {
  // Domain layer omitted: pure pass-through — no business logic required.
  final VendorDashboardRepoImpl _repo;
  final BrandService _brandService;

  VendorDashboardCubit(this._repo, this._brandService)
      : super(const VendorDashboardState.initial());

  Future<void> initVendorDashboard() async {
    emit(const VendorDashboardState.brandInitLoading());
    final brandResult = await _brandService.init();
    brandResult.fold(
      (error) => emit(VendorDashboardState.brandInitError(
        message: error.apiErrorModel.errorMessage ?? 'Failed to load brand',
      )),
      (_) {
        emit(const VendorDashboardState.brandInitSuccess());
        // fire both requests after brand is loaded
        loadStats();
        loadChart();
      },
    );
  }

  Future<void> loadStats({String period = 'monthly'}) async {
    emit(const VendorDashboardState.statsLoading());
    final result = await _repo.getStats(period);
    result.fold(
      (error) => emit(VendorDashboardState.statsError(
        message: error.apiErrorModel.errorMessage ?? 'Failed to load stats',
      )),
      (data) => emit(VendorDashboardState.statsSuccess(data)),
    );
  }
}
```

### Screen-level error (BrandService failure)

```dart
BlocBuilder<VendorDashboardCubit, VendorDashboardState>(
  buildWhen: (prev, curr) =>
      curr is VendorBrandInitLoading ||
      curr is VendorBrandInitSuccess ||
      curr is VendorBrandInitError,
  builder: (context, state) {
    return state.maybeWhen(
      brandInitLoading: () => Center(
        child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor),
      ),
      brandInitError: (message) => ErrorRetryWidget(
        message: message,
        onRetry: () => context.read<VendorDashboardCubit>().initVendorDashboard(),
      ),
      orElse: () => const SizedBox.shrink(),
    );
  },
)
```

### Item-level error (AppNotifications via BlocListener)

```dart
BlocListener<ProductsCubit, ProductsState>(
  listenWhen: (prev, curr) =>
      curr is ProductSaveSuccess || curr is ProductSaveError,
  listener: (context, state) {
    state.whenOrNull(
      saveSuccess: () => AppNotifications.showSuccess(context, 'Product saved'),
      saveError: (message) => AppNotifications.showError(context, message),
    );
  },
  child: ...,
)
```

### Concurrent image upload with retry

```dart
Future<void> uploadProductImages(List<File> images) async {
  emit(const ProductsState.uploadLoading());
  final results = await Future.wait(images.map(_uploadWithRetry));
  final successfulUrls = results.whereType<String>().toList();
  // update displayed image list to successfulUrls only (dropped = silently removed)
  emit(ProductsState.uploadSuccess(successfulUrls));
}

Future<String?> _uploadWithRetry(File image) async {
  final r1 = await _uploadRepo.uploadImage(image);
  if (r1.isRight()) return r1.fold((_) => null, (data) => data.url);
  final r2 = await _uploadRepo.uploadImage(image); // single retry
  return r2.fold((_) => null, (data) => data.url);
}
```

### Commented-out UI component (no API backing)

```dart
// TODO(#<issue>): Collection and tag fields are absent from the current product
// API contract (POST/PUT /products). Re-enable when the backend exposes these fields.
// AddProductCollectionCard(
//   onCollectionChanged: ...,
// ),
```

### Order status advance button (state machine)

```dart
Widget _buildAdvanceStatusButton(OrderStatus status, BuildContext context) {
  return switch (status) {
    OrderStatus.pending => AppTextButton(
        label: 'Mark as Preparing',
        onPressed: () => context.read<OrdersCubit>()
            .updateVendorOrderStatus(orderId, 'preparing'),
      ),
    OrderStatus.preparing => AppTextButton(
        label: 'Mark as Out for Delivery',
        onPressed: () => context.read<OrdersCubit>()
            .updateVendorOrderStatus(orderId, 'out_for_delivery'),
      ),
    _ => const SizedBox.shrink(), // no advance button
  };
}
```

---

## GetIt Registration Template (vendor additions)

Add to `setupGetIt()` in `dependency_injection.dart`:

```dart
// Upload service (shared)
getIt.registerLazySingleton<UploadApiService>(() => UploadApiService(dio));

// BrandService (vendor session cache)
getIt.registerLazySingleton<VendorDashboardApiService>(() => VendorDashboardApiService(dio));
getIt.registerLazySingleton<VendorDashboardRepoImpl>(
  () => VendorDashboardRepoImpl(getIt<VendorDashboardApiService>()),
);
getIt.registerLazySingleton<BrandService>(
  () => BrandService(getIt<VendorDashboardApiService>()),
);
getIt.registerFactory<VendorDashboardCubit>(
  () => VendorDashboardCubit(
    getIt<VendorDashboardRepoImpl>(),
    getIt<BrandService>(),
  ),
);

// Vendor Orders
getIt.registerLazySingleton<VendorOrdersApiService>(() => VendorOrdersApiService(dio));
getIt.registerLazySingleton<VendorOrdersRepoImpl>(
  () => VendorOrdersRepoImpl(getIt<VendorOrdersApiService>()),
);
// Note: OrdersCubit is already registered — extend it with vendor concerns, not replace it

// Products
getIt.registerLazySingleton<ProductsApiService>(() => ProductsApiService(dio));
getIt.registerLazySingleton<ProductsRepoImpl>(
  () => ProductsRepoImpl(getIt<ProductsApiService>(), getIt<UploadApiService>()),
);
getIt.registerFactory<ProductsCubit>(
  () => ProductsCubit(
    getIt<ProductsRepoImpl>(),
    getIt<BrandService>(),
  ),
);

// Store
getIt.registerLazySingleton<StoreApiService>(() => StoreApiService(dio));
getIt.registerLazySingleton<StoreRepoImpl>(
  () => StoreRepoImpl(getIt<StoreApiService>(), getIt<UploadApiService>()),
);
getIt.registerFactory<StoreCubit>(
  () => StoreCubit(
    getIt<StoreRepoImpl>(),
    getIt<BrandService>(),
  ),
);

// Reviews
getIt.registerLazySingleton<ReviewsApiService>(() => ReviewsApiService(dio));
getIt.registerLazySingleton<ReviewsRepoImpl>(
  () => ReviewsRepoImpl(getIt<ReviewsApiService>()),
);
getIt.registerFactory<ReviewsCubit>(
  () => ReviewsCubit(
    getIt<ReviewsRepoImpl>(),
    getIt<BrandService>(),
  ),
);
```

---

## Run After Every File Change

```bash
# Regenerate all code artifacts
flutter pub run build_runner build --delete-conflicting-outputs

# Regenerate locale keys (if lang files changed)
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization
dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization

# Verify zero warnings
flutter analyze

# Run tests
flutter test
```

---

## Checklist Before PR

- [ ] `flutter analyze` → 0 warnings
- [ ] `flutter test` → all pass
- [ ] All new Cubit state transitions verified with `bloc_test`
- [ ] Every vendor screen shows `CircularProgressIndicator` on loading and `ErrorRetryWidget` on screen-level failure
- [ ] Item-level errors use `AppNotifications.showError()` via `BlocListener`
- [ ] `AddProductCollectionCard` and `AddProductTagsCard` commented out with `// TODO(#<issue>):`
- [ ] `BrandService.init()` called only from `VendorDashboardCubit` (all others use cached `brandId`)
- [ ] 003 `AppDialogs.showDialogError/Success` → `AppNotifications.showError/Success` migration complete
- [ ] All new `@freezed` states and `@JsonSerializable` models regenerated via `build_runner`
- [ ] `DashboardPeriod.yearly` added to `constants.dart`
- [ ] `UploadApiService` registered in `setupGetIt()` once; no duplicate Dio constructions
- [ ] Vendor sidebar navigation wired to all new routes in `app_router.dart`
