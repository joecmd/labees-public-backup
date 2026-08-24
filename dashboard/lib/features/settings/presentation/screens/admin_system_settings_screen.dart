import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/settings/data/models/admin_settings_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_settings_request_model.dart';
import 'package:labees_dashboard/features/settings/presentation/cubits/settings_cubit.dart';
import 'package:labees_dashboard/features/settings/presentation/cubits/settings_state.dart';

class AdminSystemSettingsScreen extends StatefulWidget {
  const AdminSystemSettingsScreen({super.key});

  static const String routePath = '/admin/system-settings';

  @override
  State<AdminSystemSettingsScreen> createState() =>
      _AdminSystemSettingsScreenState();
}

class _AdminSystemSettingsScreenState
    extends State<AdminSystemSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shippingController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  DateTime? _updatedAt;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsCubit>().fetchSettings();
    });
  }

  @override
  void dispose() {
    _shippingController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _populate(AdminSettingsModel settings) {
    _shippingController.text = _number(settings.shippingFee);
    _phoneController.text = settings.supportPhone;
    _emailController.text = settings.supportEmail;
    _updatedAt = settings.updatedAt;
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (_, current) =>
          current is SettingsFetchSuccess ||
          current is SettingsUpdateSuccess ||
          current is SettingsUpdateError,
      listener: (context, state) {
        state.whenOrNull(
          settingsSuccess: (settings) => setState(() => _populate(settings)),
          updateSuccess: (settings) {
            setState(() => _populate(settings));
            AppNotifications.showSuccess(
              context,
              'system_settings.saved'.tr(),
            );
          },
          updateError: (message) =>
              AppNotifications.showError(context, message),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 980.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'system_settings.title'.tr(),
                  style: TextStyles.cairo22DarkBlueBold,
                ),
                Gap(4.h),
                Text(
                  'system_settings.subtitle'.tr(),
                  style: TextStyles.cairo14greyBlueRegular,
                ),
                Gap(18.h),
                _settingsContent(),
                Gap(16.h),
                _unavailableModules(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _settingsContent() => BlocBuilder<SettingsCubit, SettingsState>(
    buildWhen: (_, current) =>
        current is SettingsFetchLoading ||
        current is SettingsFetchSuccess ||
        current is SettingsFetchError ||
        current is SettingsUpdateLoading ||
        current is SettingsUpdateSuccess ||
        current is SettingsUpdateError,
    builder: (context, state) {
      if (state is SettingsFetchLoading && !_initialized) {
        return const Center(child: CircularProgressIndicator());
      }
      if (state is SettingsFetchError && !_initialized) {
        return ErrorRetryWidget(
          message: state.message,
          onRetry: context.read<SettingsCubit>().fetchSettings,
        );
      }
      final saving = state is SettingsUpdateLoading;
      return _form(saving);
    },
  );

  Widget _form(bool saving) => Form(
    key: _formKey,
    child: Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            Icons.local_shipping_outlined,
            'system_settings.order_pricing'.tr(),
          ),
          Gap(6.h),
          Text(
            'system_settings.order_pricing_hint'.tr(),
            style: TextStyles.cairo12greyBlueRegular,
          ),
          Gap(14.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 620;
              final fields = [
                _numberField(
                  controller: _shippingController,
                  label: 'system_settings.shipping_fee'.tr(),
                  suffix: 'system_settings.qar'.tr(),
                ),
              ];
              if (narrow) {
                return Column(
                  children: fields
                      .expand((field) => [field, Gap(10.h)])
                      .toList(),
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: fields
                    .expand((field) => [Expanded(child: field), Gap(10.w)])
                    .toList()
                  ..removeLast(),
              );
            },
          ),
          Gap(18.h),
          _sectionTitle(
            Icons.support_agent_outlined,
            'system_settings.support_contact'.tr(),
          ),
          Gap(14.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final phone = AppTextFormField(
                hintText: 'system_settings.support_phone'.tr(),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isNotEmpty && text.length < 5) {
                    return 'system_settings.valid_phone'.tr();
                  }
                  return null;
                },
              );
              final email = AppTextFormField(
                hintText: 'system_settings.support_email'.tr(),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isNotEmpty &&
                      !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(text)) {
                    return 'system_settings.valid_email'.tr();
                  }
                  return null;
                },
              );
              if (constraints.maxWidth < 620) {
                return Column(children: [phone, Gap(10.h), email]);
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: phone),
                  Gap(10.w),
                  Expanded(child: email),
                ],
              );
            },
          ),
          Gap(18.h),
          Row(
            children: [
              if (_updatedAt != null)
                Expanded(
                  child: Text(
                    '${'system_settings.last_updated'.tr()}: ${DateFormat.yMMMd().add_jm().format(_updatedAt!.toLocal())}',
                    style: TextStyles.cairo12greyBlueRegular,
                  ),
                )
              else
                const Spacer(),
              AppTextButton(
                text: 'system_settings.save'.tr(),
                prefixIcon: const Icon(Icons.save_outlined, color: Colors.white),
                isLoading: saving,
                buttonMinSize: const Size(0, 44),
                onPressed: saving ? null : _save,
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String suffix,
  }) => AppTextFormField(
    hintText: label,
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    suffixWidget: Padding(
      padding: EdgeInsetsDirectional.only(end: 12.w),
      child: Center(
        widthFactor: 1,
        child: Text(suffix, style: TextStyles.cairo12DarkBlueRegular),
      ),
    ),
    validator: (value) {
      final number = double.tryParse(value?.trim() ?? '');
      if (number == null || number <= 0) {
        return 'system_settings.positive_shipping'.tr();
      }
      return null;
    },
  );

  Widget _sectionTitle(IconData icon, String title) => Row(
    children: [
      Icon(icon, size: 19.sp, color: AppColors.mainDarkBlueColor),
      Gap(7.w),
      Text(title, style: TextStyles.cairo16DarkBlueMedium),
    ],
  );

  Widget _unavailableModules() => Container(
    padding: EdgeInsets.all(16.w),
    decoration: BoxDecoration(
      color: AppColors.offWhiteColor,
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline,
          size: 20.sp,
          color: AppColors.greyBlueColor,
        ),
        Gap(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'system_settings.unavailable'.tr(),
                style: TextStyles.cairo14DarkBlueBold,
              ),
              Gap(3.h),
              Text(
                'system_settings.unavailable_hint'.tr(),
                style: TextStyles.cairo12greyBlueRegular,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<SettingsCubit>().updateSettings(
      UpdateSettingsRequestModel(
        shippingFee: double.parse(_shippingController.text.trim()),
        supportPhone: _phoneController.text.trim(),
        supportEmail: _emailController.text.trim(),
      ),
    );
  }

  String _number(double value) => value == value.truncateToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}
