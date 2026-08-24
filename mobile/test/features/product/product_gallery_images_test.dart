import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/widgets/app_image_carousel.dart';
import 'package:labees/features/product/domain/product_gallery_images.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

void main() {
  test('variant image does not hide the rest of the product gallery', () {
    final images = productGalleryImages(
      variantImages: ['color-blue.jpg'],
      productImages: ['main.jpg', 'back.jpg', 'detail.jpg'],
    );

    expect(images, ['color-blue.jpg', 'main.jpg', 'back.jpg', 'detail.jpg']);
  });

  test('fallback variant image is de-duplicated', () {
    final images = productGalleryImages(
      variantImages: ['main.jpg'],
      productImages: ['main.jpg', 'back.jpg'],
    );

    expect(images, ['main.jpg', 'back.jpg']);
  });

  testWidgets('equal image content does not reset the current carousel page', (
    tester,
  ) async {
    late StateSetter rebuild;
    var images = ['first.jpg', 'second.jpg'];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return AppImageCarousel(imageUrls: List<String>.of(images));
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final pageView = tester.widget<PageView>(find.byType(PageView));
    pageView.controller!.jumpToPage(1);
    await tester.pump();
    expect(
      tester
          .widget<AnimatedSmoothIndicator>(find.byType(AnimatedSmoothIndicator))
          .activeIndex,
      1,
    );

    rebuild(() => images = List<String>.of(images));
    await tester.pump();

    expect(
      tester
          .widget<AnimatedSmoothIndicator>(find.byType(AnimatedSmoothIndicator))
          .activeIndex,
      1,
    );
  });
}
