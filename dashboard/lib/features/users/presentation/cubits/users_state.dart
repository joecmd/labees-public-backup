import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/users/data/models/admin_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/admin_user_model.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_activity_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/customer_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/user_stats_model.dart';
import 'package:labees_dashboard/features/users/data/models/user_audit_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_product_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_revenue_chart_model.dart';

part 'users_state.freezed.dart';

@freezed
sealed class UsersState with _$UsersState {
  const factory UsersState.initial() = _Initial;

  // — Users List (paginated table) —
  const factory UsersState.usersLoading() = UsersListLoading;
  const factory UsersState.usersSuccess(List<AdminUserModel> users) =
      UsersListSuccess;
  const factory UsersState.usersError({required String message}) =
      UsersListError;

  // — User Stats —
  const factory UsersState.userStatsLoading() = UsersStatsLoading;
  const factory UsersState.userStatsSuccess(UserStatsModel stats) =
      UsersStatsSuccess;
  const factory UsersState.userStatsError({required String message}) =
      UsersStatsError;

  // — Vendor Profile —
  const factory UsersState.vendorProfileLoading() = VendorProfileLoading;
  const factory UsersState.vendorProfileSuccess(BrandOwnerDetailModel profile) =
      VendorProfileSuccess;
  const factory UsersState.vendorProfileError({required String message}) =
      VendorProfileError;

  // — Vendor Stats —
  const factory UsersState.vendorStatsLoading() = VendorStatsLoading;
  const factory UsersState.vendorStatsSuccess(BrandOwnerStatsModel stats) =
      VendorStatsSuccess;
  const factory UsersState.vendorStatsError({required String message}) =
      VendorStatsError;

  // — Vendor Revenue —
  const factory UsersState.vendorRevenueLoading() = VendorRevenueLoading;
  const factory UsersState.vendorRevenueSuccess(VendorRevenueChartModel chart) =
      VendorRevenueSuccess;
  const factory UsersState.vendorRevenueError({required String message}) =
      VendorRevenueError;

  // — Vendor Products —
  const factory UsersState.vendorProductsLoading() = VendorProductsLoading;
  const factory UsersState.vendorProductsSuccess(
    List<VendorProductModel> products,
  ) = VendorProductsSuccess;
  const factory UsersState.vendorProductsError({required String message}) =
      VendorProductsError;

  // — Customer Detail —
  const factory UsersState.customerProfileLoading() = CustomerProfileLoading;
  const factory UsersState.customerProfileSuccess(CustomerDetailModel profile) =
      CustomerProfileSuccess;
  const factory UsersState.customerProfileError({required String message}) =
      CustomerProfileError;

  const factory UsersState.customerStatsLoading() = CustomerStatsLoading;
  const factory UsersState.customerStatsSuccess(CustomerStatsModel stats) =
      CustomerStatsSuccess;
  const factory UsersState.customerStatsError({required String message}) =
      CustomerStatsError;

  const factory UsersState.customerActivityLoading() = CustomerActivityLoading;
  const factory UsersState.customerActivitySuccess(
    List<CustomerActivityModel> activities,
  ) = CustomerActivitySuccess;
  const factory UsersState.customerActivityError({required String message}) =
      CustomerActivityError;

  // Orders are paginated via PagingController — only the error state is emitted.
  const factory UsersState.customerOrdersError({required String message}) =
      CustomerOrdersError;

  // — Create User (Customer / Admin) —
  const factory UsersState.createUserLoading() = CreateUserLoading;
  const factory UsersState.createUserSuccess() = CreateUserSuccess;
  const factory UsersState.createUserError({required String message}) =
      CreateUserError;

  // — Create Vendor With Brand —
  const factory UsersState.createVendorWithBrandLoading() =
      CreateVendorWithBrandLoading;
  const factory UsersState.createVendorWithBrandSuccess() =
      CreateVendorWithBrandSuccess;
  const factory UsersState.createVendorError({required String message}) =
      CreateVendorError;
  const factory UsersState.createBrandError({required String message}) =
      CreateBrandError;

  // — Vendor Product Delete —
  const factory UsersState.vendorProductDeleteLoading() =
      VendorProductDeleteLoading;
  const factory UsersState.vendorProductDeleteSuccess() =
      VendorProductDeleteSuccess;
  const factory UsersState.vendorProductDeleteError({required String message}) =
      VendorProductDeleteError;

  // — Delete User (customer / brand owner) from the users table —
  const factory UsersState.deleteUserLoading() = DeleteUserLoading;
  const factory UsersState.deleteUserSuccess() = DeleteUserSuccess;
  const factory UsersState.deleteUserError({required String message}) =
      DeleteUserError;

  // — Account suspension —
  const factory UsersState.suspensionLoading() = UserSuspensionLoading;
  const factory UsersState.suspensionSuccess({required bool suspended}) =
      UserSuspensionSuccess;
  const factory UsersState.suspensionError({required String message}) =
      UserSuspensionError;

  // — Account audit —
  const factory UsersState.auditLoading() = UserAuditLoading;
  const factory UsersState.auditSuccess(List<UserAuditModel> audit) =
      UserAuditSuccess;
  const factory UsersState.auditError({required String message}) =
      UserAuditError;

  // — Customer/admin role change —
  const factory UsersState.roleUpdateLoading() = UserRoleUpdateLoading;
  const factory UsersState.roleUpdateSuccess() = UserRoleUpdateSuccess;
  const factory UsersState.roleUpdateError({required String message}) =
      UserRoleUpdateError;

  // — Load Main Categories (US2) —
  const factory UsersState.loadMainCategoriesLoading() =
      LoadMainCategoriesLoading;
  const factory UsersState.loadMainCategoriesSuccess(
    List<CategoryModel> categories,
  ) = LoadMainCategoriesSuccess;
  const factory UsersState.loadMainCategoriesError({required String message}) =
      LoadMainCategoriesError;

  // — Save Customer (US5) —
  const factory UsersState.saveCustomerLoading() = SaveCustomerLoading;
  const factory UsersState.saveCustomerSuccess() = SaveCustomerSuccess;
  const factory UsersState.saveCustomerError({required String message}) =
      SaveCustomerError;

  // — Save Vendor (US5) —
  const factory UsersState.saveVendorLoading() = SaveVendorLoading;
  const factory UsersState.saveVendorSuccess() = SaveVendorSuccess;
  const factory UsersState.saveVendorError({required String message}) =
      SaveVendorError;

  // — Admin Detail —
  const factory UsersState.adminProfileLoading() = AdminProfileLoading;
  const factory UsersState.adminProfileSuccess(AdminDetailModel profile) =
      AdminProfileSuccess;
  const factory UsersState.adminProfileError({required String message}) =
      AdminProfileError;

  // — Save Admin —
  const factory UsersState.saveAdminLoading() = SaveAdminLoading;
  const factory UsersState.saveAdminSuccess() = SaveAdminSuccess;
  const factory UsersState.saveAdminError({required String message}) =
      SaveAdminError;
}
