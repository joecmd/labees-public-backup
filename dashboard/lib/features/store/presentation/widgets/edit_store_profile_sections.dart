import 'dart:async';
import 'dart:math';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/geocoding/data/models/geo_result_model.dart';

Widget _buildSectionCard({required Widget child}) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(32.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30.r),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 4,
          spreadRadius: 2,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

Widget _buildSectionTitle(String title) {
  return Padding(
    padding: EdgeInsets.only(bottom: 16.h),
    child: Text(
      title,
      style: TextStyle(
        fontFamily: FontFamilyHelper.changa,
        fontSize: 25.sp,
        fontWeight: FontWeightHelper.bold,
        color: AppColors.mainDarkBlueColor,
      ),
    ),
  );
}

Widget _buildField({
  required String label,
  TextEditingController? controller,
  int maxLines = 1,
  String hintText = '',
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 15.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      Gap(8.h),
      AppTextFormField(
        controller: controller,
        hintText: hintText,
        validator: (_) => null,
        maxLines: maxLines,
        fillColor: AppColors.whiteColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11.r),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11.r),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Visual Identity Section
// ─────────────────────────────────────────────────────────────────────────────

class VisualIdentitySection extends StatelessWidget {
  const VisualIdentitySection({
    super.key,
    this.imageUrl,
    this.pickedFile,
    this.isUploading = false,
    required this.onChangeLogo,
  });

  final String? imageUrl;

  /// Locally-picked logo (held by the screen) shown as a preview before it is
  /// uploaded on save; null falls back to [imageUrl] then the placeholder.
  final XFile? pickedFile;
  final bool isUploading;
  final VoidCallback onChangeLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('visual identity'),
        _buildSectionCard(
          child: Row(
            children: [
              // Logo preview
              Container(
                width: 100.w,
                height: 100.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF6C7A1),
                ),
                child: (pickedFile != null || imageUrl != null)
                    ? ClipOval(
                        child: Image.network(
                          // Picked file preview (web blob path) takes precedence
                          // over the persisted logo url until the next save.
                          pickedFile?.path ?? imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.storefront, color: Colors.white),
                        ),
                      )
                    : Icon(Icons.storefront, color: Colors.white, size: 40.sp),
              ),
              Gap(24.w),
              Text(
                'Recommended: 400x400pix, JPG or PNG',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 16.sp,
                  fontWeight: FontWeightHelper.medium,
                  color: AppColors.greyBlueColor,
                ),
              ),
              const Spacer(),
              isUploading
                  ? const CircularProgressIndicator(
                      color: AppColors.mainDarkBlueColor,
                    )
                  : AppTextButton(
                      text: 'Change Logo',
                      onPressed: onChangeLogo,
                      borderRadius: 15.r,
                      buttonMinSize: Size(0, 0),
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 16.h,
                      ),
                      textStyle: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 18.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: Colors.white,
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Store Banner Section — wide cover image (in addition to the logo)
// ─────────────────────────────────────────────────────────────────────────────

class StoreBannerSection extends StatelessWidget {
  const StoreBannerSection({
    super.key,
    this.coverUrl,
    this.pickedFile,
    this.isUploading = false,
    required this.onChangeCover,
  });

  final String? coverUrl;

  /// Locally-picked banner shown as a preview before it is uploaded on save.
  final XFile? pickedFile;
  final bool isUploading;
  final VoidCallback onChangeCover;

  @override
  Widget build(BuildContext context) {
    final hasImage = pickedFile != null || coverUrl != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('store banner'),
        _buildSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AspectRatio(
                  aspectRatio: 16 / 5,
                  child: Container(
                    width: double.infinity,
                    color: AppColors.offWhiteColor,
                    child: hasImage
                        ? Image.network(
                            pickedFile?.path ?? coverUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.image_outlined,
                              size: 48.sp,
                              color: AppColors.greyColor,
                            ),
                          )
                        : Icon(
                            Icons.image_outlined,
                            size: 48.sp,
                            color: AppColors.greyColor,
                          ),
                  ),
                ),
              ),
              Gap(16.h),
              Row(
                children: [
                  Text(
                    'Recommended: 1600x500px, JPG or PNG',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 16.sp,
                      fontWeight: FontWeightHelper.medium,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                  const Spacer(),
                  isUploading
                      ? const CircularProgressIndicator(
                          color: AppColors.mainDarkBlueColor,
                        )
                      : AppTextButton(
                          text: 'Change Banner',
                          onPressed: onChangeCover,
                          borderRadius: 15.r,
                          buttonMinSize: Size(0, 0),
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.w,
                            vertical: 16.h,
                          ),
                          textStyle: TextStyle(
                            fontFamily: FontFamilyHelper.cairo,
                            fontSize: 18.sp,
                            fontWeight: FontWeightHelper.bold,
                            color: Colors.white,
                          ),
                        ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Basic Store Information Section — bilingual name + description
// ─────────────────────────────────────────────────────────────────────────────

class BasicStoreInfoSection extends StatelessWidget {
  const BasicStoreInfoSection({
    super.key,
    required this.enNameController,
    required this.arNameController,
    required this.enDescriptionController,
    required this.arDescriptionController,
  });

  final TextEditingController enNameController;
  final TextEditingController arNameController;
  final TextEditingController enDescriptionController;
  final TextEditingController arDescriptionController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Basic Store Information'),
        _buildSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      label: 'Store Name (English)',
                      controller: enNameController,
                    ),
                  ),
                  Gap(24.w),
                  Expanded(
                    child: _buildField(
                      label: 'Store Name (Arabic)',
                      controller: arNameController,
                    ),
                  ),
                ],
              ),
              Gap(16.h),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      label: 'Description (English)',
                      controller: enDescriptionController,
                      maxLines: 3,
                    ),
                  ),
                  Gap(24.w),
                  Expanded(
                    child: _buildField(
                      label: 'Description (Arabic)',
                      controller: arDescriptionController,
                      maxLines: 3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contact & Location Section — static (out of current API scope)
// ─────────────────────────────────────────────────────────────────────────────

class ContactAndLocationSection extends StatelessWidget {
  const ContactAndLocationSection({
    super.key,
    this.phoneController,
    this.emailController,
    this.addressController,
    this.socialUrlController,
    this.whatsappController,
  });

  final TextEditingController? phoneController;
  final TextEditingController? emailController;
  final TextEditingController? addressController;

  /// "Google Maps Link" — a location/social link; its platform is derived from
  /// the host on save and persisted via `socialLinks`.
  final TextEditingController? socialUrlController;

  /// "Customer support contact" → `contact.whatsapp`.
  final TextEditingController? whatsappController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Contact & Location'),
        _buildSectionCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      label: 'Phone number',
                      controller: phoneController,
                    ),
                  ),
                  Gap(24.w),
                  Expanded(
                    child: _buildField(
                      label: 'Email Address',
                      controller: emailController,
                    ),
                  ),
                ],
              ),
              Gap(16.h),
              _buildField(
                label: 'Store Address / Location',
                controller: addressController,
              ),
              Gap(16.h),
              _buildField(
                label: 'Google Maps Link (optional)',
                controller: socialUrlController,
                hintText: 'maps.google.com/...',
              ),
              Gap(16.h),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      label: 'Customer support contact',
                      controller: whatsappController,
                    ),
                  ),
                  Gap(24.w),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pickup Location Section — Snoonu-style picker: search, zoom, locate-me,
// draggable pin, reverse-geocoded readout, explicit Confirm (pending vs saved).
// ─────────────────────────────────────────────────────────────────────────────

/// Vendor pickup-location picker (Stage 2.1 upgrade). The chosen `lat,lng` is
/// the default `fromAddress` for every ShipBee booking, so accuracy matters:
/// search (debounced, backend-proxied Nominatim), draggable/tap pin, zoom +/−,
/// "locate me", and a readable reverse-geocoded address. Tap/drag/search only
/// update a LOCAL PENDING pin; nothing commits until the vendor hits Confirm —
/// then [onConfirmed] fires and the pin becomes the saved marker.
class PickupLocationSection extends StatefulWidget {
  const PickupLocationSection({
    super.key,
    required this.initial,
    required this.initialAddress,
    required this.onSearch,
    required this.onReverseGeocode,
    required this.onConfirmed,
  });

  /// Saved coordinate (edit mode), or null → default to Doha centre.
  final LatLng? initial;

  /// Saved readable address (edit mode), shown until a new point is confirmed.
  final String? initialAddress;

  /// Debounced autocomplete — returns matched places for [query].
  final Future<List<GeoResultModel>> Function(String query) onSearch;

  /// Reverse-geocode a pin to a readable address (null on failure).
  final Future<String?> Function(double lat, double lng) onReverseGeocode;

  /// Commit the confirmed pin + address up to the cubit.
  final void Function(double lat, double lng, String? address) onConfirmed;

  @override
  State<PickupLocationSection> createState() => _PickupLocationSectionState();
}

class _PickupLocationSectionState extends State<PickupLocationSection> {
  // Doha, Qatar — the marketplace's home city; used when no coordinate is set.
  static const LatLng _doha = LatLng(25.2854, 51.5310);

  late final MapController _mapController;
  final TextEditingController _searchController = TextEditingController();

  // Saved (committed) vs pending (uncommitted) state.
  late LatLng _savedPin;
  String? _savedAddress;
  late LatLng _pendingPin;
  String? _pendingAddress;
  bool get _hasPendingChange =>
      _pendingPin.latitude != _savedPin.latitude ||
      _pendingPin.longitude != _savedPin.longitude;

  List<GeoResultModel> _results = [];
  bool _searching = false;
  bool _locating = false;
  bool _reversing = false;
  String? _locateError;
  Timer? _searchDebounce;
  Timer? _reverseDebounce;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _savedPin = widget.initial ?? _doha;
    _savedAddress = widget.initialAddress;
    _pendingPin = _savedPin;
    _pendingAddress = _savedAddress;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _reverseDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // Move the pending pin (tap / drag / search / locate) and reverse-geocode it.
  void _setPending(LatLng p, {bool recenter = false}) {
    setState(() => _pendingPin = p);
    if (recenter) _mapController.move(p, _mapController.camera.zoom);
    _reverseDebounce?.cancel();
    _reverseDebounce = Timer(const Duration(milliseconds: 600), () async {
      setState(() => _reversing = true);
      final addr = await widget.onReverseGeocode(p.latitude, p.longitude);
      if (!mounted) return;
      setState(() {
        _pendingAddress = addr;
        _reversing = false;
      });
    });
  }

  void _onSearchChanged(String q) {
    _searchDebounce?.cancel();
    if (q.trim().length < 2) {
      setState(() => _results = []);
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() => _searching = true);
      final results = await widget.onSearch(q.trim());
      if (!mounted) return;
      setState(() {
        _results = results;
        _searching = false;
      });
    });
  }

  void _selectResult(GeoResultModel r) {
    _searchController.text = r.primary;
    setState(() {
      _results = [];
      _pendingAddress = r.label;
    });
    _setPending(LatLng(r.lat, r.lng), recenter: true);
    _mapController.move(LatLng(r.lat, r.lng), 16);
    FocusScope.of(context).unfocus();
  }

  Future<void> _locateMe() async {
    setState(() {
      _locating = true;
      _locateError = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) {
          setState(
            () => _locateError =
                'Location services are off — enable them and try again.',
          );
        }
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          setState(
            () => _locateError =
                'Location access denied — enable it in your browser settings.',
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      final here = LatLng(pos.latitude, pos.longitude);
      _mapController.move(here, 16);
      _setPending(here);
    } catch (_) {
      if (mounted) {
        setState(
          () => _locateError =
              "Couldn't get your location. Drag the pin instead.",
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _zoom(double delta) {
    final z = (_mapController.camera.zoom + delta).clamp(3.0, 19.0);
    _mapController.move(_mapController.camera.center, z);
  }

  void _confirm() {
    setState(() {
      _savedPin = _pendingPin;
      _savedAddress = _pendingAddress;
    });
    widget.onConfirmed(
      _pendingPin.latitude,
      _pendingPin.longitude,
      _pendingAddress,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Pickup Location'),
        _buildSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search or tap the map to set where couriers pick up orders, '
                'then Confirm.',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 14.sp,
                  color: AppColors.greyColor,
                ),
              ),
              Gap(12.h),
              // Search bar + results dropdown.
              AppTextFormField(
                controller: _searchController,
                hintText: 'Search for a street, area, or landmark',
                validator: (_) => null,
                onChanged: _onSearchChanged,
                preffixIcon: Icons.search,
                suffixWidget: _searching
                    ? Padding(
                        padding: EdgeInsets.all(12.r),
                        child: SizedBox(
                          width: 16.r,
                          height: 16.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : null,
                fillColor: AppColors.whiteColor,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 12.h,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11.r),
                  borderSide: const BorderSide(color: Colors.transparent),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11.r),
                  borderSide: const BorderSide(color: Colors.transparent),
                ),
              ),
              if (_results.isNotEmpty)
                Container(
                  margin: EdgeInsets.only(top: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(11.r),
                    border: Border.all(color: AppColors.offWhiteColor),
                  ),
                  constraints: BoxConstraints(maxHeight: 220.h),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _results.length,
                    itemBuilder: (_, i) {
                      final r = _results[i];
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.place_outlined,
                          color: AppColors.greyColor,
                          size: 20.r,
                        ),
                        title: Text(
                          r.primary,
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.cairo,
                            fontSize: 14.sp,
                            color: AppColors.mainDarkBlueColor,
                          ),
                        ),
                        subtitle: r.secondary.isEmpty
                            ? null
                            : Text(
                                r.secondary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: FontFamilyHelper.cairo,
                                  fontSize: 12.sp,
                                  color: AppColors.greyColor,
                                ),
                              ),
                        onTap: () => _selectResult(r),
                      );
                    },
                  ),
                ),
              Gap(12.h),
              // Map with pin + zoom + locate-me controls.
              ClipRRect(
                borderRadius: BorderRadius.circular(11.r),
                child: SizedBox(
                  height: 320.h,
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _pendingPin,
                          initialZoom: 13,
                          // Enable scroll-wheel / pinch zoom + drag. This map is
                          // inside a form (not full-page), so trapping wheel
                          // scroll here is expected behavior.
                          interactionOptions: const InteractionOptions(
                            flags:
                                InteractiveFlag.drag |
                                InteractiveFlag.pinchZoom |
                                InteractiveFlag.scrollWheelZoom |
                                InteractiveFlag.doubleTapZoom |
                                InteractiveFlag.flingAnimation,
                          ),
                          onTap: (_, point) => _setPending(point),
                        ),
                        children: [
                          TileLayer(
                            // CARTO Voyager — detailed, labeled Google-Maps-like
                            // basemap (roads, area names, POI labels, water/green
                            // fills) but a touch cleaner than raw OSM. Free, no
                            // key, OSM-based; retina-aware.
                            urlTemplate:
                                'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                            subdomains: const ['a', 'b', 'c', 'd'],
                            userAgentPackageName: 'com.labees.dashboard',
                            retinaMode: RetinaMode.isHighDensity(context),
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _pendingPin,
                                width: 44.r,
                                height: 44.r,
                                alignment: Alignment.topCenter,
                                child: GestureDetector(
                                  onPanUpdate: (details) {
                                    // Drag the pin: convert screen delta to a
                                    // new lat/lng via the map camera.
                                    final cam = _mapController.camera;
                                    final rendered = cam.latLngToScreenPoint(
                                      _pendingPin,
                                    );
                                    final moved = cam.pointToLatLng(
                                      Point(
                                        rendered.x + details.delta.dx,
                                        rendered.y + details.delta.dy,
                                      ),
                                    );
                                    _setPending(moved);
                                  },
                                  // Consistent blue pin; pending is full-opacity,
                                  // saved is slightly dimmed (subtle state cue).
                                  child: Icon(
                                    Icons.location_on,
                                    color: _hasPendingChange
                                        ? AppColors.blueColor
                                        : AppColors.blueColor.withValues(
                                            alpha: 0.7,
                                          ),
                                    size: 44.r,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // Zoom controls (bottom-right).
                      Positioned(
                        right: 10.w,
                        bottom: 10.h,
                        child: Column(
                          children: [
                            _MapCircleButton(
                              icon: Icons.add,
                              onTap: () => _zoom(1),
                            ),
                            Gap(8.h),
                            _MapCircleButton(
                              icon: Icons.remove,
                              onTap: () => _zoom(-1),
                            ),
                          ],
                        ),
                      ),
                      // Locate-me pill (bottom-left).
                      Positioned(
                        left: 10.w,
                        bottom: 10.h,
                        child: Material(
                          color: AppColors.whiteColor,
                          borderRadius: BorderRadius.circular(20.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20.r),
                            onTap: _locating ? null : _locateMe,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _locating
                                      ? SizedBox(
                                          width: 16.r,
                                          height: 16.r,
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                        )
                                      : Icon(
                                          Icons.my_location,
                                          size: 16.r,
                                          color: AppColors.mainDarkBlueColor,
                                        ),
                                  Gap(6.w),
                                  Text(
                                    'Locate me',
                                    style: TextStyle(
                                      fontFamily: FontFamilyHelper.cairo,
                                      fontSize: 13.sp,
                                      color: AppColors.mainDarkBlueColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Inline locate-me error (permission denied / unavailable).
              if (_locateError != null) ...[
                Gap(8.h),
                Text(
                  _locateError!,
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 12.sp,
                    color: AppColors.redColor,
                  ),
                ),
              ],
              Gap(8.h),
              // Readable address readout (reverse-geocoded) + coords.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.place, size: 18.r, color: AppColors.greyColor),
                  Gap(6.w),
                  Expanded(
                    child: Text(
                      _reversing
                          ? 'Finding address…'
                          : (_pendingAddress?.isNotEmpty ?? false)
                          ? _pendingAddress!
                          : 'No address — drag the pin or search',
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 13.sp,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                  ),
                ],
              ),
              Gap(4.h),
              Text(
                '${_pendingPin.latitude.toStringAsFixed(5)}, '
                '${_pendingPin.longitude.toStringAsFixed(5)}'
                '${_hasPendingChange ? '  • unsaved' : ''}',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 12.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: _hasPendingChange
                      ? AppColors.blueColor
                      : AppColors.greyColor,
                ),
              ),
              Gap(12.h),
              // Explicit confirm — commits pending → saved (no auto-save).
              SizedBox(
                width: double.infinity,
                child: AppTextButton(
                  text: _hasPendingChange
                      ? 'Confirm location'
                      : 'Location confirmed',
                  backgroundColor: _hasPendingChange
                      ? AppColors.redColor
                      : AppColors.greyColor,
                  onPressed: _hasPendingChange ? _confirm : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Small circular map-overlay button (zoom controls).
class _MapCircleButton extends StatelessWidget {
  const _MapCircleButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(8.r),
          child: Icon(icon, size: 20.r, color: AppColors.mainDarkBlueColor),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Store Sections Group — main-category checkbox list (matches Add New User)
// ─────────────────────────────────────────────────────────────────────────────

class StoreSectionsGroup extends StatelessWidget {
  const StoreSectionsGroup({
    super.key,
    required this.mainCategories,
    required this.selectedIds,
    required this.onToggle,
    required this.onManageProducts,
  });

  final List<CategoryModel> mainCategories;
  final List<String> selectedIds;
  final void Function(String id) onToggle;
  final VoidCallback onManageProducts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Store sections'),
        _buildSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (mainCategories.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: Text(
                    'No main categories available',
                    style: TextStyle(
                      fontFamily: FontFamilyHelper.cairo,
                      fontSize: 14.sp,
                      color: AppColors.greyBlueColor,
                    ),
                  ),
                )
              else
                ...mainCategories.map((cat) {
                  final isSelected = selectedIds.contains(cat.id);
                  return CheckboxListTile(
                    value: isSelected,
                    activeColor: AppColors.mainDarkBlueColor,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                    title: Text(
                      cat.content ?? cat.slug,
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.changa,
                        fontSize: 18.sp,
                        fontWeight: FontWeightHelper.bold,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                    onChanged: (val) {
                      if (val != null) onToggle(cat.id);
                    },
                  );
                }),
              Gap(16.h),
              // TODO(#006): "Add new section" button removed — checkbox selection
              // above is the section assignment mechanism.
              AppTextButton(
                text: 'Manage Products',
                onPressed: onManageProducts,
                borderRadius: 10.r,
                buttonMinSize: Size(double.infinity, 0),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                backgroundColor: Colors.transparent,
                borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
                textStyle: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 16.sp,
                  fontWeight: FontWeightHelper.medium,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Assignment Section — shows current brand categories as toggleable chips
// ─────────────────────────────────────────────────────────────────────────────

class CategoryAssignmentSection extends StatefulWidget {
  const CategoryAssignmentSection({
    super.key,
    required this.categories,
    required this.selectedIds,
    required this.onToggle,
  });

  final List<CategoryItem> categories;
  final List<String> selectedIds;
  final void Function(String id) onToggle;

  @override
  State<CategoryAssignmentSection> createState() =>
      _CategoryAssignmentSectionState();
}

class _CategoryAssignmentSectionState extends State<CategoryAssignmentSection> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Assigned Categories'),
        _buildSectionCard(
          child: widget.categories.isEmpty
              ? Text(
                  'No categories assigned',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    color: AppColors.greyBlueColor,
                  ),
                )
              : Wrap(
                  spacing: 12.w,
                  runSpacing: 12.h,
                  children: widget.categories.map((cat) {
                    final isSelected = widget.selectedIds.contains(cat.id);
                    return FilterChip(
                      label: Text(
                        cat.name,
                        style: TextStyle(
                          fontFamily: FontFamilyHelper.cairo,
                          fontSize: 14.sp,
                          color: isSelected
                              ? Colors.white
                              : AppColors.mainDarkBlueColor,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (_) => widget.onToggle(cat.id),
                      selectedColor: AppColors.mainDarkBlueColor,
                      backgroundColor: AppColors.offWhiteColor,
                      checkmarkColor: Colors.white,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.mainDarkBlueColor
                            : AppColors.greyBlueColor,
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

class CategoryItem {
  final String id;
  final String name;
  const CategoryItem(this.id, this.name);
}
