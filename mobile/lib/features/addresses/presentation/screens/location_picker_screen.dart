import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:geolocator/geolocator.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/addresses/data/services/location_search_service.dart';
import 'package:latlong2/latlong.dart';

class LocationPickerResult {
  const LocationPickerResult({
    required this.coordinates,
    required this.displayName,
  });

  final LatLng coordinates;
  final String displayName;
}

/// Delivery-address map pin picker (Stage 2.1). Flow: a priming explainer →
/// OS GPS permission → centre on the device (~city zoom) if granted, else fall
/// back to Doha (no IP geolocation — avoids paid APIs). The pin is always
/// draggable/tappable. Returns the chosen [LatLng] via `context.router.pop`.
///
/// Uses flutter_map + OpenStreetMap (free, no API key). Result-returning
/// navigation is new to this app: the caller does
/// `await context.router.push<LatLng>(LocationPickerRoute(initial: ...))`.
@RoutePage()
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initialLat, this.initialLng});

  static const String path = '/pick-location';

  // Existing coordinate to preselect (edit mode), as primitives so auto_route's
  // generated args need no extra import. Null → prime GPS then Doha fallback.
  final double? initialLat;
  final double? initialLng;

  LatLng? get _initial => (initialLat != null && initialLng != null)
      ? LatLng(initialLat!, initialLng!)
      : null;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  // Doha, Qatar — fallback centre when GPS is denied/unavailable.
  static const LatLng _doha = LatLng(25.2854, 51.5310);

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final LocationSearchService _locationSearch = LocationSearchService();
  late LatLng _pin;
  bool _locating = false;
  bool _searching = false;
  bool _resolvingPin = false;
  bool _searchFailed = false;
  List<LocationSearchResult> _searchResults = const [];
  String? _selectedLocationName;
  Timer? _searchDebounce;
  int _requestVersion = 0;

  @override
  void initState() {
    super.initState();
    _pin = widget._initial ?? _doha;
    // Only auto-prompt for GPS when there's no preset pin (fresh address).
    if (widget._initial == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _primeAndLocate());
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _mapController.dispose();
    super.dispose();
  }

  /// Show a friendly explainer BEFORE the OS prompt, then request permission
  /// and centre on the device. Any failure silently keeps the Doha fallback.
  Future<void> _primeAndLocate() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr(LocaleKeys.checkout_useYourLocation)),
        content: Text(
          context.tr(LocaleKeys.checkout_locationPermissionMessage),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.tr(LocaleKeys.common_notNow)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.tr(LocaleKeys.common_allow)),
          ),
        ],
      ),
    );
    if (proceed != true) return;
    await _locateMe();
  }

  Future<void> _locateMe() async {
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return; // keep fallback
      }
      final pos = await Geolocator.getCurrentPosition();
      final here = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() => _pin = here);
      _mapController.move(here, 16);
      await _resolvePinName(here);
    } catch (_) {
      // Ignore — the draggable pin on the fallback centre still works.
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _setPin(LatLng point) async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _pin = point;
      _searchResults = const [];
      _selectedLocationName = null;
    });
    await _resolvePinName(point);
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final query = value.trim();
    if (query.length < 2) {
      setState(() {
        _searching = false;
        _searchFailed = false;
        _searchResults = const [];
      });
      return;
    }
    _searchDebounce = Timer(
      const Duration(milliseconds: 650),
      () => _search(query),
    );
  }

  Future<void> _search(String query) async {
    final request = ++_requestVersion;
    setState(() {
      _searching = true;
      _searchFailed = false;
    });
    try {
      final results = await _locationSearch.search(
        query,
        languageCode: context.locale.languageCode,
      );
      if (!mounted || request != _requestVersion) return;
      setState(() => _searchResults = results);
    } catch (_) {
      if (!mounted || request != _requestVersion) return;
      setState(() {
        _searchFailed = true;
        _searchResults = const [];
      });
    } finally {
      if (mounted && request == _requestVersion) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _resolvePinName(LatLng point) async {
    final request = ++_requestVersion;
    setState(() => _resolvingPin = true);
    try {
      final result = await _locationSearch.reverse(
        point.latitude,
        point.longitude,
        languageCode: context.locale.languageCode,
      );
      if (!mounted || request != _requestVersion || result == null) return;
      setState(() {
        _selectedLocationName = result.displayName;
        _searchController.text = result.displayName;
      });
    } catch (_) {
      // A map pin remains valid even when reverse geocoding is unavailable.
    } finally {
      if (mounted && request == _requestVersion) {
        setState(() => _resolvingPin = false);
      }
    }
  }

  void _selectSearchResult(LocationSearchResult result) {
    final point = LatLng(result.latitude, result.longitude);
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _pin = point;
      _selectedLocationName = result.displayName;
      _searchController.text = result.displayName;
      _searchResults = const [];
      _searchFailed = false;
    });
    _mapController.move(point, 16);
  }

  void _confirmSelection() {
    final fallback =
        '${_pin.latitude.toStringAsFixed(6)}, ${_pin.longitude.toStringAsFixed(6)}';
    context.router.pop<LocationPickerResult>(
      LocationPickerResult(
        coordinates: _pin,
        displayName: _selectedLocationName ?? fallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _pin,
                    initialZoom: 14,
                    onTap: (_, point) => _setPin(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'qa.labees',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _pin,
                          width: 52.r,
                          height: 52.r,
                          alignment: Alignment.topCenter,
                          child: Icon(
                            Icons.location_on,
                            color: AppColors.mainDarkBlueColor,
                            size: 52.r,
                            shadows: const [
                              Shadow(color: Colors.white, blurRadius: 5),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(14.w),
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Material(
                        color: AppColors.mainDarkBlueColor,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).backButtonTooltip,
                          onPressed: () => context.router.maybePop(),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.whiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 16.w,
                  bottom: 16.h,
                  child: FloatingActionButton.small(
                    heroTag: 'locate_me',
                    backgroundColor: AppColors.mainDarkBlueColor,
                    onPressed: _locating ? null : _locateMe,
                    child: _locating
                        ? SizedBox(
                            width: 18.r,
                            height: 18.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.whiteColor,
                            ),
                          )
                        : const Icon(
                            Icons.navigation_outlined,
                            color: AppColors.whiteColor,
                          ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            flex: 5,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 14.h),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
                boxShadow: const [
                  BoxShadow(color: Color(0x22000000), blurRadius: 18),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(LocaleKeys.checkout_selectLocation),
                    style: TextStyle(
                      fontSize: 25.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                  Gap(14.h),
                  TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: context.tr(
                        LocaleKeys.checkout_searchForLocation,
                      ),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searching || _resolvingPin
                          ? Padding(
                              padding: EdgeInsets.all(14.r),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.offWhiteColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (_searchFailed)
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Text(
                        context.tr(LocaleKeys.checkout_locationSearchError),
                        style: TextStyle(
                          color: AppColors.redColor,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  if (_searchResults.isNotEmpty)
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.only(top: 8.h),
                        itemCount: _searchResults.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final result = _searchResults[index];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.location_on_outlined),
                            title: Text(
                              result.displayName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _selectSearchResult(result),
                          );
                        },
                      ),
                    )
                  else
                    Expanded(
                      child: Center(
                        child: Text(
                          context.tr(LocaleKeys.checkout_tapMapHint),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.greyColor,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: AppTextButton(
                      text: context.tr(LocaleKeys.checkout_confirmLocation),
                      backgroundColor: AppColors.mainDarkBlueColor,
                      onPressed: _confirmSelection,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
