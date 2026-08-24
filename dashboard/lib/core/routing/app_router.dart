import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/di/dependency_injection.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/shared_pref_helper.dart';
import 'package:labees_dashboard/features/admin/presentation/cubits/admin_dashboard_cubit.dart';
import 'package:labees_dashboard/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:labees_dashboard/features/returns/presentation/cubits/returns_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/settings/presentation/cubits/settings_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/products/presentation/screens/add_edit_product_screen.dart';
import 'package:labees_dashboard/features/products/presentation/screens/manage_products_screen.dart';
import 'package:labees_dashboard/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:labees_dashboard/features/returns/presentation/screens/process_returns_screen.dart';
import 'package:labees_dashboard/features/returns/presentation/screens/vendor_returns_screen.dart';
import 'package:labees_dashboard/features/reviews/presentation/screens/product_review_detail_screen.dart';
import 'package:labees_dashboard/features/reviews/presentation/screens/products_reviews_screen.dart';
import 'package:labees_dashboard/features/settings/presentation/screens/admin_system_settings_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/payment_information_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/edit_store_profile_screen.dart';
import 'package:labees_dashboard/features/store/presentation/screens/store_profile_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/add_new_user_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/customer_details_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/admin_details_screen.dart';
import 'package:labees_dashboard/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:labees_dashboard/features/admin/presentation/screens/storefront_studio_screen.dart';
import 'package:labees_dashboard/features/orders/presentation/screens/admin_orders_management_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/users_management_screen.dart';
import 'package:labees_dashboard/features/users/presentation/screens/vendor_details_screen.dart';
import 'package:labees_dashboard/features/admin/presentation/widgets/admin_dashboard_shell.dart';
import 'package:labees_dashboard/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/create_account_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/new_password_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';
import 'package:labees_dashboard/features/vendor/presentation/screens/vendor_dashboard_screen.dart';
import 'package:labees_dashboard/features/vendor/presentation/screens/vendor_learning_center_screen.dart';
import 'package:labees_dashboard/features/orders/presentation/screens/order_details_screen.dart';
import 'package:labees_dashboard/features/orders/presentation/screens/vendor_orders_screen.dart';
import 'package:labees_dashboard/features/categories/presentation/screens/categories_management_screen.dart';
import 'package:labees_dashboard/features/banners/presentation/screens/banners_management_screen.dart';
import 'package:labees_dashboard/features/home_sections/presentation/screens/home_sections_management_screen.dart';
import 'package:labees_dashboard/features/notifications/presentation/screens/push_composer_screen.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_model.dart';
import 'package:labees_dashboard/features/coupons/presentation/screens/coupons_list_screen.dart';
import 'package:labees_dashboard/features/coupons/presentation/screens/coupon_form_screen.dart';
import 'package:labees_dashboard/features/labels/presentation/screens/labels_screen.dart';
import 'package:labees_dashboard/features/vendor/presentation/widgets/vendor_dashboard_shell.dart';
import 'package:labees_dashboard/features/support/presentation/screens/support_inbox_screen.dart';
import 'package:labees_dashboard/features/settlements/presentation/screens/settlements_screen.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/vendor_invitation_screen.dart';
import 'package:labees_dashboard/features/vendor_invitations/presentation/vendor_invitations_cubit.dart';
import 'package:labees_dashboard/features/vendor_invitations/presentation/vendor_invitations_screen.dart';

/// Auth-guard: redirects unauthenticated users to /login.
/// Runs before any shell builder, so no dashboard UI renders without a token.
Future<String?> _authRedirect(_, GoRouterState state) async {
  final token = await SharedPrefHelper.getSecuredString(
    SharedPrefKeys.userToken,
  );
  final isOnAuth =
      state.matchedLocation.startsWith(LoginScreen.routePath) ||
      state.matchedLocation.startsWith(CreateAccountScreen.routePath) ||
      state.matchedLocation.startsWith(ResetPasswordScreen.routePath) ||
      state.matchedLocation.startsWith(OtpVerificationScreen.routePath) ||
      state.matchedLocation.startsWith(NewPasswordScreen.routePath) ||
      state.matchedLocation.startsWith(VendorInvitationScreen.routePath);
  if (token.isEmpty && !isOnAuth) return LoginScreen.routePath;

  // On web reload / deep-link into a vendor route, the login flow that primes
  // the brand cache is skipped, so BrandService.brandId is null and every
  // brand-scoped screen (products collections, orders, reviews, returns, store)
  // breaks. Re-prime it here before the route builds; init() no-ops when the
  // cache is already warm, so normal navigation pays nothing.
  if (token.isNotEmpty && state.matchedLocation.startsWith('/vendor')) {
    // Do not block navigation on a network request. Each vendor screen owns a
    // visible retryable load, while this simply warms the shared cache.
    unawaited(getIt<BrandService>().init());
  }
  return null;
}

const String adminEditProfilePath = '/admin/edit-profile';
const String adminReturnsPath = '/admin/returns';
const String adminEditProductPath = '/admin/edit-product';
const String adminAddProductPath = '/admin/add-product';
const String adminEditVendorStorePath = '/admin/edit-vendor-store';
const String adminOrderDetailsPath = '/admin/orders/details';

final GoRouter appRouter = GoRouter(
  initialLocation: LoginScreen.routePath,
  redirect: _authRedirect,
  routes: [
    GoRoute(
      path: VendorInvitationScreen.routePath,
      builder: (context, state) => VendorInvitationScreen(
        token: state.uri.queryParameters['token'] ?? '',
      ),
    ),
    // -------------------------------------------------------------------------
    // Auth shell — all /login/* sub-routes share one AuthCubit (§VII-4)
    // -------------------------------------------------------------------------
    ShellRoute(
      builder: (context, state, child) =>
          BlocProvider(create: (_) => getIt<AuthCubit>(), child: child),
      routes: [
        GoRoute(
          path: LoginScreen.routePath,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: CreateAccountScreen.routePath,
          builder: (context, state) => const CreateAccountScreen(),
        ),

        // Navigation rule: use context.push() for these routes to preserve
        // the back-stack so the back button returns to the originating screen
        // (FR-014).
        GoRoute(
          path: ResetPasswordScreen.routePath,
          builder: (context, state) => const ResetPasswordScreen(),
        ),
        GoRoute(
          path: OtpVerificationScreen.routePath,
          builder: (context, state) {
            final origin = state.extra as OtpOrigin;
            return OtpVerificationScreen(origin: origin);
          },
        ),
        GoRoute(
          path: NewPasswordScreen.routePath,
          builder: (context, state) => const NewPasswordScreen(),
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // Admin shell — persistent AdminSidebar for all /admin/* routes
    // -------------------------------------------------------------------------
    ShellRoute(
      builder: (context, state, child) => BlocProvider.value(
        value: getIt<ProfileCubit>(),
        child: AdminDashboardShell(
          activeRoute: state.matchedLocation,
          child: child,
        ),
      ),
      routes: [
        GoRoute(
          path: AdminDashboardScreen.routePath,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<AdminDashboardCubit>(),
            child: const AdminDashboardScreen(),
          ),
        ),
        GoRoute(
          path: UsersManagementScreen.routePath,
          // BlocProvider.value — UsersCubit is a lazySingleton; must not close on route pop
          builder: (context, state) => BlocProvider.value(
            value: getIt<UsersCubit>(),
            child: const UsersManagementScreen(),
          ),
        ),
        GoRoute(
          path: VendorInvitationsScreen.routePath,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<VendorInvitationsCubit>(),
            child: const VendorInvitationsScreen(),
          ),
        ),
        GoRoute(
          path: VendorDetailsScreen.routePath,
          builder: (context, state) => BlocProvider.value(
            value: getIt<UsersCubit>(),
            child: VendorDetailsScreen(brandOwnerId: state.extra as String),
          ),
        ),
        GoRoute(
          path: CustomerDetailsScreen.routePath,
          builder: (context, state) => BlocProvider.value(
            value: getIt<UsersCubit>(),
            child: CustomerDetailsScreen(customerId: state.extra as String),
          ),
        ),
        GoRoute(
          path: AdminDetailsScreen.routePath,
          builder: (context, state) => BlocProvider.value(
            value: getIt<UsersCubit>(),
            child: AdminDetailsScreen(userId: state.extra as String),
          ),
        ),
        GoRoute(
          path: AddNewUserScreen.routePath,
          builder: (context, state) => BlocProvider.value(
            value: getIt<UsersCubit>(),
            child: const AddNewUserScreen(),
          ),
        ),
        GoRoute(
          path: AdminSystemSettingsScreen.routePath,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<SettingsCubit>(),
            child: const AdminSystemSettingsScreen(),
          ),
        ),
        GoRoute(
          path: BannersManagementScreen.routePath,
          builder: (context, state) => const BannersManagementScreen(),
        ),
        GoRoute(
          path: StorefrontStudioScreen.routePath,
          builder: (context, state) => const StorefrontStudioScreen(),
        ),
        GoRoute(
          path: HomeSectionsManagementScreen.routePath,
          builder: (context, state) => const HomeSectionsManagementScreen(),
        ),
        GoRoute(
          path: PushComposerScreen.routePath,
          builder: (context, state) => const PushComposerScreen(),
        ),
        GoRoute(
          path: SupportInboxScreen.routePath,
          builder: (context, state) => const SupportInboxScreen(),
        ),
        GoRoute(
          path: SettlementsScreen.routePath,
          builder: (context, state) => const SettlementsScreen(),
        ),
        GoRoute(
          path: adminEditProfilePath,
          // ProfileCubit is provided by the admin shell BlocProvider.value.
          builder: (context, state) => const EditProfileScreen(),
        ),
        GoRoute(
          path: adminReturnsPath,
          // BlocProvider.value — ReturnsCubit is a lazySingleton; must not close on route pop
          builder: (context, state) => BlocProvider.value(
            value: getIt<ReturnsCubit>(),
            child: const ProcessReturnsScreen(),
          ),
        ),
        GoRoute(
          path: AdminOrdersManagementScreen.routePath,
          // BlocProvider.value — OrdersCubit is a lazySingleton; must not close on route pop
          builder: (context, state) => BlocProvider.value(
            value: getIt<OrdersCubit>(),
            child: const AdminOrdersManagementScreen(),
          ),
        ),
        GoRoute(
          path: adminOrderDetailsPath,
          builder: (context, state) => BlocProvider.value(
            value: getIt<OrdersCubit>(),
            child: OrderDetailsScreen(orderId: state.extra as String?),
          ),
        ),
        GoRoute(
          path: adminEditProductPath,
          builder: (context, state) {
            final args = state.extra as Map<String, String?>?;
            return AddEditProductScreen(
              productId: args?['productId'],
              managedBrandId: args?['brandId'],
            );
          },
        ),
        GoRoute(
          path: adminAddProductPath,
          builder: (context, state) =>
              AddEditProductScreen(managedBrandId: state.extra as String?),
        ),
        GoRoute(
          path: adminEditVendorStorePath,
          builder: (context, state) =>
              EditStoreProfileScreen(managedBrandId: state.extra as String?),
        ),
        GoRoute(
          path: CategoriesManagementScreen.routePath,
          builder: (context, state) => const CategoriesManagementScreen(),
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // Vendor shell — persistent VendorSidebar for all /vendor/* routes
    // -------------------------------------------------------------------------
    ShellRoute(
      builder: (context, state, child) => BlocProvider.value(
        value: getIt<ProfileCubit>(),
        child: VendorDashboardShell(
          activeRoute: state.matchedLocation,
          child: child,
        ),
      ),
      routes: [
        GoRoute(
          path: VendorDashboardScreen.routePath,
          builder: (context, state) => const VendorDashboardScreen(),
        ),
        GoRoute(
          path: VendorLearningCenterScreen.routePath,
          builder: (context, state) => const VendorLearningCenterScreen(),
        ),
        GoRoute(
          path: VendorOrdersScreen.routePath,
          // BlocProvider.value — OrdersCubit is a lazySingleton; must not close on route pop
          builder: (context, state) => BlocProvider.value(
            value: getIt<OrdersCubit>(),
            child: const VendorOrdersScreen(),
          ),
        ),
        GoRoute(
          path: OrderDetailsScreen.routePath,
          // BlocProvider.value — OrdersCubit is a lazySingleton; must not close on route pop
          builder: (context, state) => BlocProvider.value(
            value: getIt<OrdersCubit>(),
            child: OrderDetailsScreen(
              orderId: state.extra as String?,
              isVendorOrder: true,
            ),
          ),
        ),
        GoRoute(
          path: ManageProductsScreen.routePath,
          builder: (context, state) => const ManageProductsScreen(),
        ),
        GoRoute(
          path: CouponsListScreen.routePath,
          builder: (context, state) => const CouponsListScreen(),
        ),
        GoRoute(
          path: CouponFormScreen.routePath,
          builder: (context, state) =>
              CouponFormScreen(existing: state.extra as CouponModel?),
        ),
        GoRoute(
          path: LabelsScreen.routePath,
          builder: (context, state) => const LabelsScreen(),
        ),
        GoRoute(
          path: AddEditProductScreen.routePath,
          builder: (context, state) => const AddEditProductScreen(),
        ),
        GoRoute(
          // productId lives in the URL path (not `extra`) so it survives a
          // browser refresh — otherwise reloading the edit page dropped the id
          // and fell back to the "add new product" form. Still accepts `extra`
          // for older in-app navigations that pass it that way.
          path: '${AddEditProductScreen.editRoutePath}/:productId',
          builder: (context, state) => AddEditProductScreen(
            productId:
                state.pathParameters['productId'] ?? state.extra as String?,
          ),
        ),
        GoRoute(
          path: ProductsReviewsScreen.routePath,
          builder: (context, state) => const ProductsReviewsScreen(),
        ),
        GoRoute(
          path: ProductReviewDetailScreen.routePath,
          builder: (context, state) =>
              ProductReviewDetailScreen(productId: state.extra as String?),
        ),
        GoRoute(
          path: EditProfileScreen.routePath,
          // ProfileCubit is provided by the vendor shell BlocProvider.value.
          builder: (context, state) => const EditProfileScreen(),
        ),
        GoRoute(
          path: VendorReturnsScreen.routePath,
          // BlocProvider.value — ReturnsCubit is a lazySingleton; must not close on route pop
          builder: (context, state) => BlocProvider.value(
            value: getIt<ReturnsCubit>(),
            child: const VendorReturnsScreen(),
          ),
        ),
        GoRoute(
          path: EditStoreProfileScreen.routePath,
          builder: (context, state) => const EditStoreProfileScreen(),
        ),
        GoRoute(
          path: StoreProfileScreen.routePath,
          builder: (context, state) => const StoreProfileScreen(),
        ),
        GoRoute(
          path: PaymentInformationScreen.routePath,
          builder: (context, state) => const PaymentInformationScreen(),
        ),
      ],
    ),
  ],
);
