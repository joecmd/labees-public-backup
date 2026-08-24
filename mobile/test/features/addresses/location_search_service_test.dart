import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/addresses/data/services/location_search_service.dart';

void main() {
  test('Nominatim result parses coordinates and display label', () {
    final result = LocationSearchResult.fromJson({
      'lat': '25.3298300',
      'lon': '51.3504200',
      'display_name': 'Mall of Qatar, Al Rayyan, Qatar',
    });

    expect(result.latitude, 25.32983);
    expect(result.longitude, 51.35042);
    expect(result.displayName, 'Mall of Qatar, Al Rayyan, Qatar');
  });
}
