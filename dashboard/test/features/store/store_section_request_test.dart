import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/features/store/data/models/update_brand_request_model.dart';

void main() {
  test(
    'empty categoryIds is serialized so the final store section can be removed',
    () {
      const request = UpdateBrandRequestModel(categoryIds: <String>[]);

      expect(request.toJson(), containsPair('categoryIds', <String>[]));
    },
  );
}
