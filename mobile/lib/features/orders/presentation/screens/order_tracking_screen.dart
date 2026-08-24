import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/core/network/dio_client.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';
import 'package:labees/features/orders/data/apis/orders_api_constants.dart';
import 'package:labees/features/orders/data/models/order_details_model.dart';
import 'package:labees/features/orders/data/models/order_tracking_response_model.dart';
import 'package:labees/features/orders/presentation/widgets/package_progress_timeline.dart';
import 'package:labees/features/orders/presentation/widgets/shipment_details_section.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.order});
  static const String path = '/order-tracking';
  final OrderDetailsModel order;

  @override
  Widget build(BuildContext context) {
    return _OrderTrackingView(order: order);
  }
}

class _OrderTrackingView extends StatefulWidget {
  const _OrderTrackingView({required this.order});

  final OrderDetailsModel order;

  @override
  State<_OrderTrackingView> createState() => _OrderTrackingViewState();
}

class _OrderTrackingViewState extends State<_OrderTrackingView> {
  static const LatLng _doha = LatLng(25.2854, 51.5310);
  static const Duration _refreshInterval = Duration(seconds: 5);

  final MapController _mapController = MapController();
  Timer? _timer;
  OrderTrackingModel? _tracking;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_refresh(showLoading: true));
      _timer = Timer.periodic(
        _refreshInterval,
        (_) => unawaited(_refresh(showLoading: false)),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh({required bool showLoading}) async {
    final orderId = widget.order.id;
    if (orderId == null || orderId.isEmpty) return;

    if (showLoading && _tracking == null) {
      setState(() => _isLoading = true);
    }

    try {
      final path = OrdersApiConstants.getOrderTracking.replaceFirst(
        '{orderId}',
        orderId,
      );
      final response = await DioClient.getDio().get<Map<String, dynamic>>(
        '${ApiConstants.baseUrl}$path',
      );
      final parsed = OrderTrackingResponseModel.fromJson(response.data ?? {});
      if (!mounted) return;
      setState(() {
        _tracking = parsed.data;
        _error = null;
        _isLoading = false;
      });
      _mapController.move(_mapCenter, 14);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _messageFor(error);
        _isLoading = false;
      });
    }
  }

  String _messageFor(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final raw = data['error'] ?? data['message'];
        if (raw is String) return raw;
        if (raw is Map<String, dynamic>) {
          final message = raw['message'];
          if (message is String) return message;
        }
      }
    }
    return context.tr(LocaleKeys.common_loading_error);
  }

  LatLng? _latLng(CoordinatesModel? coordinates) {
    if (coordinates == null) return null;
    return LatLng(coordinates.lat, coordinates.lng);
  }

  LatLng get _mapCenter {
    final delivery = _tracking?.delivery;
    return _latLng(delivery?.driver?.location) ??
        _latLng(delivery?.pickup?.coordinates) ??
        _latLng(delivery?.dropoff?.coordinates) ??
        _latLng(widget.order.shippingAddress?.coordinates) ??
        _doha;
  }

  String _shippingAddress() {
    final address = widget.order.shippingAddress;
    if (address == null || address.formatted.isEmpty) {
      return context.tr(LocaleKeys.common_na);
    }
    return address.formatted;
  }

  Future<void> _callDriver(String? phone) async {
    final cleaned = phone?.replaceAll(RegExp(r'\s+'), '');
    if (cleaned == null || cleaned.isEmpty) return;

    final opened = await launchUrl(
      Uri(scheme: 'tel', path: cleaned),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr(LocaleKeys.common_loading_error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _isLoading && _tracking == null;
    final error = _error;
    final tracking = _tracking;
    final delivery = tracking?.delivery;
    final status = tracking?.status ?? widget.order.status ?? OrderStatus.pending;
    final driver = delivery?.driver;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabeesAppBar(title: context.tr(LocaleKeys.orders_tracking)),
                    _TrackingMap(
                      mapController: _mapController,
                      center: _mapCenter,
                      pickup: _latLng(delivery?.pickup?.coordinates),
                      dropoff:
                          _latLng(delivery?.dropoff?.coordinates) ??
                          _latLng(widget.order.shippingAddress?.coordinates),
                      driver: _latLng(driver?.location),
                      isLoading: isLoading,
                    ),
                    Gap(16.h),
                    Text(
                      context.tr(status.labelKey),
                      style: TextStyles.cairo18DarkBlueBold,
                    ),
                    Gap(4.h),
                    Text(
                      delivery?.providerStatus ?? context.tr(status.subtitleKey),
                      style: TextStyles.cairo15GreyRegular,
                    ),
                    if (delivery?.expectedDeliveryAt != null) ...[
                      Gap(4.h),
                      Text(
                        DateFormat(
                          'd MMM, h:mm a',
                        ).format(delivery!.expectedDeliveryAt!.toLocal()),
                        style: TextStyles.cairo15GreyRegular,
                      ),
                    ],
                    if (error != null && _tracking == null) ...[
                      Gap(12.h),
                      Text(
                        error,
                        style: TextStyles.cairo15GreyRegular,
                        textAlign: TextAlign.center,
                      ),
                      Gap(12.h),
                      AppTextButton(
                        onPressed: () {
                          unawaited(_refresh(showLoading: true));
                        },
                        text: context.tr(LocaleKeys.common_retry),
                        textStyle: TextStyles.cairo16WhiteBold,
                        buttonMinSize: Size(double.maxFinite, 44.h),
                      ),
                    ],
                    Gap(24.h),
                    PackageProgressTimeline(
                      currentStatus: status,
                      timeline: tracking?.timeline ?? widget.order.timeline,
                    ),
                    Gap(24.h),
                    ShipmentDetailsSection(
                      trackingNumber:
                          tracking?.trackingId ??
                          widget.order.trackingId ??
                          context.tr(LocaleKeys.common_na),
                      shippingAddress: _shippingAddress(),
                    ),
                    Gap(24.h),
                    Text(
                      context.tr(LocaleKeys.orders_contactDeliveryService),
                      style: TextStyles.cairo18DarkBlueBold,
                    ),
                    Gap(8.h),
                    _DriverSummary(driver: driver),
                    Gap(12.h),
                    AppTextButton(
                      onPressed: driver?.phone == null
                          ? null
                          : () {
                              unawaited(_callDriver(driver?.phone));
                            },
                      text: driver?.phone == null
                          ? context.tr(LocaleKeys.orders_callSupport)
                          : context.tr(LocaleKeys.orders_callDriver),
                      textStyle: TextStyles.cairo14DarkBlueBold,
                      backgroundColor: AppColors.offWhiteColor,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      buttonMinSize: Size(double.maxFinite, 44.h),
                      borderRadius: 8.r,
                    ),
                    Gap(30.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackingMap extends StatelessWidget {
  const _TrackingMap({
    required this.mapController,
    required this.center,
    required this.pickup,
    required this.dropoff,
    required this.driver,
    required this.isLoading,
  });

  final MapController mapController;
  final LatLng center;
  final LatLng? pickup;
  final LatLng? dropoff;
  final LatLng? driver;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[
      if (pickup != null)
        _marker(
          pickup!,
          Icons.storefront_outlined,
          AppColors.mainDarkBlueColor,
        ),
      if (dropoff != null)
        _marker(dropoff!, Icons.location_on, AppColors.redColor),
      if (driver != null)
        _marker(driver!, Icons.delivery_dining, AppColors.tealColor),
    ];

    return SizedBox(
      height: 270.h,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Stack(
          children: [
            FlutterMap(
              mapController: mapController,
              options: MapOptions(initialCenter: center, initialZoom: 13),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.labees.app',
                ),
                if (pickup != null && dropoff != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [pickup!, dropoff!],
                        strokeWidth: 3,
                        color: AppColors.mainDarkBlueColor.withValues(
                          alpha: 0.45,
                        ),
                      ),
                    ],
                  ),
                MarkerLayer(markers: markers),
              ],
            ),
            if (isLoading)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.white.withValues(alpha: 0.35),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Marker _marker(LatLng point, IconData icon, Color color) {
    return Marker(
      point: point,
      width: 44.r,
      height: 44.r,
      alignment: Alignment.center,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
        child: Center(child: Icon(icon, color: color, size: 24.r)),
      ),
    );
  }
}

class _DriverSummary extends StatelessWidget {
  const _DriverSummary({required this.driver});

  final DeliveryDriverModel? driver;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20.r,
          backgroundColor: AppColors.offWhiteColor,
          child: Icon(
            Icons.delivery_dining,
            color: AppColors.mainDarkBlueColor,
            size: 22.r,
          ),
        ),
        Gap(12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                driver?.name ?? context.tr(LocaleKeys.orders_driverPending),
                style: TextStyles.cairo16BlackBold,
              ),
              Gap(2.h),
              Text(
                driver?.phone ?? context.tr(LocaleKeys.orders_assignedDriver),
                style: TextStyles.cairo15GreyRegular,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
