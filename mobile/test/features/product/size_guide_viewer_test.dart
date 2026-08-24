import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/product/presentation/widgets/size_guide_button.dart';

void main() {
  test('detects PDF size guides without treating image guides as PDFs', () {
    expect(
      isPdfSizeGuideUrl(
        'https://api.example.com/files/serve/size-guides/shoes.PDF?token=1',
      ),
      isTrue,
    );
    expect(
      isPdfSizeGuideUrl(
        'https://api.example.com/files/serve/size-guides/shoes.webp',
      ),
      isFalse,
    );
  });
}
