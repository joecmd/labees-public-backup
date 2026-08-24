// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [BottomNavigationBarScreen]
class BottomNavigationBarRoute extends PageRouteInfo<void> {
  const BottomNavigationBarRoute({List<PageRouteInfo>? children})
    : super(BottomNavigationBarRoute.name, initialChildren: children);

  static const String name = 'BottomNavigationBarRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const BottomNavigationBarScreen();
    },
  );
}

/// generated route for
/// [BrandProfileScreen]
class BrandProfileRoute extends PageRouteInfo<BrandProfileRouteArgs> {
  BrandProfileRoute({
    Key? key,
    required BrandModel brand,
    List<PageRouteInfo>? children,
  }) : super(
         BrandProfileRoute.name,
         args: BrandProfileRouteArgs(key: key, brand: brand),
         initialChildren: children,
       );

  static const String name = 'BrandProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<BrandProfileRouteArgs>();
      return WrappedRoute(
        child: BrandProfileScreen(key: args.key, brand: args.brand),
      );
    },
  );
}

class BrandProfileRouteArgs {
  const BrandProfileRouteArgs({this.key, required this.brand});

  final Key? key;

  final BrandModel brand;

  @override
  String toString() {
    return 'BrandProfileRouteArgs{key: $key, brand: $brand}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BrandProfileRouteArgs) return false;
    return key == other.key && brand == other.brand;
  }

  @override
  int get hashCode => key.hashCode ^ brand.hashCode;
}

/// generated route for
/// [BrandsScreen]
class BrandsRoute extends PageRouteInfo<void> {
  const BrandsRoute({List<PageRouteInfo>? children})
    : super(BrandsRoute.name, initialChildren: children);

  static const String name = 'BrandsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const BrandsScreen());
    },
  );
}

/// generated route for
/// [CancelOrderScreen]
class CancelOrderRoute extends PageRouteInfo<void> {
  const CancelOrderRoute({List<PageRouteInfo>? children})
    : super(CancelOrderRoute.name, initialChildren: children);

  static const String name = 'CancelOrderRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const CancelOrderScreen());
    },
  );
}

/// generated route for
/// [CartScreen]
class CartRoute extends PageRouteInfo<void> {
  const CartRoute({List<PageRouteInfo>? children})
    : super(CartRoute.name, initialChildren: children);

  static const String name = 'CartRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const CartScreen());
    },
  );
}

/// generated route for
/// [CategoryProductsScreen]
class CategoryProductsRoute extends PageRouteInfo<CategoryProductsRouteArgs> {
  CategoryProductsRoute({
    Key? key,
    required String title,
    String? searchQuery,
    String? parentCategoryId,
    String? subCategoryId,
    List<PageRouteInfo>? children,
  }) : super(
         CategoryProductsRoute.name,
         args: CategoryProductsRouteArgs(
           key: key,
           title: title,
           searchQuery: searchQuery,
           parentCategoryId: parentCategoryId,
           subCategoryId: subCategoryId,
         ),
         initialChildren: children,
       );

  static const String name = 'CategoryProductsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CategoryProductsRouteArgs>();
      return WrappedRoute(
        child: CategoryProductsScreen(
          key: args.key,
          title: args.title,
          searchQuery: args.searchQuery,
          parentCategoryId: args.parentCategoryId,
          subCategoryId: args.subCategoryId,
        ),
      );
    },
  );
}

class CategoryProductsRouteArgs {
  const CategoryProductsRouteArgs({
    this.key,
    required this.title,
    this.searchQuery,
    this.parentCategoryId,
    this.subCategoryId,
  });

  final Key? key;

  final String title;

  final String? searchQuery;

  final String? parentCategoryId;

  final String? subCategoryId;

  @override
  String toString() {
    return 'CategoryProductsRouteArgs{key: $key, title: $title, searchQuery: $searchQuery, parentCategoryId: $parentCategoryId, subCategoryId: $subCategoryId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CategoryProductsRouteArgs) return false;
    return key == other.key &&
        title == other.title &&
        searchQuery == other.searchQuery &&
        parentCategoryId == other.parentCategoryId &&
        subCategoryId == other.subCategoryId;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      title.hashCode ^
      searchQuery.hashCode ^
      parentCategoryId.hashCode ^
      subCategoryId.hashCode;
}

/// generated route for
/// [CheckoutScreen]
class CheckoutRoute extends PageRouteInfo<CheckoutRouteArgs> {
  CheckoutRoute({
    Key? key,
    required CartBrandGroupModel brandGroup,
    List<PageRouteInfo>? children,
  }) : super(
         CheckoutRoute.name,
         args: CheckoutRouteArgs(key: key, brandGroup: brandGroup),
         initialChildren: children,
       );

  static const String name = 'CheckoutRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CheckoutRouteArgs>();
      return WrappedRoute(
        child: CheckoutScreen(key: args.key, brandGroup: args.brandGroup),
      );
    },
  );
}

class CheckoutRouteArgs {
  const CheckoutRouteArgs({this.key, required this.brandGroup});

  final Key? key;

  final CartBrandGroupModel brandGroup;

  @override
  String toString() {
    return 'CheckoutRouteArgs{key: $key, brandGroup: $brandGroup}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CheckoutRouteArgs) return false;
    return key == other.key && brandGroup == other.brandGroup;
  }

  @override
  int get hashCode => key.hashCode ^ brandGroup.hashCode;
}

/// generated route for
/// [ContactSupportScreen]
class ContactSupportRoute extends PageRouteInfo<void> {
  const ContactSupportRoute({List<PageRouteInfo>? children})
    : super(ContactSupportRoute.name, initialChildren: children);

  static const String name = 'ContactSupportRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ContactSupportScreen());
    },
  );
}

/// generated route for
/// [DamagedItemScreen]
class DamagedItemRoute extends PageRouteInfo<void> {
  const DamagedItemRoute({List<PageRouteInfo>? children})
    : super(DamagedItemRoute.name, initialChildren: children);

  static const String name = 'DamagedItemRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const DamagedItemScreen());
    },
  );
}

/// generated route for
/// [DiscoverFeedScreen]
class DiscoverFeedRoute extends PageRouteInfo<void> {
  const DiscoverFeedRoute({List<PageRouteInfo>? children})
    : super(DiscoverFeedRoute.name, initialChildren: children);

  static const String name = 'DiscoverFeedRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const DiscoverFeedScreen());
    },
  );
}

/// generated route for
/// [EditProfileScreen]
class EditProfileRoute extends PageRouteInfo<void> {
  const EditProfileRoute({List<PageRouteInfo>? children})
    : super(EditProfileRoute.name, initialChildren: children);

  static const String name = 'EditProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const EditProfileScreen());
    },
  );
}

/// generated route for
/// [FaqScreen]
class FaqRoute extends PageRouteInfo<void> {
  const FaqRoute({List<PageRouteInfo>? children})
    : super(FaqRoute.name, initialChildren: children);

  static const String name = 'FaqRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const FaqScreen();
    },
  );
}

/// generated route for
/// [FavoriteScreen]
class FavoriteRoute extends PageRouteInfo<void> {
  const FavoriteRoute({List<PageRouteInfo>? children})
    : super(FavoriteRoute.name, initialChildren: children);

  static const String name = 'FavoriteRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const FavoriteScreen());
    },
  );
}

/// generated route for
/// [ForgetPasswordCodeScreen]
class ForgetPasswordCodeRoute
    extends PageRouteInfo<ForgetPasswordCodeRouteArgs> {
  ForgetPasswordCodeRoute({
    Key? key,
    required String phoneNumber,
    List<PageRouteInfo>? children,
  }) : super(
         ForgetPasswordCodeRoute.name,
         args: ForgetPasswordCodeRouteArgs(key: key, phoneNumber: phoneNumber),
         initialChildren: children,
       );

  static const String name = 'ForgetPasswordCodeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ForgetPasswordCodeRouteArgs>();
      return WrappedRoute(
        child: ForgetPasswordCodeScreen(
          key: args.key,
          phoneNumber: args.phoneNumber,
        ),
      );
    },
  );
}

class ForgetPasswordCodeRouteArgs {
  const ForgetPasswordCodeRouteArgs({this.key, required this.phoneNumber});

  final Key? key;

  final String phoneNumber;

  @override
  String toString() {
    return 'ForgetPasswordCodeRouteArgs{key: $key, phoneNumber: $phoneNumber}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ForgetPasswordCodeRouteArgs) return false;
    return key == other.key && phoneNumber == other.phoneNumber;
  }

  @override
  int get hashCode => key.hashCode ^ phoneNumber.hashCode;
}

/// generated route for
/// [ForgetPasswordScreen]
class ForgetPasswordRoute extends PageRouteInfo<void> {
  const ForgetPasswordRoute({List<PageRouteInfo>? children})
    : super(ForgetPasswordRoute.name, initialChildren: children);

  static const String name = 'ForgetPasswordRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ForgetPasswordScreen());
    },
  );
}

/// generated route for
/// [HelpCenterScreen]
class HelpCenterRoute extends PageRouteInfo<void> {
  const HelpCenterRoute({List<PageRouteInfo>? children})
    : super(HelpCenterRoute.name, initialChildren: children);

  static const String name = 'HelpCenterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HelpCenterScreen();
    },
  );
}

/// generated route for
/// [HomeScreen]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const HomeScreen());
    },
  );
}

/// generated route for
/// [HomeSearchScreen]
class HomeSearchRoute extends PageRouteInfo<void> {
  const HomeSearchRoute({List<PageRouteInfo>? children})
    : super(HomeSearchRoute.name, initialChildren: children);

  static const String name = 'HomeSearchRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const HomeSearchScreen());
    },
  );
}

/// generated route for
/// [ItemMissingScreen]
class ItemMissingRoute extends PageRouteInfo<void> {
  const ItemMissingRoute({List<PageRouteInfo>? children})
    : super(ItemMissingRoute.name, initialChildren: children);

  static const String name = 'ItemMissingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ItemMissingScreen());
    },
  );
}

/// generated route for
/// [LocationPickerScreen]
class LocationPickerRoute extends PageRouteInfo<LocationPickerRouteArgs> {
  LocationPickerRoute({
    Key? key,
    double? initialLat,
    double? initialLng,
    List<PageRouteInfo>? children,
  }) : super(
         LocationPickerRoute.name,
         args: LocationPickerRouteArgs(
           key: key,
           initialLat: initialLat,
           initialLng: initialLng,
         ),
         initialChildren: children,
       );

  static const String name = 'LocationPickerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<LocationPickerRouteArgs>(
        orElse: () => const LocationPickerRouteArgs(),
      );
      return LocationPickerScreen(
        key: args.key,
        initialLat: args.initialLat,
        initialLng: args.initialLng,
      );
    },
  );
}

class LocationPickerRouteArgs {
  const LocationPickerRouteArgs({this.key, this.initialLat, this.initialLng});

  final Key? key;

  final double? initialLat;

  final double? initialLng;

  @override
  String toString() {
    return 'LocationPickerRouteArgs{key: $key, initialLat: $initialLat, initialLng: $initialLng}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LocationPickerRouteArgs) return false;
    return key == other.key &&
        initialLat == other.initialLat &&
        initialLng == other.initialLng;
  }

  @override
  int get hashCode => key.hashCode ^ initialLat.hashCode ^ initialLng.hashCode;
}

/// generated route for
/// [LoginScreen]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const LoginScreen());
    },
  );
}

/// generated route for
/// [MyOrdersScreen]
class MyOrdersRoute extends PageRouteInfo<void> {
  const MyOrdersRoute({List<PageRouteInfo>? children})
    : super(MyOrdersRoute.name, initialChildren: children);

  static const String name = 'MyOrdersRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const MyOrdersScreen());
    },
  );
}

/// generated route for
/// [MyReviewsScreen]
class MyReviewsRoute extends PageRouteInfo<void> {
  const MyReviewsRoute({List<PageRouteInfo>? children})
    : super(MyReviewsRoute.name, initialChildren: children);

  static const String name = 'MyReviewsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MyReviewsScreen();
    },
  );
}

/// generated route for
/// [NotificationsScreen]
class NotificationsRoute extends PageRouteInfo<void> {
  const NotificationsRoute({List<PageRouteInfo>? children})
    : super(NotificationsRoute.name, initialChildren: children);

  static const String name = 'NotificationsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const NotificationsScreen());
    },
  );
}

/// generated route for
/// [NotificationsSettingsScreen]
class NotificationsSettingsRoute extends PageRouteInfo<void> {
  const NotificationsSettingsRoute({List<PageRouteInfo>? children})
    : super(NotificationsSettingsRoute.name, initialChildren: children);

  static const String name = 'NotificationsSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotificationsSettingsScreen();
    },
  );
}

/// generated route for
/// [OrderDetailsScreen]
class OrderDetailsRoute extends PageRouteInfo<OrderDetailsRouteArgs> {
  OrderDetailsRoute({
    Key? key,
    required String orderId,
    List<PageRouteInfo>? children,
  }) : super(
         OrderDetailsRoute.name,
         args: OrderDetailsRouteArgs(key: key, orderId: orderId),
         rawPathParams: {'orderId': orderId},
         initialChildren: children,
       );

  static const String name = 'OrderDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<OrderDetailsRouteArgs>(
        orElse: () =>
            OrderDetailsRouteArgs(orderId: pathParams.getString('orderId')),
      );
      return WrappedRoute(
        child: OrderDetailsScreen(key: args.key, orderId: args.orderId),
      );
    },
  );
}

class OrderDetailsRouteArgs {
  const OrderDetailsRouteArgs({this.key, required this.orderId});

  final Key? key;

  final String orderId;

  @override
  String toString() {
    return 'OrderDetailsRouteArgs{key: $key, orderId: $orderId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OrderDetailsRouteArgs) return false;
    return key == other.key && orderId == other.orderId;
  }

  @override
  int get hashCode => key.hashCode ^ orderId.hashCode;
}

/// generated route for
/// [OrderIssuesScreen]
class OrderIssuesRoute extends PageRouteInfo<void> {
  const OrderIssuesRoute({List<PageRouteInfo>? children})
    : super(OrderIssuesRoute.name, initialChildren: children);

  static const String name = 'OrderIssuesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const OrderIssuesScreen();
    },
  );
}

/// generated route for
/// [OrderLateScreen]
class OrderLateRoute extends PageRouteInfo<void> {
  const OrderLateRoute({List<PageRouteInfo>? children})
    : super(OrderLateRoute.name, initialChildren: children);

  static const String name = 'OrderLateRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const OrderLateScreen());
    },
  );
}

/// generated route for
/// [OrderTrackingScreen]
class OrderTrackingRoute extends PageRouteInfo<OrderTrackingRouteArgs> {
  OrderTrackingRoute({
    Key? key,
    required OrderDetailsModel order,
    List<PageRouteInfo>? children,
  }) : super(
         OrderTrackingRoute.name,
         args: OrderTrackingRouteArgs(key: key, order: order),
         initialChildren: children,
       );

  static const String name = 'OrderTrackingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OrderTrackingRouteArgs>();
      return OrderTrackingScreen(key: args.key, order: args.order);
    },
  );
}

class OrderTrackingRouteArgs {
  const OrderTrackingRouteArgs({this.key, required this.order});

  final Key? key;

  final OrderDetailsModel order;

  @override
  String toString() {
    return 'OrderTrackingRouteArgs{key: $key, order: $order}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OrderTrackingRouteArgs) return false;
    return key == other.key && order == other.order;
  }

  @override
  int get hashCode => key.hashCode ^ order.hashCode;
}

/// generated route for
/// [ProductScreen]
class ProductRoute extends PageRouteInfo<ProductRouteArgs> {
  ProductRoute({
    Key? key,
    required ProductEntity product,
    List<PageRouteInfo>? children,
  }) : super(
         ProductRoute.name,
         args: ProductRouteArgs(key: key, product: product),
         initialChildren: children,
       );

  static const String name = 'ProductRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ProductRouteArgs>();
      return WrappedRoute(
        child: ProductScreen(key: args.key, product: args.product),
      );
    },
  );
}

class ProductRouteArgs {
  const ProductRouteArgs({this.key, required this.product});

  final Key? key;

  final ProductEntity product;

  @override
  String toString() {
    return 'ProductRouteArgs{key: $key, product: $product}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProductRouteArgs) return false;
    return key == other.key && product == other.product;
  }

  @override
  int get hashCode => key.hashCode ^ product.hashCode;
}

/// generated route for
/// [ProfileScreen]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ProfileScreen());
    },
  );
}

/// generated route for
/// [SavedAddressesScreen]
class SavedAddressesRoute extends PageRouteInfo<void> {
  const SavedAddressesRoute({List<PageRouteInfo>? children})
    : super(SavedAddressesRoute.name, initialChildren: children);

  static const String name = 'SavedAddressesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const SavedAddressesScreen());
    },
  );
}

/// generated route for
/// [SelectLanguageScreen]
class SelectLanguageRoute extends PageRouteInfo<void> {
  const SelectLanguageRoute({List<PageRouteInfo>? children})
    : super(SelectLanguageRoute.name, initialChildren: children);

  static const String name = 'SelectLanguageRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const SelectLanguageScreen());
    },
  );
}

/// generated route for
/// [SignupScreen]
class SignupRoute extends PageRouteInfo<void> {
  const SignupRoute({List<PageRouteInfo>? children})
    : super(SignupRoute.name, initialChildren: children);

  static const String name = 'SignupRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const SignupScreen());
    },
  );
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SplashScreen();
    },
  );
}

/// generated route for
/// [SubCategoryGridScreen]
class SubCategoryGridRoute extends PageRouteInfo<SubCategoryGridRouteArgs> {
  SubCategoryGridRoute({
    Key? key,
    required CategoryModel parent,
    required List<CategoryModel> subCategories,
    List<PageRouteInfo>? children,
  }) : super(
         SubCategoryGridRoute.name,
         args: SubCategoryGridRouteArgs(
           key: key,
           parent: parent,
           subCategories: subCategories,
         ),
         initialChildren: children,
       );

  static const String name = 'SubCategoryGridRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SubCategoryGridRouteArgs>();
      return SubCategoryGridScreen(
        key: args.key,
        parent: args.parent,
        subCategories: args.subCategories,
      );
    },
  );
}

class SubCategoryGridRouteArgs {
  const SubCategoryGridRouteArgs({
    this.key,
    required this.parent,
    required this.subCategories,
  });

  final Key? key;

  final CategoryModel parent;

  final List<CategoryModel> subCategories;

  @override
  String toString() {
    return 'SubCategoryGridRouteArgs{key: $key, parent: $parent, subCategories: $subCategories}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SubCategoryGridRouteArgs) return false;
    return key == other.key &&
        parent == other.parent &&
        const ListEquality<CategoryModel>().equals(
          subCategories,
          other.subCategories,
        );
  }

  @override
  int get hashCode =>
      key.hashCode ^
      parent.hashCode ^
      const ListEquality<CategoryModel>().hash(subCategories);
}

/// generated route for
/// [SupportTicketDetailScreen]
class SupportTicketDetailRoute
    extends PageRouteInfo<SupportTicketDetailRouteArgs> {
  SupportTicketDetailRoute({
    Key? key,
    required String ticketId,
    List<PageRouteInfo>? children,
  }) : super(
         SupportTicketDetailRoute.name,
         args: SupportTicketDetailRouteArgs(key: key, ticketId: ticketId),
         initialChildren: children,
       );

  static const String name = 'SupportTicketDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SupportTicketDetailRouteArgs>();
      return WrappedRoute(
        child: SupportTicketDetailScreen(
          key: args.key,
          ticketId: args.ticketId,
        ),
      );
    },
  );
}

class SupportTicketDetailRouteArgs {
  const SupportTicketDetailRouteArgs({this.key, required this.ticketId});

  final Key? key;

  final String ticketId;

  @override
  String toString() {
    return 'SupportTicketDetailRouteArgs{key: $key, ticketId: $ticketId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SupportTicketDetailRouteArgs) return false;
    return key == other.key && ticketId == other.ticketId;
  }

  @override
  int get hashCode => key.hashCode ^ ticketId.hashCode;
}

/// generated route for
/// [SupportTicketsScreen]
class SupportTicketsRoute extends PageRouteInfo<void> {
  const SupportTicketsRoute({List<PageRouteInfo>? children})
    : super(SupportTicketsRoute.name, initialChildren: children);

  static const String name = 'SupportTicketsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const SupportTicketsScreen());
    },
  );
}

/// generated route for
/// [WrongItemReceivedScreen]
class WrongItemReceivedRoute extends PageRouteInfo<void> {
  const WrongItemReceivedRoute({List<PageRouteInfo>? children})
    : super(WrongItemReceivedRoute.name, initialChildren: children);

  static const String name = 'WrongItemReceivedRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const WrongItemReceivedScreen());
    },
  );
}
