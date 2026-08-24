import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/helpers/image_url_helper.dart';
import 'package:labees/core/network/api_constants.dart';

void main() {
  const host = ApiConstants.imageBaseUrl;
  const serve = '/api/v1/files/serve/';

  test('rehosts a serve URL baked with a stale host onto the current host', () {
    final url = ImageHelper.getFullImageUrl(
      'http://192.168.1.99:3001${serve}products/a.png',
    );
    expect(url, '$host${serve}products/a.png');
  });

  test('rehosts a bare relative serve path onto the current host', () {
    expect(ImageHelper.getFullImageUrl('${serve}b.png'), '$host${serve}b.png');
  });

  test('leaves an external URL untouched', () {
    const pexels = 'https://images.pexels.com/photos/1/x.jpeg';
    expect(ImageHelper.getFullImageUrl(pexels), pexels);
  });

  test('recovers an external URL accidentally appended to an API prefix', () {
    const pexels = 'https://images.pexels.com/photos/2533266/photo.jpeg';
    expect(ImageHelper.getFullImageUrl('/api/v1$pexels'), pexels);
  });

  test('leaves bundled asset paths available to Image.asset', () {
    const asset = 'assets/images/catalog/women-03.webp';
    expect(ImageHelper.getFullImageUrl(asset), asset);
  });

  test('empty / null path returns empty', () {
    expect(ImageHelper.getFullImageUrl(null), '');
    expect(ImageHelper.getFullImageUrl(''), '');
  });
}
