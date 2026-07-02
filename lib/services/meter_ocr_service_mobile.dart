import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class MeterOcrService {
  Future<String?> extractReadingFromImagePath(String imagePath) {
    return extractReadingFromImage(File(imagePath));
  }

  Future<String?> extractReadingFromImage(File imageFile) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await recognizer.processImage(inputImage);
      return extractBestReadingFromText(recognizedText.text);
    } finally {
      await recognizer.close();
    }
  }

  static String? extractBestReadingFromText(String text) {
    return _MeterReadingExtractor.extractBestReadingFromText(text);
  }
}

class _MeterReadingExtractor {
  static String? extractBestReadingFromText(String text) {
    final normalized = _normalizeText(text);
    final candidates = <_ReadingCandidate>[];

    final decimalTrimmed = normalized.replaceAllMapped(
      RegExp(r'(\d[\d\s,]*\d|\d)\.\s*\d+'),
      (match) => match.group(1) ?? '',
    );

    _collectCandidates(decimalTrimmed, candidates);
    for (final line in decimalTrimmed.split(RegExp(r'[\r\n]+'))) {
      _collectCandidates(line, candidates, line: line);
    }

    if (candidates.isEmpty) return null;

    candidates.sort((a, b) => b.score.compareTo(a.score));
    final best = candidates.first;
    if (best.value.length < 4 &&
        candidates.any((item) => item.value.length >= 4)) {
      return candidates.firstWhere((item) => item.value.length >= 4).value;
    }
    return best.value.length >= 3 ? best.value : null;
  }

  static void _collectCandidates(
    String text,
    List<_ReadingCandidate> candidates, {
    String? line,
  }) {
    final spacedNumberPattern = RegExp(r'(?<!\d)\d(?:[\s,-]*\d){2,}(?!\d)');
    for (final match in spacedNumberPattern.allMatches(text)) {
      final raw = match.group(0) ?? '';
      final digits = raw.replaceAll(RegExp(r'\D'), '');
      _addCandidate(digits, raw, candidates, line: line);
    }

    final compactNumberPattern = RegExp(r'(?<!\d)\d{2,}(?!\d)');
    for (final match in compactNumberPattern.allMatches(text)) {
      final raw = match.group(0) ?? '';
      _addCandidate(raw, raw, candidates, line: line);
    }
  }

  static void _addCandidate(
    String value,
    String raw,
    List<_ReadingCandidate> candidates, {
    String? line,
  }) {
    if (value.isEmpty) return;
    if (candidates.any((item) => item.value == value)) return;
    candidates.add(_ReadingCandidate(value, _score(value, raw, line)));
  }

  static int _score(String value, String raw, String? line) {
    final length = value.length;
    var score = 0;

    if (length == 5 || length == 6) {
      score += 120;
    } else if (length == 4) {
      score += 75;
    } else if (length == 7) {
      score += 45;
    } else if (length == 3) {
      score += 15;
    } else if (length < 3) {
      score -= 50;
    } else {
      score += 10;
    }

    if (raw.contains(RegExp(r'\s')) && length >= 5 && length <= 6) score += 10;
    if (value.startsWith('0')) score -= 8;
    if (RegExp(r'^(19|20)\d{2}$').hasMatch(value)) score -= 30;
    if (line != null &&
        RegExp(r'kwh|unit|reading', caseSensitive: false).hasMatch(line)) {
      score += 8;
    }
    if (length > 6) score -= (length - 6) * 10;

    return score;
  }

  static String _normalizeText(String text) {
    const replacements = {
      '۰': '0',
      '۱': '1',
      '۲': '2',
      '۳': '3',
      '۴': '4',
      '۵': '5',
      '۶': '6',
      '۷': '7',
      '۸': '8',
      '۹': '9',
      '٠': '0',
      '١': '1',
      '٢': '2',
      '٣': '3',
      '٤': '4',
      '٥': '5',
      '٦': '6',
      '٧': '7',
      '٨': '8',
      '٩': '9',
      'O': '0',
      'o': '0',
      'I': '1',
      'l': '1',
    };

    var result = text;
    replacements.forEach((source, target) {
      result = result.replaceAll(source, target);
    });
    return result;
  }
}

class _ReadingCandidate {
  const _ReadingCandidate(this.value, this.score);

  final String value;
  final int score;
}
