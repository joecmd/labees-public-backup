import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/features/discover/presentation/cubits/discover_cubit.dart';
import 'package:labees/features/discover/presentation/widgets/discover_page.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';

/// Full-screen TikTok-style outfit feed reached from the center LB tab. Swipe
/// vertically to see the next (randomly shuffled) product. Endless — the cubit
/// keeps appending fresh shuffled batches.
@RoutePage()
class DiscoverFeedScreen extends StatelessWidget implements AutoRouteWrapper {
  const DiscoverFeedScreen({super.key});
  static const String path = '/discover';

  @override
  Widget wrappedRoute(BuildContext context) {
    // ProductCubit powers the per-page favorite button; DiscoverCubit feeds the
    // scroll. Both from getIt.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ProductCubit>()),
        BlocProvider(create: (_) => getIt<DiscoverCubit>()..start()),
      ],
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocBuilder<DiscoverCubit, DiscoverState>(
        builder: (context, state) {
          switch (state.status) {
            case DiscoverStatus.loading:
              // White branded loader instead of a black flash while the first
              // batch loads.
              return Container(
                color: AppColors.whiteColor,
                alignment: Alignment.center,
                child: CircularProgressIndicator(
                  color: AppColors.mainDarkBlueColor,
                ),
              );
            case DiscoverStatus.error:
              return _Message(
                text: state.message ?? 'Something went wrong',
                onRetry: () => context.read<DiscoverCubit>().start(),
              );
            case DiscoverStatus.empty:
              return const _Message(text: 'No products to show yet');
            case DiscoverStatus.ready:
              return PageView.builder(
                scrollDirection: Axis.vertical,
                itemCount: state.products.length,
                onPageChanged: (index) =>
                    context.read<DiscoverCubit>().maybeLoadMore(index),
                itemBuilder: (context, index) {
                  return DiscoverPage(product: state.products[index]);
                },
              );
          }
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(color: Colors.white, fontSize: 15.sp),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            SizedBox(height: 16.h),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.mainDarkBlueColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}
