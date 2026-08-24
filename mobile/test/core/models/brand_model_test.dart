import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/models/brand_model.dart';

void main() {
  test('brand image falls back from logo to image and then cover', () {
    expect(
      BrandModel(
        logoUrl: ' logo.png ',
        imageUrl: 'image.png',
        coverUrl: 'cover.png',
      ).displayImageUrl,
      'logo.png',
    );
    expect(
      BrandModel(imageUrl: 'image.png', coverUrl: 'cover.png').displayImageUrl,
      'image.png',
    );
    expect(BrandModel(coverUrl: 'cover.png').displayImageUrl, 'cover.png');
    expect(BrandModel().displayImageUrl, isEmpty);
  });
}
