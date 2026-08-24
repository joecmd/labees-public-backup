import 'package:flutter/material.dart';

class AppLanguages {
  static const english = Locale('en');
  static const arabic = Locale('ar');

  static List<Locale> get supportedLocales => [english, arabic];

  static String getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return "English";
      case 'ar':
        return "العربية";
      default:
        return '';
    }
  }

  static Locale getLanguageLocale(String languageCode) {
    switch (languageCode) {
      case 'en':
        return english;
      case 'ar':
        return arabic;
      default:
        return english;
    }
  }
}