import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/help_center/presentation/widgets/faq_tile.dart';

@RoutePage()
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});
  static const String path = '/faq';

  @override
  Widget build(BuildContext context) {
    final faqs = _buildFaqs(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabeesAppBar(title: context.tr(LocaleKeys.help_center_faq_screen_title)),
              // AppTextFormField(
              //   hintText: "Search for answers",
              //   preffixIcon: Icons.search,
              //   fillColor: AppColors.offWhiteColor,
              //   borderRadius: 12,
              //   enabledBorder: OutlineInputBorder(
              //     borderRadius: BorderRadius.circular(12),
              //     borderSide: BorderSide.none,
              //   ),
              //   focusedBorder: OutlineInputBorder(
              //     borderRadius: BorderRadius.circular(12),
              //     borderSide: BorderSide.none,
              //   ),
              //   validator: (_) => null,
              // ),
              // Gap(20.h),
              Expanded(
                child: ListView.separated(
                  itemCount: faqs.length,
                  separatorBuilder: (_, _) => Gap(12.h),
                  itemBuilder: (context, index) {
                    return FaqTile(
                      question: faqs[index].question,
                      answer: faqs[index].answer,
                    );
                  },
                ),
              ),
              Gap(16.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqItem {
  const _FaqItem({required this.question, required this.answer});
  final String question;
  final String answer;
}

List<_FaqItem> _buildFaqs(BuildContext context) => [
  _FaqItem(
    question: context.tr(LocaleKeys.help_center_faq_q1),
    answer: context.tr(LocaleKeys.help_center_faq_a1),
  ),
  _FaqItem(
    question: context.tr(LocaleKeys.help_center_faq_q2),
    answer: context.tr(LocaleKeys.help_center_faq_a2),
  ),
  _FaqItem(
    question: context.tr(LocaleKeys.help_center_faq_q3),
    answer: context.tr(LocaleKeys.help_center_faq_a3),
  ),
  _FaqItem(
    question: context.tr(LocaleKeys.help_center_faq_q4),
    answer: context.tr(LocaleKeys.help_center_faq_a4),
  ),
  _FaqItem(
    question: context.tr(LocaleKeys.help_center_faq_q5),
    answer: context.tr(LocaleKeys.help_center_faq_a5),
  ),
];
