import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class DraftOcrResult {
  const DraftOcrResult({
    required this.imagePath,
    required this.imageSha256,
    required this.rawOcrText,
    required this.parsedReading,
    required this.confidence,
  });

  final String imagePath;
  final String imageSha256;
  final String rawOcrText;
  final double? parsedReading;
  final int confidence;
}

class DraftOcrParse {
  const DraftOcrParse({
    required this.reading,
    required this.confidence,
  });

  final double? reading;
  final int confidence;
}

class DraftOcrService {
  const DraftOcrService();

  Future<DraftOcrResult> analyzeImage(String imagePath) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final digest = sha256.convert(bytes).toString();

    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final recognized = await recognizer.processImage(inputImage);
      final rawText = recognized.text.trim();

      double? bestReading;
      int bestConfidence = 0;
      double bestScore = -1;

      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          final parsed = extractReadingFromText(line.text);
          if (parsed.reading != null) {
            final box = line.boundingBox;
            final score = (box.height * 2.0) + (box.bottom * 0.1);
            if (score > bestScore) {
              bestScore = score;
              bestReading = parsed.reading;
              bestConfidence = parsed.confidence;
            }
          }
        }
      }

      if (bestReading == null) {
        final fallback = extractReadingFromText(rawText);
        bestReading = fallback.reading;
        bestConfidence = fallback.confidence;
      }

      return DraftOcrResult(
        imagePath: imagePath,
        imageSha256: digest,
        rawOcrText: rawText,
        parsedReading: bestReading,
        confidence: bestConfidence,
      );
    } finally {
      await recognizer.close();
    }
  }

  static DraftOcrParse extractReadingFromText(String rawText) {
    if (rawText.trim().isEmpty) {
      return const DraftOcrParse(reading: null, confidence: 0);
    }

    final normalized = rawText
        .replaceAll(',', '.')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    final decimalMatches = RegExp(r'\b(\d{1,2}\.\d{1,2})\b')
        .allMatches(normalized)
        .map((m) => double.tryParse(m.group(1)!))
        .whereType<double>()
        .where((v) => v >= 0.5 && v <= 25.0)
        .toList();

    if (decimalMatches.isNotEmpty) {
      final value = double.parse(decimalMatches.first.toStringAsFixed(2));
      return DraftOcrParse(reading: value, confidence: 94);
    }

    final meterMarkMatch = RegExp(
      r'\b(\d{1,2})\s*[mM]\s*(?:0?(\d))?\b',
    ).firstMatch(normalized);

    if (meterMarkMatch != null) {
      final meters = int.tryParse(meterMarkMatch.group(1)!);
      final decDigit = meterMarkMatch.group(2);
      if (meters != null && meters >= 1 && meters <= 25) {
        final tenths = decDigit != null ? (int.tryParse(decDigit) ?? 0) : 0;
        final value = meters + (tenths / 10.0);
        return DraftOcrParse(
          reading: double.parse(value.toStringAsFixed(2)),
          confidence: 86,
        );
      }
    }

    final compactDigits = RegExp(r'\b(\d{3,4})\b')
        .allMatches(normalized)
        .map((m) => m.group(1)!)
        .toList();
    for (final token in compactDigits) {
      final val = int.tryParse(token);
      if (val == null) continue;
      final scaled = val / 100.0;
      if (scaled >= 1.0 && scaled <= 25.0) {
        return DraftOcrParse(
          reading: double.parse(scaled.toStringAsFixed(2)),
          confidence: 78,
        );
      }
    }

    return const DraftOcrParse(reading: null, confidence: 0);
  }
}
