import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

const String kLogoTag = "logo_tag";
const String kHomeSearchTag = "home_search_tag";
const String kAppDateFormat = "d/M/yyyy";
const String kApiDateFormat = "yyyy-MM-dd";

class AppImages {
  static const String wordmarkNavy = "assets/images/labees_wordmark_navy.png";
  static const String wordmarkWhite = "assets/images/labees_wordmark_white.png";
  static const String iconNavy = "assets/images/labees_icon_navy.png";
  static const String iconWhite = "assets/images/labees_icon_white.png";
  static const String backArrow = "assets/images/back_arrow.svg";
  static const String brandsIcon = "assets/images/brands_icon.svg";
  static const String brandsIconSolid = "assets/images/brands_icon_solid.svg";
  static const String qatarFlag = "assets/images/qatar_flag.png";
  static const String lottieFailed = "assets/lottie/failed.json";
  static const String lottieSuccess = "assets/lottie/success.json";
  static const String bannerBackground = "assets/images/banner_bg.png";
}

class SharedPrefKeys {
  static const String userToken = 'userToken';
  static const String easyLocalizationSavedLocale = 'locale';
  static const String userDataModel = 'userDataModel';
  // Push priming (Stage 2.3): how many times we've shown the OS permission
  // prompt. After 3 denials we stop prompting and fall back to the in-app banner.
  static const String pushPromptCount = 'pushPromptCount';
  static const String fashionAnalyticsEnabled = 'fashionAnalyticsEnabled';
  static const String pendingFashionInteractions = 'pendingFashionInteractions';
}

enum UserRole {
  admin("admin"),
  brandOwner("brand_owner"),
  member("member");

  final String value;
  const UserRole(this.value);

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return admin;
      case 'brand_owner':
        return brandOwner;
      case 'member':
        return member;
      default:
        return member;
    }
  }
}

enum Gender {
  male("male"),
  female("female");

  final String value;
  const Gender(this.value);

  static Gender fromString(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return male;
      case 'female':
        return female;
      default:
        return male;
    }
  }
}

enum OrderStatus {
  // `value` MUST match the backend wire value exactly (see
  // backend/src/shared/constants/orders.ts). Previously `outForDelivery` used
  // 'out for delivery' (spaces) while the API sends 'out_for_delivery'
  // (underscores) — that mismatch made fromString() fall back to `pending`,
  // which is why the customer's progress kept resetting to 20%.
  pending('pending', 20),
  preparing('preparing', 40),
  cancellationRequested('cancellation_requested', 40),
  outForDelivery('out_for_delivery', 70),
  delivered('delivered', 100),
  cancelled('cancelled', 0);

  final String value;
  final int percentage;

  const OrderStatus(this.value, this.percentage);

  /// Localization key for the short status label shown to the customer.
  String get labelKey {
    switch (this) {
      case OrderStatus.pending:
        return LocaleKeys.orders_status_pending;
      case OrderStatus.preparing:
        return LocaleKeys.orders_status_preparing;
      case OrderStatus.cancellationRequested:
        return LocaleKeys.orders_status_cancellationRequested;
      case OrderStatus.outForDelivery:
        return LocaleKeys.orders_status_outForDelivery;
      case OrderStatus.delivered:
        return LocaleKeys.orders_status_delivered;
      case OrderStatus.cancelled:
        return LocaleKeys.orders_status_cancelled;
    }
  }

  /// Localization key for the friendly subtitle explaining the status.
  String get subtitleKey {
    switch (this) {
      case OrderStatus.pending:
        return LocaleKeys.orders_statusSubtitle_pending;
      case OrderStatus.preparing:
        return LocaleKeys.orders_statusSubtitle_preparing;
      case OrderStatus.cancellationRequested:
        return LocaleKeys.orders_statusSubtitle_cancellationRequested;
      case OrderStatus.outForDelivery:
        return LocaleKeys.orders_statusSubtitle_outForDelivery;
      case OrderStatus.delivered:
        return LocaleKeys.orders_statusSubtitle_delivered;
      case OrderStatus.cancelled:
        return LocaleKeys.orders_statusSubtitle_cancelled;
    }
  }

  /// Parse the backend wire value into an [OrderStatus].
  ///
  /// Accepts the canonical underscore form and tolerates legacy spaced/hyphen
  /// variants. Returns `null` for unknown values instead of masking them as
  /// `pending` (callers decide the fallback).
  static OrderStatus? fromString(String? status) {
    if (status == null) return null;
    final normalized = status.toLowerCase().trim().replaceAll(
      RegExp(r'[\s-]+'),
      '_',
    );
    for (final s in OrderStatus.values) {
      if (s.value == normalized) return s;
    }
    return null;
  }
}

enum CancelOrderReasons {
  @JsonValue('changed_mind')
  changedMind,
  @JsonValue('ordered_by_mistake')
  orderedByMistake,
  @JsonValue('found_better_price')
  foundBetterPrice,
  @JsonValue('delivery_too_slow')
  deliveryTooSlow,
  @JsonValue('other')
  other,
}

enum WrongItemResolution {
  @JsonValue('exchange')
  exchange,
  @JsonValue('refund')
  refund,
}

enum NotificationTargetType {
  @JsonValue('brand')
  brand,
  @JsonValue('product')
  product,
  @JsonValue('order')
  order,
  @JsonValue('none')
  none,
}
