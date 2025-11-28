import 'package:diacritic/diacritic.dart';

String normalizeText(String text) {
  String textWithoutDiacritics = removeDiacritics(text);
  String lowerText = textWithoutDiacritics.toLowerCase();
  String cleanedText = lowerText.replaceAll(RegExp(r'[^a-z\s-]'), '');
  return cleanedText.trim();
}
