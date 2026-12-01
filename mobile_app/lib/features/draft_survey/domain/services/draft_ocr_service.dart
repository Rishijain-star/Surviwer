import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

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

class _RecognizedPass {
  const _RecognizedPass({
    required this.rawText,
    required this.reading,
    required this.confidence,
    required this.score,
  });

  final String rawText;
  final double? reading;
  final int confidence;
  final double score;
}

class DraftOcrService {
  const DraftOcrService();

  Future<DraftOcrResult> analyzeImage(String imagePath) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final digest = sha256.convert(bytes).toString();

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    File? enhancedFile;

    try {
      final originalRecognized = await recognizer.processImage(
        InputImage.fromFilePath(imagePath),
      );
      var bestPass = _evaluateRecognized(originalRecognized);

      // Run a second pass on a sharpened, high-contrast grayscale copy to
      // recover readings from wave/motion blur or low-contrast hull marks.
      enhancedFile = await _createEnhancedImageFile(bytes);
      if (enhancedFile != null) {
        final enhancedRecognized = await recognizer.processImage(
          InputImage.fromFilePath(enhancedFile.path),
        );
        final enhancedPass = _evaluateRecognized(enhancedRecognized);
        if (_isBetterPass(enhancedPass, bestPass)) {
          bestPass = enhancedPass;
        }
      }

      return DraftOcrResult(
        imagePath: imagePath,
        imageSha256: digest,
        rawOcrText: bestPass.rawText,
        parsedReading: bestPass.reading,
        confidence: bestPass.confidence,
      );
    } finally {
      await recognizer.close();
      if (enhancedFile != null && await enhancedFile.exists()) {
        try {
          await enhancedFile.delete();
        } catch (_) {
        }
      }
    }
  }

  _RecognizedPass _evaluateRecognized(RecognizedText recognized) {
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

    return _RecognizedPass(
      rawText: rawText,
      reading: bestReading,
      confidence: bestConfidence,
      score: bestScore,
    );
  }

  bool _isBetterPass(_RecognizedPass candidate, _RecognizedPass current) {
    if (candidate.reading == null) return false;
    if (current.reading == null) return true;
    if (candidate.confidence != current.confidence) {
      return candidate.confidence > current.confidence;
    }
    return candidate.score > current.score;
  }

  Future<File?> _createEnhancedImageFile(Uint8List bytes) async {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;

      var processed = decoded;
      if (decoded.width > 1600 || decoded.height > 1600) {
        processed = img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? 1600 : null,
          height: decoded.height > decoded.width ? 1600 : null,
        );
      }

      processed = img.grayscale(processed);
      processed = img.contrast(processed, contrast: 145);
      processed = img.convolution(
        processed,
        filter: const [0, -1, 0, -1, 5, -1, 0, -1, 0],
      );

      final outFile = File(
        '${Directory.systemTemp.path}/ocr_enhanced_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await outFile.writeAsBytes(img.encodeJpg(processed, quality: 92));
      return outFile;
    } catch (_) {
      return null;
    }
  }

  static DraftOcrParse extractReadingFromText(String rawText) {
    if (rawText.trim().isEmpty) {
      return const DraftOcrParse(reading: null, confidence: 0);
    }

    final normalized = rawText
        .replaceAll(',', '.')
        .replaceAllMapped(RegExp(r'(?<=\d\.\d?)[oO]'), (_) => '0')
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
