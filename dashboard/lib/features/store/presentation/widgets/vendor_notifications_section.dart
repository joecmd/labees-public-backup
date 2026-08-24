import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/profile/data/models/notification_preferences_model.dart';
import 'package:labees_dashboard/features/profile/data/models/update_profile_request_model.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';

/// Self-contained vendor notifications settings section, embedded in the Edit
/// Store Profile screen. Uses its OWN [ProfileCubit] provider (separate from the
/// screen's StoreCubit) so it can fetch + persist `notificationPreferences` via
/// `PUT /users/profile` without touching the store-save flow. Toggle state is
/// local (`setState`) per Constitution VII; a dedicated Save button persists.
class VendorNotificationsSection extends StatelessWidget {
  const VendorNotificationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>.value(
      value: GetIt.instance<ProfileCubit>()..fetchProfile(),
      child: const _NotificationsView(),
    );
  }
}

/// One toggle row (title + description + switch), mirrors the design reference.
class _ToggleSpec {
  final String key;
  final String title;
  final String description;
  const _ToggleSpec(this.key, this.title, this.description);
}

const List<_ToggleSpec> _specs = [
  _ToggleSpec(
    'newOrder',
    'New Order Received',
    'Get alerted the moment a new order is placed, including items, total, and delivery method.',
  ),
  _ToggleSpec(
    'orderCancelled',
    'Order Cancelled',
    'Be notified when an order is cancelled (by you or the buyer), with reason and affected items.',
  ),
  _ToggleSpec(
    'customOrder',
    'Custom Order Placed',
    'Receive a notice when a customer submits a custom order request, including specs and due date.',
  ),
  _ToggleSpec(
    'refundRequest',
    'Refund Request Initiated',
    'Get a prompt when a buyer requests a refund, with order ID and next steps required.',
  ),
  _ToggleSpec(
    'productListingStatus',
    'Product Listing Status Updated',
    'Know when a product is approved, rejected, or moved between draft/active/hidden.',
  ),
  _ToggleSpec(
    'paymentScheduled',
    'Payment Scheduled',
    'Heads-up when a payout is scheduled, showing amount, date, and orders included.',
  ),
  _ToggleSpec(
    'paymentCompleted',
    'Payment Completed',
    'Confirmation that your payout was sent, with transaction reference and breakdown.',
  ),
  _ToggleSpec(
    'newReview',
    'New Review Received',
    'Alert when a buyer leaves a rating or review, including stars and comment preview.',
  ),
  _ToggleSpec(
    'weeklySummary',
    'Weekly Performance Summary',
    'A weekly snapshot of sales, orders, traffic, and returns.',
  ),
  _ToggleSpec(
    'monthlySummary',
    'Monthly Performance Summary',
    'A monthly report with trends, bestsellers, and improvement tips.',
  ),
];

class _NotificationsView extends StatefulWidget {
  const _NotificationsView();

  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  // Local toggle state keyed by preference name. Defaults to true (matches the
  // backend defaults) until the profile fetch fills real values.
  final Map<String, bool> _values = {for (final s in _specs) s.key: true};
  bool _loaded = false;

  void _applyPrefs(NotificationPreferences? prefs) {
    if (prefs == null) return;
    final json = prefs.toJson();
    setState(() {
      for (final s in _specs) {
        if (json[s.key] is bool) _values[s.key] = json[s.key] as bool;
      }
      _loaded = true;
    });
  }

  void _save() {
    context.read<ProfileCubit>().updateProfile(
      UpdateProfileRequestModel(
        notificationPreferences: NotificationPreferences.fromJson(
          Map<String, dynamic>.from(_values),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (_, c) =>
          c is ProfileFetchSuccess ||
          c is ProfileUpdateSuccess ||
          c is ProfileUpdateError,
      listener: (context, state) {
        state.whenOrNull(
          profileSuccess: (profile) =>
              _applyPrefs(profile.notificationPreferences),
          updateSuccess: (profile) {
            _applyPrefs(profile.notificationPreferences);
            AppNotifications.showSuccess(
              context,
              'Notification settings saved',
            );
          },
          updateError: (message) =>
              AppNotifications.showError(context, message),
        );
      },
      builder: (context, state) {
        final isSaving = state is ProfileUpdateLoading;
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(32.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30.r),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 4,
                spreadRadius: 2,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifications',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.changa,
                  fontSize: 25.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
              Gap(4.h),
              Text(
                'Customize your alerts — get only the updates you care about, '
                'exactly when you want them.',
                style: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 14.sp,
                  fontWeight: FontWeightHelper.regular,
                  color: AppColors.greyBlueColor,
                ),
              ),
              Gap(16.h),
              if (!_loaded && state is ProfileFetchLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(
                      color: AppColors.mainDarkBlueColor,
                    ),
                  ),
                )
              else
                ..._specs.map(_toggleRow),
              Gap(20.h),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: isSaving
                    ? const CircularProgressIndicator(
                        color: AppColors.mainDarkBlueColor,
                      )
                    : AppTextButton(
                        text: 'Save Notifications',
                        onPressed: _save,
                        buttonMinSize: const Size(0, 0),
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 12.h,
                        ),
                        borderRadius: 10.r,
                        textStyle: TextStyle(
                          fontFamily: FontFamilyHelper.cairo,
                          fontSize: 16.sp,
                          fontWeight: FontWeightHelper.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _toggleRow(_ToggleSpec spec) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spec.title,
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 15.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                Gap(2.h),
                Text(
                  spec.description,
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 13.sp,
                    fontWeight: FontWeightHelper.regular,
                    color: AppColors.greyBlueColor,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _values[spec.key] ?? true,
            activeThumbColor: AppColors.mainDarkBlueColor,
            onChanged: (v) => setState(() => _values[spec.key] = v),
          ),
        ],
      ),
    );
  }
}
