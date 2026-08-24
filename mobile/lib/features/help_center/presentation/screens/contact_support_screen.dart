import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_setting_tile.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/error_retry_widget.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';
import 'package:labees/features/help_center/presentation/screens/faq_screen.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class ContactSupportScreen extends StatelessWidget implements AutoRouteWrapper {
  const ContactSupportScreen({super.key});
  static const String path = '/contact-support';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<HelpCenterCubit>()..loadContactInfo(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabeesAppBar(
                title: context.tr(LocaleKeys.help_center_contact_support_title),
              ),
              Text(
                context.tr(LocaleKeys.help_center_contact_support_header),
                style: TextStyles.cairo18DarkBlueBold,
              ),
              Gap(12.h),
              BlocBuilder<HelpCenterCubit, HelpCenterState>(
                buildWhen: (previous, current) => current.maybeWhen(
                  contactInfoLoading: () => true,
                  contactInfoError: (_) => true,
                  contactInfoSuccess: (_) => true,
                  orElse: () => false,
                ),
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () => const SizedBox.shrink(),
                    contactInfoLoading: () => Center(
                      child: CircularProgressIndicator(
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                    contactInfoError: (message) => ErrorRetryWidget(
                      message: message,
                      onRetry: () =>
                          context.read<HelpCenterCubit>().loadContactInfo(),
                    ),
                    contactInfoSuccess: (contactInfo) => Column(
                      children: [
                        AppSettingTile(
                          icon: Icons.phone_outlined,
                          title: context.tr(LocaleKeys.help_center_call_us),
                          subtitle: contactInfo.phoneWorkingHours,
                          onTap: () => launchUrl(
                            Uri(scheme: 'tel', path: contactInfo.phone),
                          ),
                        ),
                        AppSettingTile(
                          icon: Icons.email_outlined,
                          title: context.tr(
                            LocaleKeys.help_center_email_support,
                          ),
                          subtitle: contactInfo.emailResponseTime,
                          onTap: () => launchUrl(
                            Uri(scheme: 'mailto', path: contactInfo.email),
                          ),
                        ),
                        AppSettingTile(
                          icon: FontAwesomeIcons.whatsapp,
                          title: context.tr(
                            LocaleKeys.help_center_whatsapp_support,
                          ),
                          subtitle: contactInfo.whatsappAvailability,
                          onTap: () {
                            final digits = contactInfo.whatsapp.replaceAll(
                              RegExp(r'\D'),
                              '',
                            );
                            launchUrl(
                              Uri.parse('https://wa.me/$digits'),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
              Gap(24.h),
              Center(
                child: AppTextButton(
                  text: context.tr(LocaleKeys.help_center_check_faq),
                  backgroundColor: AppColors.offWhiteColor,
                  textStyle: TextStyles.cairo15DarkBlueSemiBold,
                  borderRadius: 12,
                  buttonMinSize: Size(120.w, 40.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  onPressed: () => context.router.pushPath(FaqScreen.path),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
