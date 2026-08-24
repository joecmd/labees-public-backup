import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/categories/data/repos/categories_repo_impl.dart';
import 'package:labees_dashboard/features/products/data/models/create_product_request_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_request_model.dart';
import 'package:labees_dashboard/features/products/data/models/update_product_request_model.dart';
import 'package:labees_dashboard/features/labels/data/models/label_model.dart';
import 'package:labees_dashboard/features/labels/data/repos/labels_repo_impl.dart';
import 'package:labees_dashboard/features/products/data/repos/products_repo_impl.dart';
import 'package:labees_dashboard/features/products/presentation/cubits/products_state.dart';
import 'package:labees_dashboard/features/products/domain/product_size_options.dart';
import 'package:labees_dashboard/features/products/domain/product_variant_options.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class ProductsCubit extends Cubit<ProductsState> {
  final ProductsRepoImpl _repo;
  final BrandService _brandService;
  final CategoriesRepoImpl _categoriesRepo;
  final LabelsRepoImpl _labelsRepo;

  static const int _pageSize = 20;

  // Form controllers — cubit-owned, disposed in close().
  // name/description have EN + AR inputs (request sends the bilingual object);
  // the detail response is fetched with localized=false (also bilingual), so
  // edit-mode prefills both controllers (see [loadProductDetail]).
  final TextEditingController nameController = TextEditingController();
  final TextEditingController nameArController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController oldPriceController = TextEditingController();
  final TextEditingController stockController = TextEditingController(text: '0');
  final TextEditingController lowStockThresholdController =
      TextEditingController(text: '5');
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController descriptionArController = TextEditingController();
  bool isOnOffer = false;
  // A variantless product can opt out of finite stock (useful for made-to-order
  // or supplier-fulfilled items). Existing products default to the legacy
  // unlimited behavior when edited.
  bool inventoryTracked = true;

  double? get offerSavingPercent {
    if (!isOnOffer) return null;
    final current = double.tryParse(priceController.text.trim());
    final old = double.tryParse(oldPriceController.text.trim());
    if (current == null || old == null || old <= current || old <= 0) {
      return null;
    }
    return ((old - current) / old) * 100;
  }

  void setOnOffer(bool value) {
    isOnOffer = value;
    if (!value) oldPriceController.clear();
    _emitVariantsChanged();
  }

  void refreshOfferFeedback() => _emitVariantsChanged();

  void setInventoryTracked(bool value) {
    inventoryTracked = value;
    _emitVariantsChanged();
  }

  // Fulfilment / order-quantity fields (Snoonu-style product form). Min defaults
  // to 1, max to 0 (= no limit). deliveryTime is a dropdown selection.
  final TextEditingController deliveryNotesController = TextEditingController();
  final TextEditingController minOrderQtyController = TextEditingController(
    text: '1',
  );
  final TextEditingController maxOrderQtyController = TextEditingController(
    text: '0',
  );
  DeliveryTime? deliveryTime;

  /// Sets the delivery-time dropdown selection and repaints dependent widgets
  /// (the Custom option reveals the notes field). Reuses the variants-changed
  /// signal to avoid adding a new state for a simple form toggle.
  void setDeliveryTime(DeliveryTime? value) {
    deliveryTime = value;
    _emitVariantsChanged();
  }

  // ── Made-to-order fields (Snoonu-style tailored products) ──────────────────
  // When [madeToOrder] is on, [measurementFields] lists the labels this product
  // asks the customer for (e.g. 'Length', 'Shoulder'). Backend rejects a
  // made-to-order product with no fields, so the save-guard mirrors that.
  bool madeToOrder = false;
  final List<String> measurementFields = [];
  String? sizeGuideUrl;
  XFile? pendingSizeGuide;

  /// Toggles the made-to-order flag; reuses the variants-changed signal so the
  /// measurement-fields editor reveals/hides without a dedicated state.
  void setMadeToOrder(bool value) {
    madeToOrder = value;
    _emitVariantsChanged();
  }

  /// Max characters for a measurement-field *label* ("Sleeve Length" fits; a
  /// sentence like "sleves are 23" does not).
  static const int _maxMeasurementFieldLength = 24;

  /// Adds a measurement-field label (trimmed, case-insensitive de-dupe). The
  /// field wants a NAME ("Sleeve"), not a value/sentence, so labels that are too
  /// long or contain digits are rejected. Returns `null` on success, otherwise
  /// the localization key of the reason so the widget can surface it. A blank or
  /// duplicate label is a silent no-op (returns `null`).
  String? addMeasurementField(String label) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return null;
    // A label is a short word/phrase with no numbers; anything else is almost
    // certainly a value the vendor typed by mistake.
    if (trimmed.length > _maxMeasurementFieldLength ||
        trimmed.contains(RegExp(r'\d'))) {
      return 'add_product.measurement_field_invalid';
    }
    final exists = measurementFields.any(
      (f) => f.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) return null;
    measurementFields.add(trimmed);
    _emitVariantsChanged();
    return null;
  }

  void removeMeasurementField(String label) {
    measurementFields.remove(label);
    _emitVariantsChanged();
  }

  // ── Product labels (vendor-managed grouping, e.g. "New Collection") ────────
  // [availableLabels] is the vendor's label list fetched once per form open;
  // [selectedLabelIds] are the labels applied to this product.
  List<LabelModel> availableLabels = [];
  final Set<String> selectedLabelIds = {};

  /// Loads the vendor's labels for the product-form chips. Best-effort: on
  /// failure the card simply shows no labels (the form stays usable).
  Future<void> loadLabels() async {
    final result = await _labelsRepo.fetchLabels();
    result.fold((_) {}, (labels) {
      availableLabels = labels;
      // Drop selections that no longer exist (label deleted elsewhere).
      final ids = labels.map((l) => l.id).toSet();
      selectedLabelIds.removeWhere((id) => !ids.contains(id));
      _emitVariantsChanged();
    });
  }

  void toggleLabel(String labelId) {
    if (!selectedLabelIds.remove(labelId)) {
      selectedLabelIds.add(labelId);
    }
    _emitVariantsChanged();
  }

  String? selectedCategoryId;
  String? selectedCollectionId;
  List<String> uploadedImageUrls = [];

  // ── Variant builder state (cubit-owned form data — Principle VII) ──────────
  // Sizes + color hexes the vendor selected; the Variants list is generated as
  // their cartesian product. Color name is intentionally not collected.
  final Set<String> selectedSizes = {};
  final List<String> selectedColorHexes = [];

  /// Named color palette grouped by family (Pronto-style larger picker). Each
  /// group is rendered as a labelled section in the Colors card; the flattened
  /// map [colorPalette] is the source for hex → display name resolution.
  static const Map<String, Map<String, String>> colorGroups = {
    'Neutrals': {
      '#1A1A1A': 'Black',
      '#4E4E4E': 'Charcoal',
      '#9E9E9E': 'Grey',
      '#D6D6D6': 'Silver',
      '#FFFFFF': 'White',
      '#F5F0E6': 'Ivory',
      '#FFF9C4': 'Cream',
      '#BCAAA4': 'Taupe',
      '#C2B280': 'Beige',
    },
    'Blues': {
      '#1B3B6F': 'Navy',
      '#2979FF': 'Blue',
      '#64B5F6': 'Sky Blue',
      '#009AA6': 'Teal',
      '#40E0D0': 'Turquoise',
    },
    'Reds & Pinks': {
      '#E53935': 'Red',
      '#8B0000': 'Maroon',
      '#B03060': 'Wine',
      '#F48FB1': 'Pink',
      '#FF7F50': 'Coral',
    },
    'Greens': {
      '#43A047': 'Green',
      '#556B2F': 'Olive',
      '#2E7D32': 'Emerald',
      '#98FB98': 'Mint',
    },
    'Yellows & Oranges': {
      '#FBC02D': 'Yellow',
      '#FFB300': 'Mustard',
      '#FB8C00': 'Orange',
      '#D4AF37': 'Gold',
    },
    'Purples': {'#6A1B9A': 'Purple', '#B39DDB': 'Lavender', '#7A4988': 'Plum'},
    'Browns': {
      '#6D4C41': 'Brown',
      '#7A3B2A': 'Rust',
      '#A0522D': 'Sienna',
      '#C19A6B': 'Camel',
    },
  };

  /// Flattened hex → display name for every grouped preset.
  static final Map<String, String> colorPalette = {
    for (final group in colorGroups.values) ...group,
  };

  /// Names captured for custom (non-preset) colors, so a vendor-entered color
  /// shows the customer a real name (e.g. "Rust") instead of the raw hex.
  final Map<String, String> _customColorNames = {};

  // ── Per-color images (Pronto image-per-color) ─────────────────────────────
  // Each color variant can carry its own photo so the customer sees the garment
  // in the selected color. `_colorImageUrls` holds already-uploaded urls (hex →
  // url); `pendingColorImages` holds newly-picked files uploaded on save. A
  // color with no dedicated image falls back to the product's first image.
  final Map<String, String> _colorImageUrls = {};
  final Map<String, XFile> pendingColorImages = {};

  /// The staged image (uploaded url or freshly-picked file path) for a color, or
  /// null when none — the UI shows a thumbnail/placeholder accordingly.
  String? colorImagePreviewPath(String hex) =>
      pendingColorImages[hex]?.path ?? _colorImageUrls[hex];

  bool hasColorImage(String hex) =>
      pendingColorImages.containsKey(hex) || _colorImageUrls.containsKey(hex);

  void setColorImage(String hex, XFile file) {
    pendingColorImages[hex] = file;
    _emitVariantsChanged();
  }

  void removeColorImage(String hex) {
    pendingColorImages.remove(hex);
    _colorImageUrls.remove(hex);
    _emitVariantsChanged();
  }

  /// Resolves a hex to its display name: preset name first, then a captured
  /// custom name, else the hex string itself so a variant's `color` is never
  /// empty.
  String colorNameForHex(String hex) =>
      colorPalette[hex] ?? _customColorNames[hex] ?? hex;

  /// Working list shown in the Variants card. Staged locally: generate/remove
  /// only mutate this; nothing is persisted until [saveProduct]. In edit mode it
  /// is seeded from the loaded product; new entries have a null [id].
  List<ProductVariantModel> variants = [];

  /// Snapshot of the variants loaded in edit mode, kept to diff against
  /// [variants] on save (which ones to create vs. delete).
  List<ProductVariantModel> _originalVariants = [];

  // Bumped on every variant/selection change so states stay distinct (a size or
  // color toggle doesn't alter [variants], so without this bloc would dedup it).
  int _variantsRevision = 0;

  void _emitVariantsChanged() {
    emit(
      ProductsState.variantsChanged(
        List.unmodifiable(variants),
        ++_variantsRevision,
      ),
    );
  }

  int _imagesRevision = 0;

  /// Remove an already-uploaded image from the working list. On EDIT save this
  /// drops it from the product (the update path sends the full `images` list);
  /// no separate delete endpoint needed. Emits so the upload card rebuilds.
  void removeUploadedImage(String url) {
    if (!uploadedImageUrls.contains(url)) return;
    uploadedImageUrls = uploadedImageUrls.where((u) => u != url).toList();
    emit(ProductsState.uploadedImagesChanged(++_imagesRevision));
  }

  void setPendingSizeGuide(XFile? file) {
    pendingSizeGuide = file;
    _emitVariantsChanged();
  }

  void clearSizeGuide() {
    pendingSizeGuide = null;
    sizeGuideUrl = '';
    _emitVariantsChanged();
  }

  List<CategoryModel> _collections = [];
  List<CategoryModel> _subcategories = [];

  List<CategoryModel> get collections => List.unmodifiable(_collections);
  List<CategoryModel> get subcategories => List.unmodifiable(_subcategories);

  String? get selectedCollectionSlug {
    for (final collection in _collections) {
      if (collection.id == selectedCollectionId) return collection.slug;
    }
    return null;
  }

  ProductSizeKind get selectedSizeKind =>
      productSizeKindForCollection(selectedCollectionSlug);

  List<String> get availableSizeOptions {
    final presets = productSizeOptionsForCollection(selectedCollectionSlug);
    // Preserve any legacy/custom values while editing, even if they are not a
    // current preset. This prevents an existing vendor size from disappearing.
    return {...presets, ...selectedSizes}.toList();
  }

  final PagingController<int, ProductListItem> productsPagingController =
      PagingController(firstPageKey: 1);

  String? _activeCategoryId;
  String? _activeSearch;

  /// The category id currently filtering the products table (Manage Products
  /// category dropdown). Null = all categories.
  String? get activeCategoryId => _activeCategoryId;

  int _tablePage = 1;
  int _tableTotalPages = 1;

  int get tablePage => _tablePage;
  int get tableTotalPages => _tableTotalPages;

  String? _managedBrandId;

  void manageBrand(String brandId) {
    _managedBrandId = brandId;
  }

  Future<String?> _targetBrandId() async =>
      _managedBrandId ?? await _brandService.ensureBrandId();

  ProductsCubit(
    this._repo,
    this._brandService,
    this._categoriesRepo,
    this._labelsRepo,
  ) : super(const ProductsState.initial()) {
    productsPagingController.addPageRequestListener(_fetchProductsPage);
  }

  Future<void> _fetchProductsPage(int pageKey) async {
    final brandId = await _targetBrandId();

    final result = await _repo.getProducts(
      brandId: brandId,
      page: pageKey,
      limit: _pageSize,
      categoryId: _activeCategoryId,
      search: _activeSearch,
    );

    result.fold(
      (error) => productsPagingController.error =
          error.apiErrorModel.errorMessage ?? 'Failed to load products',
      (data) {
        final isLastPage =
            (data.pagination?.page ?? pageKey) >=
            (data.pagination?.totalPages ?? 1);
        if (isLastPage) {
          productsPagingController.appendLastPage(data.products);
        } else {
          productsPagingController.appendPage(data.products, pageKey + 1);
        }
      },
    );
  }

  void loadProducts({String? categoryId, String? search}) {
    _activeCategoryId = categoryId;
    _activeSearch = search;
    productsPagingController.refresh();
  }

  Future<void> loadProductsTable(int page) async {
    _tablePage = page;
    emit(const ProductsState.listLoading());
    final brandId = await _targetBrandId();
    final result = await _repo.getProducts(
      brandId: brandId,
      page: page,
      limit: _pageSize,
      categoryId: _activeCategoryId,
      search: _activeSearch,
    );
    result.fold(
      (error) => emit(
        ProductsState.listError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load products',
        ),
      ),
      (data) {
        _tableTotalPages = data.pagination?.totalPages ?? 1;
        emit(ProductsState.listSuccess(data.products, data));
      },
    );
  }

  void applySearch(String? search) {
    _activeSearch = (search ?? '').isEmpty ? null : search;
    loadProductsTable(1);
  }

  void applyCategoryFilter(String? categoryId) {
    _activeCategoryId = categoryId;
    loadProductsTable(1);
  }

  Future<void> loadCollections() async {
    emit(const ProductsState.collectionsLoading());
    // Vendors pick from the FULL admin category tree (all level-0 mains), not
    // just their brand's assigned categories. (Previously used
    // _fetchBrandCollections, which limited the picker to the ~4 categories the
    // vendor had added via store sections — see READ-FIRST/00-PROJECT-VISION §10.)
    final result = await _categoriesRepo.fetchMainCategories();
    result.fold(
      (error) => emit(
        ProductsState.collectionsError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to load collections',
        ),
      ),
      (data) {
        _collections = data;
        emit(ProductsState.collectionsSuccess(data));
      },
    );
  }

  Future<void> onCollectionChanged(String? collectionId) async {
    selectedCollectionId = collectionId;
    selectedCategoryId = null;
    // A garment S/M selection must never silently carry into Footwear or
    // Beauty. Colors remain reusable; only category-dependent sizes reset.
    selectedSizes.clear();
    variants.clear();
    _emitVariantsChanged();
    if (collectionId == null) {
      _subcategories = [];
      emit(const ProductsState.subcategoriesSuccess([]));
      return;
    }
    emit(const ProductsState.subcategoriesLoading());
    final result = await _categoriesRepo.fetchSubcategories(collectionId);
    result.fold(
      (error) => emit(
        ProductsState.subcategoriesError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load subcategories',
        ),
      ),
      (data) {
        _subcategories = data;
        emit(ProductsState.subcategoriesSuccess(data));
      },
    );
  }

  Future<void> loadProductStats() async {
    emit(const ProductsState.statsLoading());

    final result = await _repo.getProductStats();

    result.fold(
      (error) => emit(
        ProductsState.statsError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load product stats',
        ),
      ),
      (stats) => emit(ProductsState.statsSuccess(stats)),
    );
  }

  Future<void> loadProductDetail(String productId) async {
    emit(const ProductsState.detailLoading());

    final result = await _repo.getProductDetail(productId);

    await result.fold(
      (error) async => emit(
        ProductsState.detailError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to load product details',
        ),
      ),
      (product) async {
        // The response is fetched with localized=false, so name/description are
        // bilingual objects; prefill both EN and AR controllers.
        nameController.text = product.name?.en?.name ?? '';
        nameArController.text = product.name?.ar?.name ?? '';
        descriptionController.text = product.description?.en?.name ?? '';
        descriptionArController.text = product.description?.ar?.name ?? '';
        final regularPrice = product.originalPrice ?? product.price;
        final currentPrice = product.price ?? regularPrice;
        isOnOffer =
            (product.discount ?? 0) > 0 &&
            regularPrice != null &&
            currentPrice != null &&
            regularPrice > currentPrice;
        priceController.text = currentPrice?.toString() ?? '';
        oldPriceController.text = isOnOffer ? regularPrice.toString() : '';
        stockController.text = (product.stock ?? 0).toString();
        lowStockThresholdController.text =
            (product.lowStockThreshold ?? 5).toString();
        inventoryTracked = product.inventoryTracked ?? false;
        // Fulfilment fields — prefill from the detail response.
        deliveryTime = DeliveryTime.fromApi(product.deliveryTime);
        deliveryNotesController.text = product.deliveryNotes ?? '';
        minOrderQtyController.text = (product.minOrderQty ?? 1).toString();
        maxOrderQtyController.text = (product.maxOrderQty ?? 0).toString();
        // Made-to-order fields — prefill so edit mode shows the existing setup.
        madeToOrder = product.madeToOrder ?? false;
        measurementFields
          ..clear()
          ..addAll(product.measurementFields ?? const []);
        sizeGuideUrl = product.sizeGuideUrl;
        pendingSizeGuide = null;
        // Product labels — prefill the applied set for edit mode.
        selectedLabelIds
          ..clear()
          ..addAll(product.labels ?? const []);
        selectedCategoryId = product.categoryId ?? product.category?.id;
        uploadedImageUrls = List<String>.from(
          product.imagePaths ?? product.images ?? product.imageUrls ?? [],
        );
        // Seed the variant builder: working list + snapshot (for the save diff),
        // and pre-select the sizes/colors those variants use (decision H).
        variants = List<ProductVariantModel>.from(product.variants ?? []);
        _originalVariants = List<ProductVariantModel>.from(variants);
        selectedSizes
          ..clear()
          ..addAll(
            variants
                .map((v) => v.size)
                .whereType<String>()
                .where((s) => s.isNotEmpty),
          );
        selectedColorHexes
          ..clear()
          ..addAll(
            variants
                .map((v) => v.colorHex)
                .whereType<String>()
                .where((h) => h.isNotEmpty)
                .toSet(),
          );
        // Re-capture custom color names from the loaded variants so editing and
        // re-saving preserves names for non-preset colors (they'd otherwise
        // collapse back to the raw hex).
        _customColorNames.clear();
        _colorImageUrls.clear();
        pendingColorImages.clear();
        for (final v in variants) {
          final hex = v.colorHex;
          final name = v.color;
          if (hex != null &&
              hex.isNotEmpty &&
              !colorPalette.containsKey(hex) &&
              name != null &&
              name.isNotEmpty &&
              name != hex) {
            _customColorNames[hex] = name;
          }
          // Seed the per-color image from the variant's own imagePaths, but only
          // when it differs from the product's shared first image (otherwise
          // it's the fallback, not a dedicated color photo).
          final variantImage = v.imagePaths?.isNotEmpty == true
              ? v.imagePaths!.first
              : null;
          final productFirstImage = uploadedImageUrls.isNotEmpty
              ? uploadedImageUrls.first
              : null;
          if (hex != null &&
              hex.isNotEmpty &&
              variantImage != null &&
              variantImage != productFirstImage) {
            _colorImageUrls[hex] = variantImage;
          }
        }
        // Preselect the Collection + load its subcategories so edit-mode shows
        // the product's existing classification. Emitted detailSuccess rebuilds
        // _FormBody, whose Collection/Category cards read these fields.
        await _preselectClassification(selectedCategoryId);
        emit(ProductsState.detailSuccess(product));
      },
    );
  }

  /// Resolves the collection (parent) of the product's [subcategoryId] and
  /// loads that collection's subcategories, so the Collection/Category dropdowns
  /// are pre-populated in edit mode. The product detail API exposes only the
  /// category id/name (no parent), so the parent is resolved via the categories API.
  Future<void> _preselectClassification(String? subcategoryId) async {
    if (subcategoryId == null) return;

    if (_collections.isEmpty) {
      final collectionsResult = await _categoriesRepo.fetchMainCategories();
      collectionsResult.fold((_) {}, (data) => _collections = data);
    }

    final allSubsResult = await _categoriesRepo.fetchAllSubcategories();
    String? collectionId;
    allSubsResult.fold((_) {}, (subs) {
      for (final c in subs) {
        if (c.id == subcategoryId) {
          collectionId = c.parent;
          break;
        }
      }
    });
    if (collectionId == null) return;

    selectedCollectionId = collectionId;
    final subResult = await _categoriesRepo.fetchSubcategories(collectionId!);
    subResult.fold((_) {}, (data) => _subcategories = data);
  }

  // ── Variant builder ────────────────────────────────────────────────────────

  void toggleSize(String size) {
    if (selectedSizes.remove(size)) {
      // A deselected option must also leave the staged variant list; otherwise
      // edit mode would silently keep the removed combinations on save.
      variants = variants.where((variant) => variant.size != size).toList();
    } else {
      selectedSizes.add(size);
    }
    // Keep the inventory matrix in sync with the selected options. Existing
    // combinations are reused by generateVariants(), so their stock is kept.
    generateVariants();
  }

  void toggleColor(String hex) {
    if (selectedColorHexes.remove(hex)) {
      variants = variants.where((variant) => variant.colorHex != hex).toList();
    } else {
      selectedColorHexes.add(hex);
    }
    generateVariants();
  }

  /// Adds a custom color hex to the selection (and keeps it selected). An
  /// optional [name] is captured so the customer sees a real color name instead
  /// of the raw hex. No-op if already present.
  void addCustomColor(String hex, {String? name}) {
    if (hex.isEmpty) return;
    final trimmedName = name?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      _customColorNames[hex] = trimmedName;
    }
    if (selectedColorHexes.contains(hex)) {
      _emitVariantsChanged(); // name may have changed even if hex is present
      return;
    }
    selectedColorHexes.add(hex);
    generateVariants();
  }

  /// Generates size-only, color-only, or size × color variants. Existing
  /// matching entries are reused so edit metadata is retained; combinations
  /// no longer represented by the current selections are removed.
  void generateVariants() {
    final options = buildProductVariantOptions(
      sizes: selectedSizes,
      colorHexes: selectedColorHexes,
    );
    final next = <ProductVariantModel>[];
    for (final option in options) {
      ProductVariantModel? existing;
      for (final variant in variants) {
        if (variant.size == option.size &&
            variant.colorHex == option.colorHex) {
          existing = variant;
          break;
        }
      }
      if (existing != null) {
        next.add(existing);
        continue;
      }
      final hex = option.colorHex;
      next.add(
        ProductVariantModel(
          size: option.size,
          color: hex == null ? null : colorNameForHex(hex),
          colorHex: hex,
        ),
      );
    }
    variants = next;
    _emitVariantsChanged();
  }

  /// Removes a variant from the working list (staged; the backend delete, if the
  /// variant already existed, happens on [saveProduct]).
  void removeVariant(ProductVariantModel variant) {
    variants = variants
        .where(
          (v) => !(v.size == variant.size && v.colorHex == variant.colorHex),
        )
        .toList();
    _emitVariantsChanged();
  }

  /// Updates inventory for one generated variant. The inventory card keeps the
  /// text field responsive by updating the cubit's working list without
  /// emitting a rebuild for every typed digit; the value is still included in
  /// the next save request.
  void setVariantStockAt(int index, int stock) {
    if (index < 0 || index >= variants.length || stock < 0) return;
    final current = variants[index];
    variants = [
      ...variants.sublist(0, index),
      ProductVariantModel(
        id: current.id,
        size: current.size,
        color: current.color,
        colorHex: current.colorHex,
        stock: stock,
        price: current.price,
        imagePaths: current.imagePaths,
        sku: current.sku,
      ),
      ...variants.sublist(index + 1),
    ];
  }

  Future<void> saveProduct({
    String? productId,
    List<XFile> pendingImages = const [],
  }) async {
    // Validate required fields before hitting the API (surfaced via saveError).
    // Name is bilingual and both locales are required.
    final price = double.tryParse(priceController.text.trim());
    final oldPrice = double.tryParse(oldPriceController.text.trim());
    final baseStock = int.tryParse(stockController.text.trim());
    final lowStockThreshold = int.tryParse(
      lowStockThresholdController.text.trim(),
    );
    if (nameController.text.trim().isEmpty) {
      emit(
        ProductsState.saveError(
          message: 'validators.productNameEnRequired'.tr(),
        ),
      );
      return;
    }
    if (nameArController.text.trim().isEmpty) {
      emit(
        ProductsState.saveError(
          message: 'validators.productNameArRequired'.tr(),
        ),
      );
      return;
    }
    // English description is required; Arabic description is optional (an empty
    // AR locale is omitted from the request by _buildLocalizedName).
    if (descriptionController.text.trim().isEmpty) {
      emit(
        ProductsState.saveError(
          message: 'validators.descriptionEnRequired'.tr(),
        ),
      );
      return;
    }
    if (price == null || price <= 0) {
      emit(ProductsState.saveError(message: 'validators.priceInvalid'.tr()));
      return;
    }
    if (isOnOffer && (oldPrice == null || oldPrice <= price)) {
      emit(ProductsState.saveError(message: 'validators.oldPriceInvalid'.tr()));
      return;
    }
    if (lowStockThreshold == null || lowStockThreshold < 0) {
      emit(
        ProductsState.saveError(
          message: 'validators.lowStockThresholdInvalid'.tr(),
        ),
      );
      return;
    }
    // Base stock is required only when the product has no size/color variants
    // and the vendor chose to track inventory. Variant stock is validated and
    // saved in the inventory matrix below.
    if (variants.isEmpty &&
        inventoryTracked &&
        (baseStock == null || baseStock < 0)) {
      emit(ProductsState.saveError(message: 'validators.stockInvalid'.tr()));
      return;
    }
    final originalPrice = isOnOffer ? oldPrice! : price;
    final discount = isOnOffer
        ? double.parse(
            (((oldPrice! - price) / oldPrice) * 100).toStringAsFixed(4),
          )
        : 0.0;
    if (selectedCollectionId == null || selectedCollectionId!.isEmpty) {
      emit(
        ProductsState.saveError(message: 'validators.selectCollection'.tr()),
      );
      return;
    }
    if (selectedCategoryId == null || selectedCategoryId!.isEmpty) {
      emit(ProductsState.saveError(message: 'validators.selectCategory'.tr()));
      return;
    }
    // At least one image (already-persisted or newly-picked) is required.
    if (uploadedImageUrls.isEmpty && pendingImages.isEmpty) {
      emit(ProductsState.saveError(message: 'validators.imageRequired'.tr()));
      return;
    }
    // Made-to-order products must declare at least one measurement field
    // (mirrors the backend guard, which rejects the request otherwise).
    if (madeToOrder && measurementFields.isEmpty) {
      emit(
        ProductsState.saveError(
          message: 'add_product.measurement_required'.tr(),
        ),
      );
      return;
    }
    final hasSizes = selectedSizes.isNotEmpty;
    final hasColors = selectedColorHexes.isNotEmpty;
    final requestedVariantCount = hasSizes && hasColors
        ? selectedSizes.length * selectedColorHexes.length
        : hasSizes
        ? selectedSizes.length
        : selectedColorHexes.length;
    if (requestedVariantCount > 50) {
      emit(
        ProductsState.saveError(
          message: 'validators.tooManyVariants'.tr(
            namedArgs: {'count': '$requestedVariantCount'},
          ),
        ),
      );
      return;
    }

    emit(const ProductsState.saveLoading());

    // Build variants automatically from the selected sizes × colors. There is no
    // manual "Generate" step anymore (the Variants card was removed); this is
    // additive/idempotent (skips combos already present, so edit mode keeps its
    // loaded variants). Colors alone (no sizes) still produce variants.
    generateVariants();

    // Bilingual request envelope (request-only). Empty locales are omitted so a
    // single-locale edit never clears the other language on the backend.
    final nameLocalized = _buildLocalizedName(
      nameController.text.trim(),
      nameArController.text.trim(),
    );
    final descriptionLocalized = _buildLocalizedName(
      descriptionController.text.trim(),
      descriptionArController.text.trim(),
    );

    // Deferred image upload: newly-picked images are uploaded now (on save), not
    // at pick-time, so abandoned picks never orphan a file on the backend. The
    // returned urls are appended to any already-persisted images.
    // Build the request image list locally; do NOT mutate `uploadedImageUrls`
    // until the save actually succeeds. Otherwise a failed save (e.g. a
    // validation 422) would leave the freshly-uploaded urls in the working list,
    // and a retry would upload the same pending picks again → duplicate
    // thumbnails piling up on each failed attempt.
    final newImageUrls = <String>[];
    for (final image in pendingImages) {
      final url = await _uploadWithRetry(image);
      if (url == null) {
        emit(ProductsState.saveError(message: 'add_product.upload_error'.tr()));
        return;
      }
      newImageUrls.add(url);
    }
    final images = [...uploadedImageUrls, ...newImageUrls];

    // Upload any newly-picked per-color images now (same deferred-upload rule as
    // product images). Merge the resulting urls into the hex → url map so
    // variant bodies can attach each color's own photo.
    for (final entry in pendingColorImages.entries) {
      final url = await _uploadWithRetry(entry.value);
      if (url == null) {
        emit(ProductsState.saveError(message: 'add_product.upload_error'.tr()));
        return;
      }
      _colorImageUrls[entry.key] = url;
    }

    var savedSizeGuideUrl = sizeGuideUrl;
    if (pendingSizeGuide != null) {
      savedSizeGuideUrl = await _uploadSizeGuideWithRetry(pendingSizeGuide!);
      if (savedSizeGuideUrl == null) {
        emit(ProductsState.saveError(message: 'add_product.upload_error'.tr()));
        return;
      }
    }
    final createSizeGuideUrl = savedSizeGuideUrl?.trim().isEmpty == true
        ? null
        : savedSizeGuideUrl;
    // The backend requires a non-empty imagePaths on each variant; reuse the
    // product's first image. Guaranteed present by the image validation above.
    final firstImage = images.isNotEmpty ? images.first : null;

    // Fulfilment fields (shared by create + update). Notes only sent when the
    // window is Custom; qty falls back to the backend defaults (min 1, max 0).
    final deliveryTimeValue = deliveryTime?.apiValue;
    final deliveryNotesValue = deliveryTime == DeliveryTime.custom
        ? (deliveryNotesController.text.trim().isEmpty
              ? null
              : deliveryNotesController.text.trim())
        : null;
    final minQty = int.tryParse(minOrderQtyController.text.trim()) ?? 1;
    final maxQty = int.tryParse(maxOrderQtyController.text.trim()) ?? 0;
    // Made-to-order: only send the field list when the flag is on (the guard
    // above guarantees it is non-empty in that case); clear it when off.
    final measurementFieldsValue = madeToOrder
        ? List<String>.from(measurementFields)
        : const <String>[];
    // Product labels: always send the full applied set (empty list clears).
    final labelsValue = selectedLabelIds.toList();
    final baseInventoryTracked = variants.isEmpty ? inventoryTracked : null;
    final baseStockValue = variants.isEmpty
        ? (inventoryTracked ? (baseStock ?? 0) : 0)
        : null;

    if (productId != null) {
      // Edit: update the product, then reconcile the staged variants against the
      // snapshot loaded on open (add new combos, delete removed ones). Nothing
      // was persisted until now — Generate/remove only mutated the working list.
      final result = await _repo.updateProduct(
        productId,
        UpdateProductRequestModel(
          name: nameLocalized,
          description: descriptionLocalized,
          originalPrice: originalPrice,
          discount: discount,
          discountType: DiscountType.percentage,
          stock: baseStockValue,
          inventoryTracked: baseInventoryTracked,
          lowStockThreshold: lowStockThreshold,
          deliveryTime: deliveryTimeValue,
          deliveryNotes: deliveryNotesValue,
          minOrderQty: minQty,
          maxOrderQty: maxQty,
          madeToOrder: madeToOrder,
          measurementFields: measurementFieldsValue,
          sizeGuideUrl: createSizeGuideUrl,
          labels: labelsValue,
          categoryId: selectedCategoryId,
          images: images,
        ),
      );
      final productError = result.fold(
        (error) => error.apiErrorModel.errorMessage ?? 'Failed to save product',
        (_) => null,
      );
      if (productError != null) {
        emit(ProductsState.saveError(message: productError));
        return;
      }
      final variantError = await _reconcileVariants(
        productId,
        originalPrice,
        firstImage,
      );
      if (variantError != null) {
        emit(ProductsState.saveError(message: variantError));
        return;
      }
    } else {
      // Create: variants ship inline in the create body (PUT can't carry them).
      // When the vendor left the description blank, the create endpoint still
      // wants the key present, so send an empty bilingual object rather than
      // omitting it (edit keeps omitting so it never wipes an existing value).
      final result = await _repo.createProduct(
        CreateProductRequestModel(
          // Non-null: validation above guarantees at least one locale.
          name: nameLocalized!,
          description:
              descriptionLocalized ??
              const BrandName(
                en: BrandNameLocale(name: '', description: ''),
                ar: BrandNameLocale(name: '', description: ''),
              ),
          originalPrice: originalPrice,
          discount: discount,
          discountType: DiscountType.percentage,
          stock: baseStockValue,
          inventoryTracked: baseInventoryTracked,
          lowStockThreshold: lowStockThreshold,
          deliveryTime: deliveryTimeValue,
          deliveryNotes: deliveryNotesValue,
          minOrderQty: minQty,
          maxOrderQty: maxQty,
          madeToOrder: madeToOrder,
          measurementFields: measurementFieldsValue,
          sizeGuideUrl: savedSizeGuideUrl,
          labels: labelsValue,
          brandId: await _targetBrandId() ?? '',
          categoryId: selectedCategoryId ?? '',
          images: images,
          variants: _variantBodies(originalPrice, firstImage),
        ),
      );
      final createError = result.fold(
        (error) => error.apiErrorModel.errorMessage ?? 'Failed to save product',
        (_) => null,
      );
      if (createError != null) {
        emit(ProductsState.saveError(message: createError));
        return;
      }
    }

    // Save succeeded — now commit the uploaded urls to the working list so
    // edit-mode reconciliation / a subsequent save in this session are correct.
    uploadedImageUrls = images;
    sizeGuideUrl = savedSizeGuideUrl;
    pendingSizeGuide = null;
    emit(const ProductsState.saveSuccess());
    productsPagingController.refresh();
  }

  /// The imagePaths a variant should carry: its own color image when the vendor
  /// set one, else the product's first image (the backend requires a non-empty
  /// list).
  List<String>? _variantImagePaths(String? hex, String? firstImageUrl) {
    final colorUrl = hex != null ? _colorImageUrls[hex] : null;
    final url = colorUrl ?? firstImageUrl;
    return url != null ? [url] : null;
  }

  /// Maps the working variant list to request bodies, filling the values the UI
  /// doesn't collect: product [price], the resolved color name, and each
  /// color's own image (or [firstImageUrl] as fallback) as the required
  /// [imagePaths] entry. Stock comes from the vendor's inventory matrix.
  List<ProductVariantBody>? _variantBodies(
    double price,
    String? firstImageUrl,
  ) {
    if (variants.isEmpty) return null;
    return variants
        .map(
          (v) => ProductVariantBody(
            size: v.size,
            color: _variantColor(v),
            colorHex: v.colorHex,
            price: price,
            stock: v.stock ?? 0,
            imagePaths: _variantImagePaths(v.colorHex, firstImageUrl),
          ),
        )
        .toList();
  }

  /// Edit-mode reconciliation: creates the newly-staged combos and deletes the
  /// ones removed from the working list, diffing against [_originalVariants] by
  /// `(size, colorHex)`. Best-effort; returns the first error message, or null.
  Future<String?> _reconcileVariants(
    String productId,
    double price,
    String? firstImageUrl,
  ) async {
    bool sameCombo(ProductVariantModel a, ProductVariantModel b) =>
        a.size == b.size && a.colorHex == b.colorHex;

    final toCreate = variants
        .where((v) => !_originalVariants.any((o) => sameCombo(o, v)))
        .toList();
    final toDeleteIndexes = <int>[
      for (var index = 0; index < _originalVariants.length; index++)
        if (!variants.any((v) => sameCombo(v, _originalVariants[index]))) index,
    ]..sort((a, b) => b.compareTo(a));

    for (final v in toCreate) {
      final result = await _repo.createVariant(
        CreateVariantRequestModel(
          productId: productId,
          variant: ProductVariantBody(
            size: v.size,
            color: _variantColor(v),
            colorHex: v.colorHex,
            price: price,
            stock: v.stock ?? 0,
            imagePaths: _variantImagePaths(v.colorHex, firstImageUrl),
          ),
        ),
      );
      final error = result.fold(
        (e) => e.apiErrorModel.errorMessage ?? 'Failed to save variant',
        (_) => null,
      );
      if (error != null) return error;
    }

    // Update existing variants when the vendor changed stock, or when a
    // freshly-picked color image needs to be pushed. Variant CRUD is index-based
    // in the current API, so retain the original backend index.
    for (var index = 0; index < _originalVariants.length; index++) {
      final o = _originalVariants[index];
      final current = variants.where((v) => sameCombo(v, o)).firstOrNull;
      if (current == null) continue;
      final hex = o.colorHex;
      final imageChanged =
          hex != null && pendingColorImages.containsKey(hex);
      final stockChanged = current.stock != o.stock;
      if (!imageChanged && !stockChanged) continue;
      final result = await _repo.updateVariant(
        UpdateVariantRequestModel(
          productId: productId,
          variantIndex: index,
          variant: ProductVariantBody(
            stock: stockChanged ? (current.stock ?? 0) : null,
            imagePaths: imageChanged
                ? _variantImagePaths(hex, firstImageUrl)
                : null,
          ),
        ),
      );
      final error = result.fold(
        (e) => e.apiErrorModel.errorMessage ?? 'Failed to update variant',
        (_) => null,
      );
      if (error != null) return error;
    }

    // Variant deletion is index-based. Delete from highest to lowest so an
    // earlier removal cannot shift the index of a later variant.
    for (final index in toDeleteIndexes) {
      final result = await _repo.deleteVariant(
        DeleteVariantRequestModel(productId: productId, variantIndex: index),
      );
      final error = result.fold(
        (e) => e.apiErrorModel.errorMessage ?? 'Failed to delete variant',
        (_) => null,
      );
      if (error != null) return error;
    }

    // Keep the snapshot in actual backend order: retained originals keep their
    // relative position and new variants are appended by the create endpoint.
    // The working UI order may differ after a vendor deselects and reselects an
    // option, so copying [variants] here would corrupt future index requests.
    _originalVariants = [
      for (final original in _originalVariants)
        if (variants.any((variant) => sameCombo(variant, original)))
          variants.firstWhere((variant) => sameCombo(variant, original)),
      ...toCreate,
    ];
    return null;
  }

  String? _variantColor(ProductVariantModel variant) {
    final existing = variant.color?.trim();
    if (existing != null && existing.isNotEmpty) return existing;
    final hex = variant.colorHex?.trim();
    return hex == null || hex.isEmpty ? null : colorNameForHex(hex);
  }

  /// Builds the bilingual `BrandName` envelope from EN/AR inputs, omitting any
  /// empty locale. Returns null when both are empty (caller omits the field).
  /// Each locale mirrors the value into both `name` and `description`.
  BrandName? _buildLocalizedName(String en, String ar) {
    final enLocale = en.isEmpty
        ? null
        : BrandNameLocale(name: en, description: en);
    final arLocale = ar.isEmpty
        ? null
        : BrandNameLocale(name: ar, description: ar);
    if (enLocale == null && arLocale == null) return null;
    return BrandName(en: enLocale, ar: arLocale);
  }

  Future<void> deleteProduct(String productId) async {
    emit(const ProductsState.deleteLoading());

    final result = await _repo.deleteProduct(productId);

    result.fold(
      (error) => emit(
        ProductsState.deleteError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to delete product',
        ),
      ),
      (_) {
        emit(const ProductsState.deleteSuccess());
        productsPagingController.refresh();
      },
    );
  }

  Future<String?> _uploadWithRetry(XFile image) async {
    for (int attempt = 0; attempt < 2; attempt++) {
      final result = await _repo.uploadImage(image);
      final url = result.fold((_) => null, (data) => data.url);
      if (url != null) return url;
    }
    return null;
  }

  Future<String?> _uploadSizeGuideWithRetry(XFile file) async {
    for (int attempt = 0; attempt < 2; attempt++) {
      final result = await _repo.uploadSizeGuide(file);
      final url = result.fold((_) => null, (data) => data.url);
      if (url != null) return url;
    }
    return null;
  }

  /// "Generate with AI": draft a description from the product title + an image.
  /// Needs an image URL — uses an already-uploaded one if present, else uploads
  /// the given [pendingImage] first (create mode has no URL until save). The
  /// backend still returns a text-only draft if no usable image resolves, so a
  /// missing image is not fatal. On success emits [ProductsAiDescriptionSuccess]
  /// with the draft text; the screen fills the description field.
  /// One-tap "Generate with AI": uploads pending picks if needed, sends the
  /// product photo(s) + optional typed title to the backend, and fills the form
  /// (name if empty, description, colors, sizes, category if matched). Title is
  /// OPTIONAL — Gemini infers a name from the image. Non-blocking on failure.
  Future<void> autofillFromImages({
    List<XFile> pendingImages = const [],
  }) async {
    emit(const ProductsState.aiAutofillLoading());

    // Resolve images to send to Gemini WITHOUT uploading anything to storage and
    // WITHOUT touching the visible image lists. Already-persisted images (edit
    // mode) go as their real URLs; freshly-picked images go as inline base64
    // `data:` URLs read straight from bytes. Nothing is written to the backend on
    // Generate — the real, single upload happens only on Save (see [saveProduct],
    // which uploads `pendingImages`). This keeps the vendor's exact thumbnails
    // unchanged (no duplicates, no orphan uploads).
    final imageUrlsForAi = <String>[...uploadedImageUrls];
    for (final img in pendingImages) {
      final bytes = await img.readAsBytes();
      final mime = (img.mimeType?.isNotEmpty ?? false)
          ? img.mimeType!
          : 'image/jpeg';
      imageUrlsForAi.add('data:$mime;base64,${base64Encode(bytes)}');
    }
    if (imageUrlsForAi.isEmpty) {
      emit(
        const ProductsState.aiAutofillError(
          message: 'Add at least one product image first',
        ),
      );
      return;
    }

    final title = nameController.text.trim();
    final result = await _repo.generateAutofill(
      imageUrls: imageUrlsForAi,
      title: title.isEmpty ? null : title,
    );

    result.fold(
      (error) => emit(
        ProductsState.aiAutofillError(
          message: error.apiErrorModel.errorMessage ?? 'Failed to autofill',
        ),
      ),
      (a) {
        // Name: only fill if the vendor hasn't typed one (never clobber input).
        if (nameController.text.trim().isEmpty && a.nameEn.isNotEmpty) {
          nameController.text = a.nameEn;
        }
        if (nameArController.text.trim().isEmpty && a.nameAr.isNotEmpty) {
          nameArController.text = a.nameAr;
        }
        // Description (EN + AR): fill each if empty. AR is optional to save but
        // still pre-filled when the model returns it.
        if (descriptionController.text.trim().isEmpty &&
            a.descriptionEn.isNotEmpty) {
          descriptionController.text = a.descriptionEn;
        }
        if (descriptionArController.text.trim().isEmpty &&
            a.descriptionAr.isNotEmpty) {
          descriptionArController.text = a.descriptionAr;
        }
        // Colors: add each suggested hex (kept selected).
        for (final c in a.colors) {
          final hex = (c.hex ?? '').trim();
          if (hex.isNotEmpty) addCustomColor(hex);
        }
        // Sizes: select each suggested size we support.
        for (final s in a.sizes) {
          final size = s.trim().toUpperCase();
          if (size.isNotEmpty && !selectedSizes.contains(size)) {
            selectedSizes.add(size);
          }
        }
        // Category: best-effort match of the hint against loaded subcategories.
        if (a.categoryHint.trim().isNotEmpty && _subcategories.isNotEmpty) {
          final hint = a.categoryHint.trim().toLowerCase();
          for (final sub in _subcategories) {
            if ((sub.content ?? '').trim().toLowerCase() == hint) {
              selectedCategoryId = sub.id;
              break;
            }
          }
        }
        // Bump the images/variants revision so colour/size chips repaint.
        _emitVariantsChanged();
        emit(const ProductsState.aiAutofillSuccess());
      },
    );
  }

  Future<void> generateAiDescription({XFile? pendingImage}) async {
    final title = nameController.text.trim();
    if (title.isEmpty) {
      emit(
        const ProductsState.aiDescriptionError(
          message: 'Enter a product name first',
        ),
      );
      return;
    }

    emit(const ProductsState.aiDescriptionLoading());

    // Resolve an image URL: prefer an already-uploaded one, else upload the
    // pending pick now so Gemini can see the image.
    String? imageUrl = uploadedImageUrls.isNotEmpty
        ? uploadedImageUrls.first
        : null;
    if (imageUrl == null && pendingImage != null) {
      imageUrl = await _uploadWithRetry(pendingImage);
      // Keep the freshly-uploaded url so Save doesn't re-upload the same file.
      if (imageUrl != null) {
        uploadedImageUrls = [...uploadedImageUrls, imageUrl];
      }
    }

    if (imageUrl == null) {
      emit(
        const ProductsState.aiDescriptionError(
          message: 'Add a product image first',
        ),
      );
      return;
    }

    final result = await _repo.generateAiDescription(
      imageUrl: imageUrl,
      title: title,
    );
    result.fold(
      (error) => emit(
        ProductsState.aiDescriptionError(
          message:
              error.apiErrorModel.errorMessage ??
              'Failed to generate description',
        ),
      ),
      (description) {
        if (description.trim().isEmpty) {
          emit(
            const ProductsState.aiDescriptionError(
              message: 'No description generated — try again',
            ),
          );
          return;
        }
        descriptionController.text = description.trim();
        emit(ProductsState.aiDescriptionSuccess(description.trim()));
      },
    );
  }

  @override
  Future<void> close() {
    nameController.dispose();
    nameArController.dispose();
    priceController.dispose();
    oldPriceController.dispose();
    stockController.dispose();
    lowStockThresholdController.dispose();
    descriptionController.dispose();
    descriptionArController.dispose();
    deliveryNotesController.dispose();
    minOrderQtyController.dispose();
    maxOrderQtyController.dispose();
    productsPagingController.dispose();
    return super.close();
  }
}
