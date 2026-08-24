import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_model.dart';
import 'package:labees_dashboard/features/coupons/presentation/cubits/coupons_cubit.dart';
import 'package:labees_dashboard/features/coupons/presentation/cubits/coupons_state.dart';
import 'package:labees_dashboard/features/coupons/presentation/screens/coupon_form_screen.dart';

class CouponsListScreen extends StatelessWidget {
  static const String routePath = '/vendor/coupons';

  const CouponsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.instance<CouponsCubit>()..loadCoupons(),
      child: const _CouponsView(),
    );
  }
}

class _CouponsView extends StatelessWidget {
  const _CouponsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CouponsCubit, CouponsState>(
        listenWhen: (_, c) => c is CouponsSaved || c is CouponsSaveError,
        listener: (ctx, state) {
          if (state is CouponsSaved) {
            AppNotifications.showSuccess(ctx, 'Saved');
          } else if (state is CouponsSaveError) {
            AppNotifications.showError(ctx, state.message);
          }
        },
        builder: (context, state) {
          // Column + Expanded gives the content a bounded height; the header's
          // button is wrapped in a bounded box so it never demands infinite
          // width (which was crashing layout and blanking the screen).
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context),
              Expanded(child: _content(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Coupons', style: TextStyles.cairo22DarkBlueBold),
          // Bounded width — AppTextButton has minimumSize width=infinity,
          // which crashes layout when the parent isn't width-bounded.
          SizedBox(
            width: 160.w,
            child: AppTextButton(
              text: '+ New Coupon',
              onPressed: () => context.go(CouponFormScreen.routePath),
              textStyle: TextStyles.cairo14WhiteBold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, CouponsState state) {
    if (state is CouponsError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Failed to load coupons',
                style: TextStyle(fontSize: 16, color: Colors.black)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.read<CouponsCubit>().loadCoupons(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (state is CouponsSuccess) {
      final coupons = state.coupons;
      if (coupons.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🏷️', style: TextStyle(fontSize: 40)),
              const SizedBox(height: 12),
              const Text('No coupons yet',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF263141))),
              const SizedBox(height: 6),
              const Text('Create your first coupon to start driving sales.',
                  style: TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mainDarkBlueColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => context.go(CouponFormScreen.routePath),
                child: const Text('Create First Coupon'),
              ),
            ],
          ),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        itemCount: coupons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) => _couponCard(ctx, coupons[i]),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }

  String _discountLabel(CouponModel c) {
    switch (c.discountType) {
      case 'percentage':
        return '${c.value}% off';
      case 'fixed':
        return '${c.value} QAR off';
      case 'free_shipping':
        return 'Free shipping';
      default:
        return '';
    }
  }

  Widget _couponCard(BuildContext context, CouponModel c) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border:
            Border.all(color: AppColors.greyBlueColor.withValues(alpha: 0.2)),
      ),
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(c.name, style: TextStyles.cairo16BlackBold),
                    Gap(8.w),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: c.isActive
                            ? Colors.green.withValues(alpha: 0.15)
                            : AppColors.greyBlueColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        c.isActive ? 'Active' : 'Inactive',
                        style: TextStyles.cairo14greyBlueRegular,
                      ),
                    ),
                  ],
                ),
                Gap(4.h),
                Text(
                  '${c.code}  ·  ${_discountLabel(c)}',
                  style: TextStyles.cairo14greyBlueRegular,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit, color: AppColors.mainDarkBlueColor),
            onPressed: () =>
                context.go(CouponFormScreen.routePath, extra: c),
          ),
          IconButton(
            icon: Icon(Icons.delete, color: AppColors.redColor),
            onPressed: () => _confirmDelete(context, c.id),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    final cubit = context.read<CouponsCubit>();
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Delete coupon?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              cubit.deleteCoupon(id);
            },
            child: Text('Delete', style: TextStyle(color: AppColors.redColor)),
          ),
        ],
      ),
    );
  }
}
