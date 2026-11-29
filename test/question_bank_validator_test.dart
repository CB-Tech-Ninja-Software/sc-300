import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _defaultDataDir = 'assets/data';
const _dataDirEnvVar = 'QUESTION_BANK_DIR';

const _correctIndexKeys = ['correctIndex', 'correct_index'];
const _correctListKeys = [
  'correctAnswers',
  'correct_answers',
  'correctIndices',
  'correct_indices',
];
const _referenceKeys = ['reference', 'source', 'sourceUrl', 'source_url'];

String? _firstPresentKey(Map<String, dynamic> item, List<String> candidates) {
  for (final key in candidates) {
    if (item.containsKey(key)) return key;
  }
  return null;
}

bool _isQuestionBankList(String fileName, List<dynamic> items) {
  if (fileName == 'questions.json') return true;
  for (final entry in items) {
    if (entry is Map<String, dynamic>) {
      final hasOptions = entry.containsKey('options');
      final hasCorrect =
          _firstPresentKey(entry, _correctIndexKeys) != null ||
          _firstPresentKey(entry, _correctListKeys) != null;
      if (hasOptions && hasCorrect) return true;
    }
  }
  return false;
}

List<File> _discoverQuestionFiles(Directory dataDir) {
  if (!dataDir.existsSync()) {
    fail('Question bank directory does not exist: ${dataDir.path}');
  }

  final jsonFiles =
      dataDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final questionFiles = <File>[];
  for (final file in jsonFiles) {
    final fileName = file.uri.pathSegments.last;
    final decoded = jsonDecode(file.readAsStringSync());
    if (decoded is List<dynamic> && _isQuestionBankList(fileName, decoded)) {
      questionFiles.add(file);
    }
  }
  return questionFiles;
}

int validateQuestionBank(Directory dataDir) {
  final files = _discoverQuestionFiles(dataDir);
  expect(
    files,
    isNotEmpty,
    reason: 'Expected at least one question file under ${dataDir.path}',
  );

  final seenIds = <String, String>{};
  var totalValidated = 0;

  for (final file in files) {
    final fileName = file.uri.pathSegments.last;
    final decoded = jsonDecode(file.readAsStringSync());
    expect(
      decoded,
      isA<List<dynamic>>(),
      reason: '$fileName must decode to a JSON list',
    );
    final items = decoded as List<dynamic>;
    expect(items, isNotEmpty, reason: '$fileName must not be empty');

    for (var idx = 0; idx < items.length; idx++) {
      final raw = items[idx];
      expect(
        raw,
        isA<Map<String, dynamic>>(),
        reason: '$fileName[$idx] must be a JSON object',
      );
      final item = raw as Map<String, dynamic>;

      final rawId = item['id'];
      expect(
        rawId is String && rawId.trim().isNotEmpty,
        isTrue,
        reason: '$fileName[$idx] has missing or empty id ($rawId)',
      );
      final id = rawId as String;

      final previousFile = seenIds[id];
      expect(
        previousFile,
        isNull,
        reason:
            'Duplicate question id "$id" in $fileName (already defined in $previousFile)',
      );
      seenIds[id] = fileName;

      final question = item['question'];
      expect(
        question is String && question.trim().isNotEmpty,
        isTrue,
        reason:
            'Question "$id" in $fileName has missing or empty question text',
      );

      final rawOptions = item['options'];
      expect(
        rawOptions is List<dynamic> && rawOptions.length >= 2,
        isTrue,
        reason: 'Question "$id" in $fileName must have at least 2 options',
      );
      final options = rawOptions as List<dynamic>;

      final seenOptions = <String>{};
      for (var optIdx = 0; optIdx < options.length; optIdx++) {
        final opt = options[optIdx];
        expect(
          opt is String && opt.trim().isNotEmpty,
          isTrue,
          reason:
              'Question "$id" in $fileName has empty or non-string option at index $optIdx',
        );
        final normalized = (opt as String).trim();
        expect(
          seenOptions.add(normalized),
          isTrue,
          reason:
              'Question "$id" in $fileName has duplicate option text "$normalized"',
        );
      }

      final indexKey = _firstPresentKey(item, _correctIndexKeys);
      final listKey = _firstPresentKey(item, _correctListKeys);
      expect(
        indexKey != null || listKey != null,
        isTrue,
        reason: 'Question "$id" in $fileName is missing a correct-answer field',
      );

      if (indexKey != null) {
        final correctIndex = item[indexKey];
        expect(
          correctIndex,
          isA<int>(),
          reason:
              'Question "$id" in $fileName has non-integer $indexKey: $correctIndex',
        );
        expect(
          correctIndex as int,
          inInclusiveRange(0, options.length - 1),
          reason:
              'Question "$id" in $fileName has out-of-range $indexKey ($correctIndex) for ${options.length} options',
        );
      }

      if (listKey != null) {
        final correctList = item[listKey];
        expect(
          correctList,
          isA<List<dynamic>>(),
          reason:
              'Question "$id" in $fileName has non-list $listKey: $correctList',
        );
        final answers = correctList as List<dynamic>;
        expect(
          answers.length,
          equals(1),
          reason:
              'Question "$id" in $fileName must have exactly 1 entry in $listKey, got ${answers.length}',
        );
        final answer = answers.single;
        if (listKey.contains('Indices') || listKey.contains('indices')) {
          expect(
            answer,
            isA<int>(),
            reason:
                'Question "$id" in $fileName has non-integer index in $listKey: $answer',
          );
          expect(
            answer as int,
            inInclusiveRange(0, options.length - 1),
            reason:
                'Question "$id" in $fileName has out-of-range index ($answer) in $listKey',
          );
        } else {
          expect(
            (answer is int && answer >= 0 && answer < options.length) ||
                (answer is String &&
                    answer.trim().isNotEmpty &&
                    seenOptions.contains(answer.trim())),
            isTrue,
            reason:
                'Question "$id" in $fileName has invalid answer "$answer" in $listKey',
          );
        }
      }

      final explanation = item['explanation'];
      expect(
        explanation is String && explanation.trim().isNotEmpty,
        isTrue,
        reason: 'Question "$id" in $fileName has missing or empty explanation',
      );

      final refKey = _firstPresentKey(item, _referenceKeys);
      if (refKey != null) {
        final refVal = item[refKey];
        expect(
          refVal is String && refVal.trim().isNotEmpty,
          isTrue,
          reason: 'Question "$id" in $fileName has empty $refKey',
        );
      }

      totalValidated++;
    }
  }

  return totalValidated;
}

void main() {
  test('every seeded question in assets/data/ passes bank validation', () {
    final dataDirPath = Platform.environment[_dataDirEnvVar] ?? _defaultDataDir;
    final count = validateQuestionBank(Directory(dataDirPath));
    expect(count, greaterThan(0));
  });
}
