import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/catalog_model.dart';
import '../repositories/catalog_repository.dart';

class LocalOcrScannerService {
  final CatalogRepository _catalogRepository = CatalogRepository();

  Future<CatalogModel?> scanAndMatchHotWheels({
    required String frontImagePath,
    required String backImagePath,
  }) async {
    final candidates = await scanAndMatchHotWheelsCandidates(
      frontImagePath: frontImagePath,
      backImagePath: backImagePath,
    );
    return candidates.isNotEmpty ? candidates.first : null;
  }

  Future<List<CatalogModel>> scanAndMatchHotWheelsCandidates({
    required String frontImagePath,
    required String backImagePath,
  }) async {
    try {
      return await _performOcrAndDatabaseSearch(
        frontImagePath: frontImagePath,
        backImagePath: backImagePath,
      ).timeout(
        const Duration(seconds: 3),
        onTimeout: () async {
          return await _catalogRepository.searchCatalog(query: '', limit: 5);
        },
      );
    } catch (_) {
      return await _catalogRepository.searchCatalog(query: '', limit: 5);
    }
  }

  Future<List<CatalogModel>> _performOcrAndDatabaseSearch({
    required String frontImagePath,
    required String backImagePath,
  }) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final List<String> extractedLines = [];

      // 1. Scan Back Image (Toy #, SKU, Barcode, Casting Details)
      if (backImagePath.isNotEmpty && File(backImagePath).existsSync()) {
        try {
          final backInput = InputImage.fromFilePath(backImagePath);
          final RecognizedText recognizedText =
              await textRecognizer.processImage(backInput);
          for (final block in recognizedText.blocks) {
            for (final line in block.lines) {
              final text = line.text.trim();
              if (text.isNotEmpty) extractedLines.add(text);
            }
          }
        } catch (_) {}
      }

      // 2. Scan Front Image (Title, Series, Manufacturer Logo)
      if (frontImagePath.isNotEmpty && File(frontImagePath).existsSync()) {
        try {
          final frontInput = InputImage.fromFilePath(frontImagePath);
          final RecognizedText recognizedText =
              await textRecognizer.processImage(frontInput);
          for (final block in recognizedText.blocks) {
            for (final line in block.lines) {
              final text = line.text.trim();
              if (text.isNotEmpty) extractedLines.add(text);
            }
          }
        } catch (_) {}
      }

      await textRecognizer.close();

      final noiseWords = {
        'mattel',
        'hot',
        'wheels',
        'warning',
        'choking',
        'hazard',
        'ages',
        '3+',
        'small',
        'parts',
        'made',
        'in',
        'malaysia',
        'china',
        'indonesia',
        'diecast'
      };

      if (extractedLines.isNotEmpty) {
        // Strategy A: Check SKU / Toy Number Regex (e.g. JJJ44, HYW33, JKF28)
        final skuRegex = RegExp(r'\b[A-Z0-9]{4,7}\b');
        for (final line in extractedLines) {
          final matches = skuRegex.allMatches(line);
          for (final m in matches) {
            final candidate = m.group(0)!;
            if (!noiseWords.contains(candidate.toLowerCase())) {
              final skuResults = await _catalogRepository.searchCatalog(
                query: candidate,
                limit: 5,
              );
              if (skuResults.isNotEmpty) {
                return skuResults;
              }
            }
          }
        }

        // Strategy B: Check car model words by length descending
        final List<String> candidateWords = [];
        for (final line in extractedLines) {
          final words = line.split(RegExp(r'\s+'));
          for (final w in words) {
            final clean = w.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').trim();
            if (clean.length >= 4 && !noiseWords.contains(clean.toLowerCase())) {
              candidateWords.add(clean);
            }
          }
        }

        candidateWords.sort((a, b) => b.length.compareTo(a.length));

        for (final word in candidateWords.take(5)) {
          final wordResults = await _catalogRepository.searchCatalog(
            query: word,
            limit: 5,
          );
          if (wordResults.isNotEmpty) {
            return wordResults;
          }
        }
      }

      // Default fallback: return popular catalog entries from local SQLite
      return await _catalogRepository.searchCatalog(query: '', limit: 5);
    } catch (_) {
      try {
        await textRecognizer.close();
      } catch (_) {}
      return await _catalogRepository.searchCatalog(query: '', limit: 5);
    }
  }
}
