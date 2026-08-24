import 'dart:convert';

import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/features/cart/data/models/cart_measurements_model.dart';

/// One line in the local guest cart (Stage 2.5). Mirrors the backend cart item
/// key {productId, variantIndex, quantity} so it maps 1:1 to POST /cart/merge.
class GuestCartItem {
  final String productId;
  final int? variantIndex;
  final CartMeasurementsModel? measurements;
  double unitPrice;
  int quantity;

  GuestCartItem({
    required this.productId,
    this.variantIndex,
    required this.quantity,
    this.unitPrice = 0,
    this.measurements,
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    if (variantIndex != null) 'variantIndex': variantIndex,
    'quantity': quantity,
    'unitPrice': unitPrice,
    if (measurements != null) 'measurements': measurements!.toJson(),
  };

  factory GuestCartItem.fromJson(Map<String, dynamic> j) => GuestCartItem(
    productId: j['productId'] as String,
    variantIndex: (j['variantIndex'] as num?)?.toInt(),
    quantity: (j['quantity'] as num?)?.toInt() ?? 1,
    unitPrice: (j['unitPrice'] as num?)?.toDouble() ?? 0,
    measurements: j['measurements'] is Map
        ? CartMeasurementsModel.fromJson(
            Map<String, dynamic>.from(j['measurements'] as Map),
          )
        : null,
  );
}

/// Device-local cart for guests (not logged in). Persisted as JSON in
/// SharedPreferences. On login/signup the items are POSTed to /cart/merge and
/// the store is cleared. Purely local — no network.
class GuestCartStore {
  GuestCartStore._();
  static final GuestCartStore instance = GuestCartStore._();

  static const String _key = 'guestCartItems';

  Future<List<GuestCartItem>> load() async {
    final raw = await SharedPrefHelper.getString(_key);
    if (raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => GuestCartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<GuestCartItem> items) async {
    await SharedPrefHelper.setData(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  /// Add (or increase quantity of) a guest cart line. Returns the live count
  /// and monetary total used by the temporary cart confirmation bar.
  Future<GuestCartSummary> addItem({
    required String productId,
    int? variantIndex,
    int quantity = 1,
    double unitPrice = 0,
    CartMeasurementsModel? measurements,
  }) async {
    final items = await load();
    final existing = measurements == null
        ? items.indexWhere(
            (i) =>
                i.measurements == null &&
                i.productId == productId &&
                i.variantIndex == variantIndex,
          )
        : -1;
    if (existing >= 0) {
      items[existing].quantity += quantity;
      // Carts saved by an older app version have no unit price. Refresh the
      // line from the product currently being added so the confirmation bar
      // shows a real total after an upgrade.
      if (unitPrice > 0) items[existing].unitPrice = unitPrice;
    } else {
      items.add(
        GuestCartItem(
          productId: productId,
          variantIndex: variantIndex,
          quantity: quantity,
          unitPrice: unitPrice,
          measurements: measurements,
        ),
      );
    }
    await _save(items);
    return GuestCartSummary(
      totalItems: items.fold<int>(0, (sum, item) => sum + item.quantity),
      grandTotal: items.fold<double>(
        0,
        (sum, item) => sum + item.quantity * item.unitPrice,
      ),
    );
  }

  /// Stable identity key for a line. Made-to-order lines are kept distinct by
  /// their measurements (mirrors [addItem], which never merges measured lines),
  /// so two lines sharing productId+variantIndex but differing measurements are
  /// addressed independently by update/remove.
  String _lineKey(
    String productId,
    int? variantIndex,
    CartMeasurementsModel? m,
  ) {
    final measurementKey = m == null ? '' : jsonEncode(m.toJson());
    return '$productId|${variantIndex ?? ''}|$measurementKey';
  }

  Future<void> updateQuantity({
    required String productId,
    int? variantIndex,
    required int quantity,
    CartMeasurementsModel? measurements,
  }) async {
    final items = await load();
    final target = _lineKey(productId, variantIndex, measurements);
    final i = items.indexWhere(
      (x) => _lineKey(x.productId, x.variantIndex, x.measurements) == target,
    );
    if (i < 0) return;
    if (quantity <= 0) {
      items.removeAt(i);
    } else {
      items[i].quantity = quantity;
    }
    await _save(items);
  }

  Future<void> removeItem({
    required String productId,
    int? variantIndex,
    CartMeasurementsModel? measurements,
  }) async {
    final items = await load();
    final target = _lineKey(productId, variantIndex, measurements);
    items.removeWhere(
      (i) => _lineKey(i.productId, i.variantIndex, i.measurements) == target,
    );
    await _save(items);
  }

  Future<int> itemCount() async {
    final items = await load();
    return items.fold<int>(0, (sum, i) => sum + i.quantity);
  }

  Future<bool> isEmpty() async => (await load()).isEmpty;

  Future<void> clear() async {
    await SharedPrefHelper.removeData(_key);
  }

  /// Payload for POST /cart/merge.
  Future<List<Map<String, dynamic>>> mergePayload() async {
    final items = await load();
    return items.map((e) => e.toJson()).toList();
  }
}

class GuestCartSummary {
  const GuestCartSummary({required this.totalItems, required this.grandTotal});

  final int totalItems;
  final double grandTotal;
}
