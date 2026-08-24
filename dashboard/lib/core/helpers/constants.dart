import 'package:json_annotation/json_annotation.dart';

const String kLogoTag = "logo_tag";
const String kHomeSearchTag = "home_search_tag";
const String kAppDateFormat = "d/M/yyyy";
const String kApiDateFormat = "yyyy-MM-dd";

class AppImages {
  static const String wordmarkNavy = "assets/images/labees_wordmark_navy.png";
  static const String wordmarkWhite = "assets/images/labees_wordmark_white.png";
  static const String iconNavy = "assets/images/labees_icon_navy.png";
  static const String iconWhite = "assets/images/labees_icon_white.png";
  static const String qatarFlag = "assets/images/qatar_flag.png";
  static const String lottieFailed = "assets/lottie/failed.json";
  static const String lottieSuccess = "assets/lottie/success.json";
}

class SharedPrefKeys {
  static const String userToken = 'userToken';
  static const String easyLocalizationSavedLocale = 'locale';
}

enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('super_admin')
  superAdmin,
  @JsonValue('brand_owner')
  brandOwner,
  @JsonValue('brand_member')
  brandMember,
  @JsonValue('customer')
  customer,
}

enum Gender {
  @JsonValue('male')
  male,
  @JsonValue('female')
  female,
}

enum OrderStatus {
  @JsonValue('pending')
  pending(20),
  @JsonValue('preparing')
  preparing(40),
  @JsonValue('cancellation_requested')
  cancellationRequested(30),
  @JsonValue('out_for_delivery')
  outForDelivery(70),
  @JsonValue('delivered')
  delivered(100),
  @JsonValue('cancelled')
  cancelled(0);

  final int percentage;
  const OrderStatus(this.percentage);
}

/// Vendor commission tiers. `rate` is the whole-number percent the platform
/// takes on a delivered order's subtotal. Wire values match the backend
/// (`tier_0` … `tier_25`); `label` is what the admin picks in the dropdown.
enum CommissionPlan {
  @JsonValue('tier_0')
  tier0(0),
  @JsonValue('tier_10')
  tier10(10),
  @JsonValue('tier_15')
  tier15(15),
  @JsonValue('tier_20')
  tier20(20),
  @JsonValue('tier_25')
  tier25(25);

  final int rate;
  const CommissionPlan(this.rate);

  String get label => '$rate% commission';
}

enum SettlementStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('paid')
  paid,
}

enum DashboardPeriod {
  @JsonValue('daily')
  daily,
  @JsonValue('weekly')
  weekly,
  @JsonValue('monthly')
  monthly,
  @JsonValue('yearly')
  yearly,
}

enum IssueType {
  @JsonValue('missing_item')
  missingItem('missing_item'),
  @JsonValue('wrong_item')
  wrongItem('wrong_item'),
  @JsonValue('damaged_item')
  damagedItem('damaged_item'),
  @JsonValue('late_order')
  lateOrder('late_order');

  const IssueType(this.apiValue);

  /// Wire value for query params (mirrors the `@JsonValue` used for body/JSON).
  final String apiValue;
}

enum IssueStatus {
  @JsonValue('submitted')
  submitted('submitted'),
  @JsonValue('under_review')
  underReview('under_review'),
  @JsonValue('resolved')
  resolved('resolved'),
  @JsonValue('rejected')
  rejected('rejected');

  const IssueStatus(this.apiValue);

  /// Wire value for query params (mirrors the `@JsonValue` used for body/JSON).
  final String apiValue;
}

/// Payment method types used in PATCH /admin/settings/payment-methods.
/// Constitution §V: ALL enums MUST be in constants.dart.
enum PaymentMethodType {
  @JsonValue('credit_card')
  creditCard,

  @JsonValue('apple_pay')
  applePay,

  @JsonValue('cash_on_delivery')
  cashOnDelivery,
}

/// Discount kind applied to a product's original price.
/// Constitution §V: ALL enums MUST be in constants.dart.
enum DiscountType {
  @JsonValue('percentage')
  percentage,

  @JsonValue('fixed')
  fixed,
}

/// Estimated delivery window a vendor selects on the product form. The
/// `@JsonValue`s match the backend `ProductDeliveryTimes` values.
/// Constitution §V: ALL enums MUST be in constants.dart.
enum DeliveryTime {
  @JsonValue('1-3')
  range1to3,

  @JsonValue('4-7')
  range4to7,

  @JsonValue('14-21')
  range14to21,

  @JsonValue('custom')
  custom;

  /// Human label shown in the dropdown.
  String get label {
    switch (this) {
      case DeliveryTime.range1to3:
        return '1 – 3 days';
      case DeliveryTime.range4to7:
        return '4 – 7 days';
      case DeliveryTime.range14to21:
        return '14 – 21 days';
      case DeliveryTime.custom:
        return 'Custom';
    }
  }

  /// Wire value sent to / received from the backend.
  String get apiValue {
    switch (this) {
      case DeliveryTime.range1to3:
        return '1-3';
      case DeliveryTime.range4to7:
        return '4-7';
      case DeliveryTime.range14to21:
        return '14-21';
      case DeliveryTime.custom:
        return 'custom';
    }
  }

  /// Parses a backend value back to the enum (null when absent/unknown).
  static DeliveryTime? fromApi(String? value) {
    switch (value) {
      case '1-3':
        return DeliveryTime.range1to3;
      case '4-7':
        return DeliveryTime.range4to7;
      case '14-21':
        return DeliveryTime.range14to21;
      case 'custom':
        return DeliveryTime.custom;
      default:
        return null;
    }
  }
}

/// Identifies which flow triggered the OTP Verification screen.
/// Determines navigation target after successful verification.
/// Constitution §V: ALL enums MUST be in constants.dart.
enum OtpOrigin {
  /// Reached from Create Account — on success: show Lottie dialog then navigate to Login.
  @JsonValue('create_account')
  createAccount,

  /// Reached from Reset Password — on success: navigate to New Password screen.
  @JsonValue('reset_password')
  resetPassword,
}
