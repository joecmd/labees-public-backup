import 'package:cross_file/cross_file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/features/categories/data/repos/categories_repo_impl.dart';
import 'package:labees_dashboard/features/store/data/models/update_brand_request_model.dart';
import 'package:labees_dashboard/features/store/data/repos/store_repo_impl.dart';
import 'package:labees_dashboard/features/users/data/models/brand_create_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/create_user_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_order_summary_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_brand_owner_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_customer_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_create_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_product_model.dart';
import 'package:labees_dashboard/features/users/data/models/update_admin_request_model.dart';
import 'package:labees_dashboard/features/users/data/repos/admin_detail_repo_impl.dart';
import 'package:labees_dashboard/features/users/data/repos/customer_detail_repo_impl.dart';
import 'package:labees_dashboard/features/users/data/repos/users_repo_impl.dart';
import 'package:labees_dashboard/features/users/data/repos/vendor_detail_repo_impl.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  final UsersRepoImpl _repo;
  final VendorDetailRepoImpl _vendorRepo;
  final CustomerDetailRepoImpl _customerRepo;
  final AdminDetailRepoImpl _adminRepo;
  final CategoriesRepoImpl _categoriesRepo;
  final StoreRepoImpl _storeRepo;

  static const int _pageSize = 20;

  final PagingController<int, CustomerOrderSummaryModel>
  customerOrdersPagingController = PagingController(firstPageKey: 1);

  // Users table uses numbered-page navigation (mirrors ProductsCubit table).
  int _usersPage = 1;
  int _usersTotalPages = 1;
  int get usersPage => _usersPage;
  int get usersTotalPages => _usersTotalPages;

  String? _activeSearch;
  UserRole? _activeRole;
  String? _activeSort;
  String? _activeOrder;

  String? _brandId;
  String? _activeCustomerId;
  String? _activeCustomerOrdersSearch;
  String? _activeVendorProductsSearch;

  // String? _createdVendorId;
  BrandCreateRequestModel? _pendingBrandRequest;

  List<VendorProductModel> _vendorProducts = [];

  int _vendorProductsPage = 1;
  int _vendorProductsTotalPages = 1;
  int get vendorProductsPage => _vendorProductsPage;
  int get vendorProductsTotalPages => _vendorProductsTotalPages;

  UsersCubit(
    this._repo,
    this._vendorRepo,
    this._customerRepo,
    this._adminRepo,
    this._categoriesRepo,
    this._storeRepo,
  ) : super(const UsersState.initial()) {
    customerOrdersPagingController.addPageRequestListener(
      _fetchCustomerOrdersPage,
    );
  }

  /// Loads a specific page of the users table (numbered-page navigation).
  Future<void> loadUsersPage(int page) async {
    _usersPage = page;
    emit(const UsersState.usersLoading());

    final result = await _repo.getUsers(
      page: page,
      limit: _pageSize,
      search: _activeSearch,
      role: _activeRole,
      sort: _activeSort,
      order: _activeOrder,
    );

    result.fold(
      (error) => emit(
        UsersState.usersError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to load users',
        ),
      ),
      (data) {
        _usersTotalPages = data.pagination.totalPages ?? 1;
        emit(UsersState.usersSuccess(data.users));
      },
    );
  }

  Future<void> _fetchCustomerOrdersPage(int pageKey) async {
    if (_activeCustomerId == null) {
      customerOrdersPagingController.error = 'No customer selected';
      return;
    }

    final result = await _customerRepo.getCustomerOrders(
      _activeCustomerId!,
      page: pageKey,
      limit: _pageSize,
      search: _activeCustomerOrdersSearch,
    );

    result.fold(
      (error) {
        customerOrdersPagingController.error =
            error.apiErrorModel.errorMessage ?? 'Failed to load orders';
        emit(
          UsersState.customerOrdersError(
            message:
                error.apiErrorModel.errorMessage ?? 'Failed to load orders',
          ),
        );
      },
      (data) {
        final isLastPage =
            (data.pagination?.page ?? pageKey) >=
            (data.pagination?.totalPages ?? 1);
        if (isLastPage) {
          customerOrdersPagingController.appendLastPage(data.orders ?? []);
        } else {
          customerOrdersPagingController.appendPage(
            data.orders ?? [],
            pageKey + 1,
          );
        }
      },
    );
  }

  void fetchUsers({
    String? search,
    UserRole? role,
    String? sort,
    String? order,
  }) {
    _activeSearch = search;
    _activeRole = role;
    _activeSort = sort;
    _activeOrder = order;
    // Applying a new filter/search resets to the first page.
    loadUsersPage(1);
  }

  Future<void> fetchUserStats({
    DashboardPeriod period = DashboardPeriod.monthly,
  }) async {
    emit(const UsersState.userStatsLoading());

    final result = await _repo.getUserStats(period);

    result.fold(
      (error) => emit(
        UsersState.userStatsError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to load stats',
        ),
      ),
      (stats) => emit(UsersState.userStatsSuccess(stats)),
    );
  }

  // — Vendor Detail concern group —

  Future<void> fetchVendorProfile(String brandOwnerId) async {
    emit(const UsersState.vendorProfileLoading());

    final result = await _vendorRepo.fetchVendorProfile(brandOwnerId);

    result.fold(
      (error) => emit(
        UsersState.vendorProfileError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load vendor profile',
        ),
      ),
      (profile) {
        _brandId = profile.brand?.id;
        emit(UsersState.vendorProfileSuccess(profile));
      },
    );
  }

  Future<void> fetchVendorStats(
    String brandOwnerId, {
    DashboardPeriod period = DashboardPeriod.monthly,
  }) async {
    emit(const UsersState.vendorStatsLoading());

    final result = await _vendorRepo.fetchVendorStats(
      brandOwnerId,
      period: period,
    );

    result.fold(
      (error) => emit(
        UsersState.vendorStatsError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load vendor stats',
        ),
      ),
      (stats) => emit(UsersState.vendorStatsSuccess(stats)),
    );
  }

  Future<void> fetchVendorRevenue(
    String brandOwnerId, {
    DashboardPeriod period = DashboardPeriod.monthly,
  }) async {
    emit(const UsersState.vendorRevenueLoading());

    final result = await _vendorRepo.fetchVendorRevenue(
      brandOwnerId,
      period: period,
    );

    result.fold(
      (error) => emit(
        UsersState.vendorRevenueError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load revenue data',
        ),
      ),
      (chart) => emit(UsersState.vendorRevenueSuccess(chart)),
    );
  }

  Future<void> fetchVendorProducts({int page = 1, int limit = 20}) async {
    if (_brandId == null) return;

    emit(const UsersState.vendorProductsLoading());

    final result = await _vendorRepo.fetchVendorProducts(
      _brandId!,
      page: page,
      limit: limit,
      search: _activeVendorProductsSearch,
    );

    result.fold(
      (error) => emit(
        UsersState.vendorProductsError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load products',
        ),
      ),
      (data) {
        _vendorProducts = data.products ?? [];
        _vendorProductsPage = data.pagination?.page ?? page;
        _vendorProductsTotalPages = data.pagination?.totalPages ?? 1;
        emit(UsersState.vendorProductsSuccess(_vendorProducts));
      },
    );
  }

  /// Loads a specific page of the vendor-details products table.
  Future<void> loadVendorProductsPage(int page) =>
      fetchVendorProducts(page: page);

  Future<void> searchVendorProducts(String? query) async {
    _activeVendorProductsSearch = (query == null || query.trim().isEmpty)
        ? null
        : query.trim();
    await fetchVendorProducts();
  }

  // — Vendor Product Delete concern group —

  /// listenWhen: vendorProductDelete states — shows AppNotifications in VendorProductsTable.
  Future<void> deleteVendorProduct(String productId) async {
    emit(const UsersState.vendorProductDeleteLoading());

    final result = await _repo.deleteVendorProduct(productId);

    result.fold(
      (error) => emit(
        UsersState.vendorProductDeleteError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to delete product',
        ),
      ),
      (_) {
        _vendorProducts = List.of(_vendorProducts)
          ..removeWhere((p) => p.id == productId);
        emit(const UsersState.vendorProductDeleteSuccess());
        emit(UsersState.vendorProductsSuccess(_vendorProducts));
      },
    );
  }

  // — Delete User (from the users table 3-dots menu) —

  /// True when a role has a backend delete endpoint. Admins/super-admins do not
  /// yet, so the UI hides Delete for those rows.
  bool canDeleteRole(UserRole role) =>
      role == UserRole.customer || role == UserRole.brandOwner;

  /// Deletes a customer or brand owner, routing to the correct endpoint by role.
  /// On success the current users page is reloaded so the row disappears.
  Future<void> deleteUser({
    required String userId,
    required UserRole role,
  }) async {
    emit(const UsersState.deleteUserLoading());

    final result = role == UserRole.brandOwner
        ? await _vendorRepo.deleteBrandOwner(userId)
        : await _customerRepo.deleteCustomer(userId);

    await result.fold(
      (error) async => emit(
        UsersState.deleteUserError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to delete user',
        ),
      ),
      (_) async {
        emit(const UsersState.deleteUserSuccess());
        await loadUsersPage(_usersPage);
      },
    );
  }

  Future<void> setUserSuspension({
    required String userId,
    required bool suspended,
    String? reason,
  }) async {
    emit(const UsersState.suspensionLoading());
    final result = await _repo.setUserSuspension(
      userId: userId,
      suspended: suspended,
      reason: reason,
    );
    await result.fold(
      (error) async => emit(
        UsersState.suspensionError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to update account status',
        ),
      ),
      (_) async {
        emit(UsersState.suspensionSuccess(suspended: suspended));
        await loadUsersPage(_usersPage);
        await fetchUserStats();
      },
    );
  }

  Future<void> fetchUserAudit(String userId) async {
    emit(const UsersState.auditLoading());
    final result = await _repo.getUserAudit(userId);
    result.fold(
      (error) => emit(
        UsersState.auditError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load account history',
        ),
      ),
      (audit) => emit(UsersState.auditSuccess(audit)),
    );
  }

  Future<void> updateUserRole(String userId, UserRole role) async {
    emit(const UsersState.roleUpdateLoading());
    final result = await _repo.updateUserRole(userId, role);
    await result.fold(
      (error) async => emit(
        UsersState.roleUpdateError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to update user role',
        ),
      ),
      (_) async {
        emit(const UsersState.roleUpdateSuccess());
        await loadUsersPage(_usersPage);
        await fetchUserStats();
      },
    );
  }

  // — Create User (Customer / Admin) concern group —

  Future<void> createUser(CreateUserRequestModel request) async {
    emit(const UsersState.createUserLoading());

    final result = await _repo.createUser(request);

    result.fold(
      (error) => emit(
        UsersState.createUserError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to create user',
        ),
      ),
      (_) => emit(const UsersState.createUserSuccess()),
    );
  }

  // — Create Vendor With Brand concern group —

  Future<void> createVendorWithBrand({
    required VendorCreateRequestModel vendorRequest,
    required BrandCreateRequestModel brandRequest,
    XFile? logoFile,
  }) async {
    emit(const UsersState.createVendorWithBrandLoading());

    // Step 1: create the vendor user account.
    final vendorResult = await _repo.createBrandOwner(vendorRequest);
    String? createdOwnerId;
    final vendorFailed = vendorResult.fold(
      (error) {
        emit(
          UsersState.createVendorError(
            message:
                error.apiErrorModel.errorMessage ??
                'Failed to create vendor account',
          ),
        );
        return true;
      },
      (data) {
        createdOwnerId = data.id;
        return false;
      },
    );
    if (vendorFailed) return;

    // Step 2 (optional): upload logo. Failure is silent — admin can add later.
    String? logoUrl;
    if (logoFile != null) {
      final uploadResult = await _repo.uploadLogoImage(logoFile);
      uploadResult.fold(
        (_) {}, // logo upload failure does not abort brand creation
        (url) => logoUrl = url,
      );
    }

    // Link the brand to the just-created owner and attach the uploaded logo.
    final resolvedBrandRequest = BrandCreateRequestModel(
      name: brandRequest.name,
      description: brandRequest.description,
      logoUrl: logoUrl ?? brandRequest.logoUrl,
      categoryIds: brandRequest.categoryIds,
      contact: brandRequest.contact,
      location: brandRequest.location,
      socialLinks: brandRequest.socialLinks,
      commissionPlan: brandRequest.commissionPlan,
      // Non-null: the `vendorFailed` guard above returns unless step 1 succeeded
      // and set `createdOwnerId` from the created brand owner.
      ownerId: createdOwnerId!,
    );
    _pendingBrandRequest = resolvedBrandRequest;

    // Step 3: create the brand.
    final brandResult = await _repo.createBrand(resolvedBrandRequest);
    brandResult.fold(
      (error) => emit(
        UsersState.createBrandError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to create brand',
        ),
      ),
      (_) => emit(const UsersState.createVendorWithBrandSuccess()),
    );
  }

  Future<void> retryBrandCreation() async {
    if (_pendingBrandRequest == null) return;
    emit(const UsersState.createVendorWithBrandLoading());
    final result = await _repo.createBrand(_pendingBrandRequest!);
    result.fold(
      (error) => emit(
        UsersState.createBrandError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to create brand',
        ),
      ),
      (_) => emit(const UsersState.createVendorWithBrandSuccess()),
    );
  }

  // — Customer Detail concern group —

  Future<void> fetchCustomerDetail(String customerId) async {
    _activeCustomerId = customerId;
    emit(const UsersState.customerProfileLoading());

    final result = await _customerRepo.getCustomerDetail(customerId);

    result.fold(
      (error) => emit(
        UsersState.customerProfileError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load customer profile',
        ),
      ),
      (profile) => emit(UsersState.customerProfileSuccess(profile)),
    );
  }

  // — Admin Detail concern group —

  Future<void> fetchAdminDetail(String userId) async {
    emit(const UsersState.adminProfileLoading());

    final result = await _adminRepo.getAdminDetail(userId);

    result.fold(
      (error) => emit(
        UsersState.adminProfileError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load admin profile',
        ),
      ),
      (profile) => emit(UsersState.adminProfileSuccess(profile)),
    );
  }

  /// Update returns no body, so on success we re-fetch the detail and re-emit
  /// adminProfileSuccess (rebuilds the card) then adminSaveSuccess (side-effect).
  Future<void> saveAdmin(String userId, UpdateAdminRequestModel request) async {
    emit(const UsersState.saveAdminLoading());
    final result = await _adminRepo.updateAdmin(userId, request);
    await result.fold(
      (error) async => emit(
        UsersState.saveAdminError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to save admin',
        ),
      ),
      (_) async {
        final refreshed = await _adminRepo.getAdminDetail(userId);
        refreshed.fold(
          (_) {},
          (profile) => emit(UsersState.adminProfileSuccess(profile)),
        );
        emit(const UsersState.saveAdminSuccess());
      },
    );
  }

  Future<void> fetchCustomerStats(String customerId) async {
    emit(const UsersState.customerStatsLoading());

    final result = await _customerRepo.getCustomerStats(customerId);

    result.fold(
      (error) => emit(
        UsersState.customerStatsError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load customer stats',
        ),
      ),
      (stats) => emit(UsersState.customerStatsSuccess(stats)),
    );
  }

  Future<void> fetchCustomerActivity(String customerId) async {
    emit(const UsersState.customerActivityLoading());

    final result = await _customerRepo.getCustomerActivity(customerId);

    result.fold(
      (error) => emit(
        UsersState.customerActivityError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load customer activity',
        ),
      ),
      (activities) => emit(UsersState.customerActivitySuccess(activities)),
    );
  }

  void fetchCustomerOrders(String customerId) {
    _activeCustomerId = customerId;
    _activeCustomerOrdersSearch = null;
    // FR-007: the order-history table renders through PagedListView, which
    // re-requests the first page itself when the controller is refreshed.
    // Unlike the Users table (ListenableBuilder), no manual
    // notifyPageRequestListeners is needed here — calling it caused a second,
    // duplicate fetch of page 1.
    customerOrdersPagingController.refresh();
  }

  void searchCustomerOrders(String? query) {
    _activeCustomerOrdersSearch = (query == null || query.trim().isEmpty)
        ? null
        : query.trim();
    // FR-007: PagedListView re-requests on refresh; no manual notify (see
    // fetchCustomerOrders) — avoids a duplicate search fetch.
    customerOrdersPagingController.refresh();
  }

  // — Save Customer (US5) —

  Future<void> saveCustomer(
    String customerId,
    UpdateCustomerRequestModel request,
  ) async {
    emit(const UsersState.saveCustomerLoading());

    final result = await _customerRepo.updateCustomer(customerId, request);

    await result.fold(
      // FR-005: edits stay on screen on error (controllers untouched).
      (error) async => emit(
        UsersState.saveCustomerError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to save customer',
        ),
      ),
      // FR-005: the update API returns no body, so re-fetch the detail and
      // re-emit customerProfileSuccess — the info card rebuilds with the saved
      // values immediately (no re-navigation).
      (_) async {
        final refreshed = await _customerRepo.getCustomerDetail(customerId);
        refreshed.fold(
          (_) {},
          (profile) => emit(UsersState.customerProfileSuccess(profile)),
        );
        emit(const UsersState.saveCustomerSuccess());
      },
    );
  }

  // — Save Vendor (US5) —

  /// Admin: enable/disable the coupon feature for a vendor, then refresh the
  /// vendor detail so the UI reflects it.
  Future<void> setVendorCouponsEnabled(
    String brandOwnerId,
    bool enabled,
  ) async {
    emit(const UsersState.saveVendorLoading());
    final result = await _vendorRepo.setCouponsEnabled(brandOwnerId, enabled);
    result.fold(
      (error) => emit(
        UsersState.saveVendorError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to update coupons',
        ),
      ),
      (_) async {
        await fetchVendorProfile(brandOwnerId);
        emit(const UsersState.saveVendorSuccess());
      },
    );
  }

  Future<void> saveVendor(
    String brandOwnerId,
    UpdateBrandOwnerRequestModel request, {
    String? storeName,
  }) async {
    emit(const UsersState.saveVendorLoading());

    // Step 1: update the brand-owner (account) fields.
    final ownerResult = await _vendorRepo.updateBrandOwner(
      brandOwnerId,
      request,
    );
    final ownerFailed = ownerResult.fold((error) {
      emit(
        UsersState.saveVendorError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to save vendor',
        ),
      );
      return true;
    }, (_) => false);
    if (ownerFailed) return;

    // Step 2 (optional): persist the brand name via PUT /brands/:id when edited.
    final trimmedName = storeName?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty && _brandId != null) {
      final brandResult = await _storeRepo.updateBrand(
        _brandId!,
        UpdateBrandRequestModel(
          // Only the English brand name is editable on the admin vendor form;
          // `ar` is omitted (not sent) so an existing Arabic name isn't blanked.
          name: BrandName(
            en: BrandNameLocale(name: trimmedName, description: trimmedName),
          ),
        ),
      );
      final brandFailed = brandResult.fold((error) {
        emit(
          UsersState.saveVendorError(
            message: error.apiErrorModel.errorMessage ?? 'Failed to save brand',
          ),
        );
        return true;
      }, (_) => false);
      if (brandFailed) return;
    }

    // FR-005: updates return no body — re-fetch the profile and re-emit
    // vendorProfileSuccess so the info panel reflects the saved values
    // immediately (no re-navigation).
    final refreshed = await _vendorRepo.fetchVendorProfile(brandOwnerId);
    refreshed.fold(
      (_) {},
      (profile) => emit(UsersState.vendorProfileSuccess(profile)),
    );
    emit(const UsersState.saveVendorSuccess());
  }

  // — Load Main Categories (US2) —

  Future<void> loadMainCategories() async {
    emit(const UsersState.loadMainCategoriesLoading());

    final result = await _categoriesRepo.fetchMainCategories();

    result.fold(
      (error) => emit(
        UsersState.loadMainCategoriesError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load categories',
        ),
      ),
      (categories) => emit(UsersState.loadMainCategoriesSuccess(categories)),
    );
  }

  @override
  Future<void> close() {
    customerOrdersPagingController.dispose();
    return super.close();
  }
}
