import 'package:cross_file/cross_file.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees_dashboard/core/helpers/extensions.dart';
import 'package:labees_dashboard/core/network/models/brand_contact_model.dart';
import 'package:labees_dashboard/core/network/models/brand_location_model.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/core/network/models/social_link_model.dart';
import 'package:labees_dashboard/features/categories/data/repos/categories_repo_impl.dart';
import 'package:labees_dashboard/features/geocoding/data/models/geo_result_model.dart';
import 'package:labees_dashboard/features/geocoding/data/repos/geocoding_repo_impl.dart';
import 'package:labees_dashboard/features/products/data/repos/products_repo_impl.dart';
import 'package:labees_dashboard/features/store/data/models/brand_detail_model.dart';
import 'package:labees_dashboard/features/store/data/models/update_brand_request_model.dart';
import 'package:labees_dashboard/features/store/data/repos/store_repo_impl.dart';
import 'package:labees_dashboard/features/store/presentation/cubits/store_state.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class StoreCubit extends Cubit<StoreState> {
  final StoreRepoImpl _storeRepo;
  final BrandService _brandService;
  final ProductsRepoImpl _productsRepo;
  final CategoriesRepoImpl _categoriesRepo;
  final GeocodingRepoImpl _geocodingRepo;

  final enNameController = TextEditingController();
  final arNameController = TextEditingController();
  final enDescriptionController = TextEditingController();
  final arDescriptionController = TextEditingController();

  // Contact & Location section (US5). Google Maps / location link is treated as
  // a social/location link — its platform is derived from the host on save.
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final socialUrlController = TextEditingController();
  final whatsappController = TextEditingController();
  final payoutFormKey = GlobalKey<FormState>();
  final bankNameController = TextEditingController();
  final accountNameController = TextEditingController();
  final ibanController = TextEditingController();
  final fawranController = TextEditingController();

  // Pickup location coordinates (Stage 2.1). Set by the map picker in Store
  // Settings; persisted as `location.coordinates` (the default ShipBee
  // `fromAddress` for bookings). Null until the vendor picks a point.
  double? pickupLat;
  double? pickupLng;

  String? _logoUrl;
  String? get currentLogoUrl => _logoUrl;

  /// Locally-picked logo, uploaded on save (deferred). Null = keep [_logoUrl].
  XFile? _pickedLogoFile;

  String? _coverUrl;
  String? get currentCoverUrl => _coverUrl;

  /// Locally-picked banner/cover, uploaded on save (deferred). Null = keep [_coverUrl].
  XFile? _pickedCoverFile;

  List<String> _selectedCategoryIds = [];
  List<String> get selectedCategoryIds =>
      List.unmodifiable(_selectedCategoryIds);

  StoreCubit(
    this._storeRepo,
    this._brandService,
    this._productsRepo,
    this._categoriesRepo,
    this._geocodingRepo,
  ) : super(const StoreState.initial());

  String? _managedBrandId;

  void manageBrand(String brandId) {
    _managedBrandId = brandId;
  }

  Future<String?> _targetBrandId() async =>
      _managedBrandId ?? await _brandService.ensureBrandId();

  /// Reverse-geocoded readable address for the pickup pin (Stage 2.1 picker).
  /// Seeded from `brand.location.address`; updated on Confirm.
  String? pickupAddress;

  /// Address autocomplete for the picker search bar. Returns [] on any failure
  /// (the picker still works via manual pin).
  Future<List<GeoResultModel>> searchPlaces(String query) async {
    final result = await _geocodingRepo.search(query);
    return result.fold((_) => const [], (list) => list);
  }

  /// Reverse-geocode a pin to a readable address for the readout. Null on
  /// failure (readout falls back to coordinates only).
  Future<String?> reverseGeocode(double lat, double lng) async {
    final result = await _geocodingRepo.reverse(lat, lng);
    return result.fold((_) => null, (r) => r?.formattedAddress);
  }

  Future<void> loadStoreProfile() async {
    emit(const StoreState.profileLoading());

    var brandModel = _managedBrandId == null ? _brandService.brand : null;
    if (_managedBrandId != null) {
      final result = await _storeRepo.getBrand(_managedBrandId!);
      bool failed = false;
      result.fold((error) {
        emit(
          StoreState.profileError(
            message: error.apiErrorModel.errorMessage ?? 'Brand not found',
          ),
        );
        failed = true;
      }, (model) => brandModel = model);
      if (failed) return;
    } else if (brandModel == null) {
      final result = await _brandService.init();
      bool failed = false;
      result.fold((error) {
        emit(
          StoreState.profileError(
            message: error.apiErrorModel.errorMessage ?? '',
          ),
        );
        failed = true;
      }, (model) => brandModel = model);
      if (failed) return;
    }

    final brand = BrandDetailModel(
      id: brandModel!.id,
      name: brandModel!.name,
      description: brandModel!.description,
      imageUrl: brandModel!.effectiveImageUrl,
      coverUrl: brandModel!.coverUrl,
      owner: brandModel!.owner,
      categoryIds: brandModel!.categoryIds,
      contact: brandModel!.contact,
      location: brandModel!.location,
      socialLinks: brandModel!.socialLinks,
      createdAt: brandModel!.createdAt,
      updatedAt: brandModel!.updatedAt,
    );

    // Seed bilingual name/description. Per the v5 contract the read response
    // nests description inside `name.{locale}.description`; fall back to a
    // separate `description.{locale}.name` if the backend returns that instead.
    final name = brand.name;
    final description = brand.description;
    enNameController.text = name?.en?.name ?? '';
    arNameController.text = name?.ar?.name ?? '';
    enDescriptionController.text =
        name?.en?.description ?? description?.en?.name ?? '';
    arDescriptionController.text =
        name?.ar?.description ?? description?.ar?.name ?? '';
    _logoUrl = brand.effectiveImageUrl;
    _coverUrl = brand.coverUrl;

    // Seed the Contact & Location controllers from any existing values so an
    // edit preserves them (single localized response — see model comment).
    phoneController.text = brand.contact?.phone ?? '';
    emailController.text = brand.contact?.email ?? '';
    whatsappController.text = brand.contact?.whatsapp ?? '';
    addressController.text = brand.location?.address ?? '';
    pickupLat = brand.location?.coordinates?.lat;
    pickupLng = brand.location?.coordinates?.lng;
    pickupAddress = brand.location?.address;
    socialUrlController.text = brand.socialLinks?.isNotEmpty == true
        ? brand.socialLinks!.first.url
        : '';

    emit(StoreState.profileSuccess(brand));
  }

  Future<void> loadPayoutDetails() async {
    emit(const StoreState.payoutLoading());
    final result = await _storeRepo.getPayoutDetails();
    result.fold(
      (error) => emit(
        StoreState.payoutError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load payout information',
        ),
      ),
      (details) {
        bankNameController.text = details?.bankName ?? '';
        accountNameController.text = details?.accountName ?? '';
        ibanController.text = details?.iban ?? '';
        fawranController.text = details?.fawranNumber ?? '';
        emit(StoreState.payoutSuccess(details));
      },
    );
  }

  Future<void> savePayoutDetails() async {
    if (!(payoutFormKey.currentState?.validate() ?? false)) return;
    emit(const StoreState.payoutSaveLoading());
    final result = await _storeRepo.updatePayoutDetails(
      bankName: bankNameController.text,
      accountName: accountNameController.text,
      iban: ibanController.text,
      fawranNumber: fawranController.text,
    );
    result.fold(
      (error) => emit(
        StoreState.payoutSaveError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to save payout information',
        ),
      ),
      (details) => emit(StoreState.payoutSaveSuccess(details)),
    );
  }

  Future<void> loadCategories() async {
    emit(const StoreState.categoriesLoading());
    final brandId = await _targetBrandId();
    if (brandId == null) {
      emit(const StoreState.categoriesError(message: 'Brand not initialised'));
      return;
    }
    final result = await _storeRepo.getBrandCategories(brandId);
    result.fold(
      (error) => emit(
        StoreState.categoriesError(
          message: error.apiErrorModel.errorMessage ?? '',
        ),
      ),
      (categories) {
        _selectedCategoryIds = categories.map((c) => c.id).toList();
        emit(StoreState.categoriesSuccess(categories));
      },
    );
  }

  void toggleCategory(String categoryId) {
    if (_selectedCategoryIds.contains(categoryId)) {
      _selectedCategoryIds = _selectedCategoryIds
          .where((id) => id != categoryId)
          .toList();
    } else {
      _selectedCategoryIds = [..._selectedCategoryIds, categoryId];
    }
  }

  /// Stages a locally-picked logo without uploading it. The actual upload is
  /// deferred to [updateBrand] (on Save) so a picked-but-unsaved image is never
  /// orphaned on the backend.
  void stageLogo(XFile image) {
    _pickedLogoFile = image;
  }

  /// Stages a locally-picked banner/cover without uploading it. Uploaded on Save
  /// (see [updateBrand]), mirroring the logo flow.
  void stageCover(XFile image) {
    _pickedCoverFile = image;
  }

  Future<void> updateBrand() async {
    // Validate before saving (surfaced via the updateError listener).
    if (enNameController.text.trim().isEmpty) {
      emit(
        StoreState.updateError(message: 'validators.storeNameEnRequired'.tr()),
      );
      return;
    }
    emit(const StoreState.updateLoading());
    final brandId = await _targetBrandId();
    if (brandId == null) {
      emit(const StoreState.updateError(message: 'Brand not found'));
      return;
    }

    // Deferred logo upload: only now (on save) is the picked image sent; the
    // returned url is what gets persisted. On failure keep the user's edits.
    if (_pickedLogoFile != null) {
      final uploadResult = await _storeRepo.uploadImage(_pickedLogoFile!);
      final failed = uploadResult.fold(
        (error) {
          emit(
            StoreState.updateError(
              message: error.apiErrorModel.errorMessage ?? '',
              statusCode: error.apiErrorModel.statusCode,
            ),
          );
          return true;
        },
        (url) {
          _logoUrl = url;
          _pickedLogoFile = null;
          return false;
        },
      );
      if (failed) return;
    }

    // Deferred banner/cover upload (same pattern as the logo).
    if (_pickedCoverFile != null) {
      final uploadResult = await _storeRepo.uploadImage(_pickedCoverFile!);
      final failed = uploadResult.fold(
        (error) {
          emit(
            StoreState.updateError(
              message: error.apiErrorModel.errorMessage ?? '',
              statusCode: error.apiErrorModel.statusCode,
            ),
          );
          return true;
        },
        (url) {
          _coverUrl = url;
          _pickedCoverFile = null;
          return false;
        },
      );
      if (failed) return;
    }

    // Build the Contact & Location contract objects; omit empty sub-fields so
    // we never overwrite existing values with blanks.
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final whatsapp = whatsappController.text.trim();
    final address = addressController.text.trim();
    final rawSocialUrl = socialUrlController.text.trim();
    final socialUrl = normalizeHttpUrl(rawSocialUrl);

    if (rawSocialUrl.isNotEmpty && socialUrl == null) {
      emit(
        const StoreState.updateError(
          message:
              'Google Maps Link must be a valid link, for example maps.google.com/...',
        ),
      );
      return;
    }

    final contact = (phone.isEmpty && email.isEmpty && whatsapp.isEmpty)
        ? null
        : BrandContact(
            phone: phone.isEmpty ? null : phone,
            email: email.isEmpty ? null : email,
            whatsapp: whatsapp.isEmpty ? null : whatsapp,
          );
    // Include pickup coordinates (map picker) alongside the address. The
    // reverse-geocoded `pickupAddress` (confirmed on the map) takes precedence
    // over the free-text address field; fall back to the typed address. Build a
    // location when either an address or coordinates exist.
    final coordinates = (pickupLat != null && pickupLng != null)
        ? BrandCoordinates(lat: pickupLat, lng: pickupLng)
        : null;
    final effectiveAddress = (pickupAddress?.trim().isNotEmpty ?? false)
        ? pickupAddress!.trim()
        : (address.isEmpty ? null : address);
    final location = (effectiveAddress == null && coordinates == null)
        ? null
        : BrandLocation(address: effectiveAddress, coordinates: coordinates);
    final socialLinks = socialUrl == null
        ? null
        : [
            SocialLink(
              platform: socialPlatformFromUrl(socialUrl),
              url: socialUrl,
            ),
          ];

    final request = UpdateBrandRequestModel(
      name: BrandName(
        en: BrandNameLocale(
          name: enNameController.text.trim(),
          description: enNameController.text.trim(),
        ),
        ar: BrandNameLocale(
          name: arNameController.text.trim(),
          description: arNameController.text.trim(),
        ),
      ),
      description: BrandName(
        en: BrandNameLocale(
          name: enDescriptionController.text.trim(),
          description: enDescriptionController.text.trim(),
        ),
        ar: BrandNameLocale(
          name: arDescriptionController.text.trim(),
          description: arDescriptionController.text.trim(),
        ),
      ),
      // The API persists the vendor logo under `logoUrl`; `imageUrl` is a
      // legacy/admin field and was silently ignored by the request validator.
      logoUrl: _logoUrl,
      coverUrl: _coverUrl,
      categoryIds: _selectedCategoryIds.isNotEmpty
          ? _selectedCategoryIds
          : null,
      contact: contact,
      location: location,
      socialLinks: socialLinks,
      onboardingComplete: true,
    );

    final result = await _storeRepo.updateBrand(brandId, request);
    result.fold(
      // FR-019: surface the 422 (e.g. removing a category that still has
      // products) with its status so the screen can use the Pattern 2 dialog;
      // controllers are untouched, so the user's edits are preserved.
      (error) => emit(
        StoreState.updateError(
          message: error.apiErrorModel.errorMessage ?? '',
          statusCode: error.apiErrorModel.statusCode,
        ),
      ),
      (_) async {
        // Re-pull /brands/me so the singleton cache reflects the saved changes
        // (name, logo, etc.); otherwise the store hero would show stale data
        // until logout since the cache is only cleared on dispose.
        if (_managedBrandId == null) await _brandService.refresh();
        emit(const StoreState.updateSuccess());
      },
    );
  }

  Future<void> loadSectionProducts(String categoryId) async {
    emit(const StoreState.sectionProductsLoading());
    final brandId = await _targetBrandId();
    if (brandId == null) {
      emit(const StoreState.sectionProductsError(message: 'Brand not found'));
      return;
    }
    final result = await _productsRepo.getProducts(
      brandId: brandId,
      categoryId: categoryId,
      limit: 20,
    );
    result.fold(
      (error) => emit(
        StoreState.sectionProductsError(
          message: error.apiErrorModel.errorMessage ?? '',
        ),
      ),
      (data) => emit(StoreState.sectionProductsSuccess(data.products)),
    );
  }

  Future<void> loadPlatformMainCategories() async {
    emit(const StoreState.platformCategoriesLoading());
    final result = await _categoriesRepo.fetchMainCategories();
    result.fold(
      (error) => emit(
        StoreState.platformCategoriesError(
          message: error.apiErrorModel.errorMessage ?? '',
        ),
      ),
      (cats) => emit(StoreState.platformCategoriesSuccess(cats)),
    );
  }

  Future<void> addSection(String categoryId) async {
    if (_selectedCategoryIds.contains(categoryId)) return;
    emit(const StoreState.addSectionLoading());
    final brandId = await _targetBrandId();
    if (brandId == null) {
      emit(const StoreState.addSectionError(message: 'Brand not found'));
      return;
    }
    final newIds = [..._selectedCategoryIds, categoryId];
    final result = await _storeRepo.updateBrand(
      brandId,
      UpdateBrandRequestModel(categoryIds: newIds),
    );
    result.fold(
      (error) => emit(
        StoreState.addSectionError(
          message: error.apiErrorModel.errorMessage ?? '',
        ),
      ),
      (_) {
        _selectedCategoryIds = newIds;
        emit(const StoreState.addSectionSuccess());
        loadCategories();
      },
    );
  }

  Future<void> removeSection(String categoryId) async {
    if (!_selectedCategoryIds.contains(categoryId)) return;
    emit(const StoreState.removeSectionLoading());
    final brandId = await _targetBrandId();
    if (brandId == null) {
      emit(const StoreState.removeSectionError(message: 'Brand not found'));
      return;
    }
    final newIds = _selectedCategoryIds
        .where((id) => id != categoryId)
        .toList();
    final result = await _storeRepo.updateBrand(
      brandId,
      UpdateBrandRequestModel(categoryIds: newIds),
    );
    result.fold(
      (error) => emit(
        StoreState.removeSectionError(
          message:
              error.apiErrorModel.errorMessage ??
              'store.remove_section_error'.tr(),
        ),
      ),
      (_) {
        _selectedCategoryIds = newIds;
        emit(StoreState.removeSectionSuccess(categoryId));
        loadCategories();
      },
    );
  }

  @override
  Future<void> close() {
    enNameController.dispose();
    arNameController.dispose();
    enDescriptionController.dispose();
    arDescriptionController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    socialUrlController.dispose();
    whatsappController.dispose();
    bankNameController.dispose();
    accountNameController.dispose();
    ibanController.dispose();
    fawranController.dispose();
    return super.close();
  }
}
