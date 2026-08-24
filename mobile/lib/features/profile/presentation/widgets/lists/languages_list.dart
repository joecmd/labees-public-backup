import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/localization/app_languages.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';

class LanguagesList extends StatefulWidget {
  const LanguagesList({super.key, required this.initiallySelectedLanguageCode});
  final String initiallySelectedLanguageCode;

  @override
  State<LanguagesList> createState() => _LanguagesListState();
}

class _LanguagesListState extends State<LanguagesList> {
  // String? _selectedLanguage;

  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().selectedLanguage =
        widget.initiallySelectedLanguageCode;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: RadioGroup<String>(
        groupValue: context.read<ProfileCubit>().selectedLanguage,
        onChanged: (value) {
          if (value != null) {
            setState(() {
              context.read<ProfileCubit>().selectedLanguage = value;
            });
          }
        },
        child: Column(
          children: AppLanguages.supportedLocales
              .map(
                (locale) => Row(
                  children: [
                    Radio<String>(
                      value: locale.languageCode,
                      fillColor: WidgetStatePropertyAll(
                        AppColors.mainDarkBlueColor,
                      ),
                    ),
                    Text(
                      AppLanguages.getLanguageName(locale.languageCode),
                      style: TextStyles.cairo14BlackRegular,
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

      //   children: AppLanguages.supportedLocales
      //       .map(
      //         (locale) => RadioListTile<String>(
      //           title: Text(
      //             AppLanguages.getLanguageName(locale.languageCode),
      //             style: TextStyles.cairo14BlackRegular,
      //           ),
      //           value: locale.languageCode,
      //           groupValue: _selectedLanguage,
      //           onChanged: (value) {
      //             setState(() {
      //               _selectedLanguage = value;
      //             });
      //           },
      //         ),
      //       )
      //       .toList(),
      // ),
