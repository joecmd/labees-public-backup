import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/routing/transition_builders.dart';
import 'package:labees/core/screens/bottom_navigation_bar_screen.dart';
import 'package:labees/features/addresses/presentation/screens/location_picker_screen.dart';
import 'package:labees/features/addresses/presentation/screens/saved_addresses_screen.dart';
import 'package:labees/features/brands/presentation/screen/brand_profile_screen.dart';
import 'package:labees/features/brands/presentation/screen/brands_screen.dart';
import 'package:labees/features/cart/data/models/cart_brand_group_model.dart';
import 'package:labees/features/cart/presentation/screens/cart_screen.dart';
import 'package:labees/features/discover/presentation/screens/discover_feed_screen.dart';
import 'package:labees/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:labees/features/favorite/presentation/screens/favorite_screen.dart';
import 'package:labees/features/forget_password/presentation/screens/forget_password_code_screen.dart';
import 'package:labees/features/forget_password/presentation/screens/forget_password_screen.dart';
import 'package:labees/features/home/presentation/screens/home_search_screen.dart';
import 'package:labees/features/home/presentation/screens/sub_category_grid_screen.dart';
import 'package:labees/features/home/presentation/screens/category_products_screen.dart';
import 'package:labees/features/login/presentation/screens/login_screen.dart';
import 'package:labees/features/help_center/presentation/screens/cancel_order_screen.dart';
import 'package:labees/features/help_center/presentation/screens/contact_support_screen.dart';
import 'package:labees/features/help_center/presentation/screens/damaged_item_screen.dart';
import 'package:labees/features/help_center/presentation/screens/faq_screen.dart';
import 'package:labees/features/help_center/presentation/screens/help_center_screen.dart';
import 'package:labees/features/help_center/presentation/screens/item_missing_screen.dart';
import 'package:labees/features/help_center/presentation/screens/order_issues_screen.dart';
import 'package:labees/features/help_center/presentation/screens/order_late_screen.dart';
import 'package:labees/features/help_center/presentation/screens/wrong_item_received_screen.dart';
import 'package:labees/features/help_center/presentation/screens/support_tickets_screen.dart';
import 'package:labees/features/help_center/presentation/screens/support_ticket_detail_screen.dart';
import 'package:labees/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:labees/features/notifications/presentation/screens/notifications_settings_screen.dart';
import 'package:labees/features/orders/data/models/order_details_model.dart';
import 'package:labees/features/orders/presentation/screens/my_orders_screen.dart';
import 'package:labees/features/orders/presentation/screens/order_details_screen.dart';
import 'package:labees/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/presentation/screens/product_screen.dart';
import 'package:labees/features/reviews/presentation/screens/my_reviews_screen.dart';
import 'package:labees/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:labees/features/profile/presentation/screens/profile_screen.dart';
import 'package:labees/features/profile/presentation/screens/select_language_screen.dart';
import 'package:labees/features/signup/presentation/screens/signup_screen.dart';
import 'package:labees/features/home/presentation/screens/home_screen.dart';
import 'package:labees/features/splash/presentation/splash_screen.dart';

part 'app_router.gr.dart';

final appRouter = AppRouter();

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> routes = [
    AutoRoute(path: SplashScreen.path, page: SplashRoute.page, initial: true),
    CustomRoute(
      path: SignupScreen.path,
      page: SignupRoute.page,
      transitionsBuilder: TransitionBuilders.fadeTransitionBuilder,
      duration: Duration(milliseconds: 1000),
    ),
    CustomRoute(
      path: LoginScreen.path,
      page: LoginRoute.page,
      transitionsBuilder: TransitionBuilders.fadeTransitionBuilder,
      duration: Duration(milliseconds: 1000),
    ),
    CustomRoute(
      path: ForgetPasswordScreen.path,
      page: ForgetPasswordRoute.page,
      transitionsBuilder: TransitionBuilders.fadeTransitionBuilder,
      duration: Duration(milliseconds: 1000),
    ),
    AutoRoute(
      path: ForgetPasswordCodeScreen.path,
      page: ForgetPasswordCodeRoute.page,
    ),
    AutoRoute(
      path: BottomNavigationBarScreen.path,
      page: BottomNavigationBarRoute.page,
      children: [
        AutoRoute(path: HomeScreen.path, page: HomeRoute.page),
        AutoRoute(path: BrandsScreen.path, page: BrandsRoute.page),
        AutoRoute(path: ProfileScreen.path, page: ProfileRoute.page),
        AutoRoute(path: FavoriteScreen.path, page: FavoriteRoute.page),
      ],
    ),
    AutoRoute(path: ProductScreen.path, page: ProductRoute.page),
    AutoRoute(path: BrandProfileScreen.path, page: BrandProfileRoute.page),
    AutoRoute(path: EditProfileScreen.path, page: EditProfileRoute.page),
    AutoRoute(path: SelectLanguageScreen.path, page: SelectLanguageRoute.page),
    CustomRoute(
      path: HomeSearchScreen.path,
      page: HomeSearchRoute.page,
      transitionsBuilder: TransitionBuilders.fadeTransitionBuilder,
      duration: Duration(milliseconds: 1000),
    ),
    AutoRoute(path: DiscoverFeedScreen.path, page: DiscoverFeedRoute.page),
    AutoRoute(
      path: SubCategoryGridScreen.path,
      page: SubCategoryGridRoute.page,
    ),
    AutoRoute(
      path: CategoryProductsScreen.path,
      page: CategoryProductsRoute.page,
    ),
    AutoRoute(path: CartScreen.path, page: CartRoute.page),
    AutoRoute(path: CheckoutScreen.path, page: CheckoutRoute.page),
    AutoRoute(path: MyOrdersScreen.path, page: MyOrdersRoute.page),
    AutoRoute(path: OrderDetailsScreen.path, page: OrderDetailsRoute.page),
    AutoRoute(path: OrderTrackingScreen.path, page: OrderTrackingRoute.page),
    AutoRoute(path: NotificationsScreen.path, page: NotificationsRoute.page),
    AutoRoute(
      path: NotificationsSettingsScreen.path,
      page: NotificationsSettingsRoute.page,
    ),
    AutoRoute(path: HelpCenterScreen.path, page: HelpCenterRoute.page),
    AutoRoute(path: FaqScreen.path, page: FaqRoute.page),
    AutoRoute(path: ContactSupportScreen.path, page: ContactSupportRoute.page),
    AutoRoute(path: SupportTicketsScreen.path, page: SupportTicketsRoute.page),
    AutoRoute(
      path: '/support-tickets/:ticketId',
      page: SupportTicketDetailRoute.page,
    ),
    AutoRoute(path: OrderIssuesScreen.path, page: OrderIssuesRoute.page),
    AutoRoute(path: ItemMissingScreen.path, page: ItemMissingRoute.page),
    AutoRoute(
      path: WrongItemReceivedScreen.path,
      page: WrongItemReceivedRoute.page,
    ),
    AutoRoute(path: CancelOrderScreen.path, page: CancelOrderRoute.page),
    AutoRoute(path: OrderLateScreen.path, page: OrderLateRoute.page),
    AutoRoute(path: DamagedItemScreen.path, page: DamagedItemRoute.page),
    AutoRoute(path: LocationPickerScreen.path, page: LocationPickerRoute.page),
    AutoRoute(path: SavedAddressesScreen.path, page: SavedAddressesRoute.page),
    AutoRoute(path: MyReviewsScreen.path, page: MyReviewsRoute.page),
  ];
}
