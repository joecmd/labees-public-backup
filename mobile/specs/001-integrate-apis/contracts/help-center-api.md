# Contract: Help Center & Order Issues API

**Feature**: `001-integrate-apis` | **Files**: `lib/features/help_center/data/apis/`

---

## HelpCenterApiService (contact info)

**File**: `lib/features/help_center/data/apis/help_center_api_service.dart`

```dart
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class HelpCenterApiService {
  factory HelpCenterApiService(Dio dio) = _HelpCenterApiService;

  // No auth required for this endpoint
  @GET(HelpCenterApiConstants.getContactInfo)
  Future<ContactInfoResponseModel> getContactInfo();
}
```

**Constants** (`lib/features/help_center/data/apis/help_center_api_constants.dart`):
```dart
class HelpCenterApiConstants {
  static const String getContactInfo = '/help/contact-info';
}
```

**Repository Interface** (`lib/features/help_center/domain/repos/help_center_repo.dart`):
```dart
abstract class HelpCenterRepo {
  Future<Either<ApiErrorModel, ContactInfoResponseModel>> getContactInfo();
}
```

---

## OrderIssuesApiService (all issue report endpoints)

**File**: `lib/features/help_center/data/apis/order_issues_api_service.dart`

```dart
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class OrderIssuesApiService {
  factory OrderIssuesApiService(Dio dio) = _OrderIssuesApiService;

  // Order validation (independent copy — no cross-feature import from orders feature)
  @GET(OrderIssuesApiConstants.getOrderDetails)
  Future<OrderValidationResponseModel> validateOrder(
    @Path('orderId') String orderId,
  );

  @Multipart()
  @POST(OrderIssuesApiConstants.uploadImage)
  Future<ImageUploadResponseModel> uploadImage(
    @Part(name: 'file') File imageFile,
  );

  @GET(OrderIssuesApiConstants.getOrderIssues)
  Future<void> getOrderIssues(
    @Path('orderId') String orderId,
  );

  @POST(OrderIssuesApiConstants.reportMissingItem)
  Future<OrderIssueResponseModel> reportMissingItem(
    @Path('orderId') String orderId,
    @Body() MissingItemRequestModel body,
  );

  @POST(OrderIssuesApiConstants.reportWrongItem)
  Future<OrderIssueResponseModel> reportWrongItem(
    @Path('orderId') String orderId,
    @Body() WrongItemRequestModel body,
  );

  @POST(OrderIssuesApiConstants.cancelOrder)
  Future<CancelOrderResponseModel> cancelOrder(
    @Path('orderId') String orderId,
    @Body() CancelOrderRequestModel body,
  );

  @POST(OrderIssuesApiConstants.reportLateOrder)
  Future<OrderIssueResponseModel> reportLateOrder(
    @Path('orderId') String orderId,
    @Body() LateOrderRequestModel body,
  );

  @POST(OrderIssuesApiConstants.reportDamagedItem)
  Future<OrderIssueResponseModel> reportDamagedItem(
    @Path('orderId') String orderId,
    @Body() DamagedItemRequestModel body,
  );
}
```

**Constants** (`lib/features/help_center/data/apis/order_issues_api_constants.dart`):
```dart
class OrderIssuesApiConstants {
  static const String getOrderDetails   = '/orders/{orderId}';
  static const String uploadImage       = '/uploads/images';
  static const String getOrderIssues    = '/orders/{orderId}/issues';
  static const String reportMissingItem = '/orders/{orderId}/issues/missing-item';
  static const String reportWrongItem   = '/orders/{orderId}/issues/wrong-item';
  static const String cancelOrder       = '/orders/{orderId}/cancel';
  static const String reportLateOrder   = '/orders/{orderId}/issues/late-order';
  static const String reportDamagedItem = '/orders/{orderId}/issues/damaged-item';
}
```

**Repository Interface** (`lib/features/help_center/domain/repos/order_issues_repo.dart`):
```dart
abstract class OrderIssuesRepo {
  Future<Either<ApiErrorModel, OrderValidationResponseModel>> validateOrder(String orderId);
  Future<Either<ApiErrorModel, ImageUploadResponseModel>> uploadImage(File imageFile);
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportMissingItem(String orderId, MissingItemRequestModel body);
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportWrongItem(String orderId, WrongItemRequestModel body);
  Future<Either<ApiErrorModel, CancelOrderResponseModel>> cancelOrder(String orderId, CancelOrderRequestModel body);
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportLateOrder(String orderId, LateOrderRequestModel body);
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportDamagedItem(String orderId, DamagedItemRequestModel body);
}
```
