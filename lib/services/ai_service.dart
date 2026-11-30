// lib/services/ai_service_optimized.dart
// INVESTOR-READY VERSION - Optimized for free tier & demo
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/env.dart';
import '../models/file_model.dart';

typedef ProgressCallback = void Function(int current, int total, String status);

class AIResponse {
  final String text;
  final List<FileModel> foundFiles;
  final num tokensUsed; // Token tracker

  AIResponse({
    required this.text,
    required this.foundFiles,
    this.tokensUsed = 0,
  });
}

class AIService {
  static const String _geminiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  // key goes in a header, not the URL, so it doesn't end up in logs
  static Uri get _generateUrl => Uri.parse('$_geminiUrl/${Env.geminiModel}:generateContent');
  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'x-goog-api-key': Env.geminiApiKey,
      };

  // Cache for scanned files (session-based)
  final Map<String, bool> _scanCache = {};
  num _totalTokensUsed = 0;

  /// OPTIMIZED: Main search with intelligent caching
  Future<AIResponse> processQueryWithDeepSearch({
    required String query,
    required List<FileModel> files,
    required String lockerId,
    ProgressCallback? onProgress,
    bool stopOnFirstMatch = false, // NEW: Stop early to save tokens
  }) async {
    if (!Env.hasGemini) {
      return AIResponse(
        text: "AI yordamchi hozircha sozlanmagan. Administratorga murojaat qiling.",
        foundFiles: [],
      );
    }
    try {
      print('🔍 Query: $query');
      print('📁 Files: ${files.length}');

      // 1. Analyze intent (lightweight)
      onProgress?.call(0, 3, 'So\'rovni tahlil qilmoqda...');
      final intent = await _analyzeIntentOptimized(query);
      print('🎯 Intent: ${intent['intent']}');

      // 2. Simple queries - no deep search
      if (_isSimpleIntent(intent)) {
        return _handleSimpleIntent(intent, files, query);
      }

      // 3. DEEP SEARCH with optimization
      onProgress?.call(1, 3, 'Fayllar ichidan qidirmoqda...');
      final foundFiles = await _deepSearchOptimized(
        query: query,
        files: files,
        intent: intent,
        stopOnFirstMatch: stopOnFirstMatch,
        onProgress: (current, total) {
          onProgress?.call(current, total, 'Skanerlash: $current/$total');
        },
      );

      print('✅ Found: ${foundFiles.length} files');

      // 4. Generate response
      onProgress?.call(3, 3, 'Javob tayyorlanmoqda...');
      final responseText = await _generateSmartResponse(
        query: query,
        foundFiles: foundFiles,
        intent: intent,
      );

      return AIResponse(
        text: responseText,
        foundFiles: foundFiles,
        tokensUsed: _totalTokensUsed,
      );
    } catch (e) {
      print('❌ Error: $e');
      return AIResponse(
        text: 'Kechirasiz, xatolik yuz berdi. Qayta urinib ko\'ring.',
        foundFiles: [],
      );
    }
  }

  /// OPTIMIZED: Deep search with caching & early stop
  Future<List<FileModel>> _deepSearchOptimized({
    required String query,
    required List<FileModel> files,
    required Map<String, dynamic> intent,
    required Function(int current, int total) onProgress,
    bool stopOnFirstMatch = false,
  }) async {
    final results = <FileModel>[];
    final keywords = _extractKeywords(query, intent);

    print('🔑 Keywords: $keywords');

    // Filter scannable files
    final scanableFiles = files.where((f) {
      return f.type.toLowerCase() == 'image' ||
          f.type.toLowerCase() == 'document';
    }).toList();

    if (scanableFiles.isEmpty) return [];

    // Scan with cache & early stop
    for (int i = 0; i < scanableFiles.length; i++) {
      final file = scanableFiles[i];
      onProgress(i + 1, scanableFiles.length);

      try {
        // Check cache first
        final cacheKey = '${file.id}_${keywords.join('_')}';
        if (_scanCache.containsKey(cacheKey)) {
          if (_scanCache[cacheKey]!) {
            results.add(file);
            print('✅ Cache hit: ${file.name}');
          }
          continue;
        }

        // Scan file
        final isMatch = await _scanFileOptimized(
          file: file,
          keywords: keywords,
          query: query,
        );

        _scanCache[cacheKey] = isMatch;

        if (isMatch) {
          results.add(file);
          print('✅ Match: ${file.name}');

          // Early stop if enabled
          if (stopOnFirstMatch) {
            print('🛑 Early stop - first match found');
            break;
          }
        }

        // Rate limiting
        await Future.delayed(const Duration(milliseconds: 300));
      } catch (e) {
        print('⚠️ Scan error for ${file.name}: $e');
      }
    }

    return results;
  }

  /// OPTIMIZED: File scanning with reduced token usage
  Future<bool> _scanFileOptimized({
    required FileModel file,
    required List<String> keywords,
    required String query,
  }) async {
    try {
      // Download file
      final fileBytes = await _downloadFile(file.filePath!);
      if (fileBytes == null) return false;

      final base64Data = base64Encode(fileBytes);

      // OPTIMIZED PROMPT - Shorter = fewer tokens
      final prompt = '''
Rasm/hujjatda BOR/YO'Q?

Qidiruv: $query
Kalit: ${keywords.join(', ')}

Faqat "HA" yoki "YO'Q" javob ber.''';

      final response = await http.post(
        _generateUrl,
        headers: _headers,
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt},
                {
                  'inline_data': {
                    'mime_type': _getMimeType(file.type),
                    'data': base64Data,
                  }
                }
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.1,
            'maxOutputTokens': 20, // REDUCED from 50
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text']
            .toString()
            .toUpperCase()
            .trim();

        // Track tokens
        _totalTokensUsed += (data['usageMetadata']?['totalTokenCount'] ?? 50);
        print('📊 Tokens used: $_totalTokensUsed');

        return text.contains('HA') || text.contains('YES');
      }
    } catch (e) {
      print('⚠️ Scan error: $e');
    }

    return false;
  }

  /// OPTIMIZED: Lightweight intent analysis
  Future<Map<String, dynamic>> _analyzeIntentOptimized(String query) async {
    // First try simple pattern matching (no API call)
    final basicIntent = _basicIntentAnalysis(query);

    // Only use AI for complex queries
    if (basicIntent['intent'] == 'deep_search' ||
        basicIntent['needsDeepSearch'] == true) {
      // Use AI analysis
      return await _analyzeIntentWithAI(query);
    }

    return basicIntent;
  }

  /// Simple pattern matching (no tokens used)
  Map<String, dynamic> _basicIntentAnalysis(String query) {
    final q = query.toLowerCase();

    // Greeting
    if (['salom', 'hello', 'hi'].any((g) => q == g || q.startsWith(g))) {
      return {
        'intent': 'greeting',
        'needsDeepSearch': false,
        'searchKeywords': [],
      };
    }

    // Statistics
    if (q.contains('nechta') || q.contains('statistika')) {
      return {
        'intent': 'statistics',
        'needsDeepSearch': false,
        'searchKeywords': [],
      };
    }

    // Deep search keywords
    final deepKeywords = [
      'passport', 'pasport', 'diplom', 'sertifikat',
      'guvohnoma', 'shartnoma', 'topib', 'qidiring', 'top'
    ];

    final needsDeep = deepKeywords.any((w) => q.contains(w));

    return {
      'intent': needsDeep ? 'deep_search' : 'find_files',
      'needsDeepSearch': needsDeep,
      'searchKeywords': deepKeywords.where((w) => q.contains(w)).toList(),
    };
  }

  /// AI-based intent analysis (only for complex cases)
  Future<Map<String, dynamic>> _analyzeIntentWithAI(String query) async {
    final prompt = '''
Intent analysis for: "$query"

Return JSON:
{
  "intent": "deep_search|greeting|statistics",
  "needsDeepSearch": true/false,
  "searchKeywords": ["keyword1", "keyword2"]
}

Only JSON, no extra text.''';

    try {
      final response = await http.post(
        _generateUrl,
        headers: _headers,
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.1,
            'maxOutputTokens': 100, // REDUCED from 512
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'];

        _totalTokensUsed += (data['usageMetadata']?['totalTokenCount'] ?? 100);

        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
        if (jsonMatch != null) {
          return jsonDecode(jsonMatch.group(0)!);
        }
      }
    } catch (e) {
      print('⚠️ Intent analysis failed: $e');
    }

    return _basicIntentAnalysis(query);
  }

  bool _isSimpleIntent(Map<String, dynamic> intent) {
    final intentType = intent['intent'];
    return ['greeting', 'count', 'statistics', 'help', 'invalid']
        .contains(intentType);
  }

  Future<AIResponse> _handleSimpleIntent(
      Map<String, dynamic> intent,
      List<FileModel> files,
      String query,
      ) async {
    final intentType = intent['intent'];

    String responseText;
    switch (intentType) {
      case 'greeting':
        responseText = '👋 Salom! Men SkyBox AI yordamchiman.\n\n'
            '📊 Sizda ${files.length} ta fayl bor.\n\n'
            '🎤 Gapiring yoki yozing - men topaman!';
        break;
      case 'statistics':
        responseText = _getStatisticsResponse(files);
        break;
      default:
        responseText = 'Kechirasiz, tushunmadim.';
    }

    return AIResponse(text: responseText, foundFiles: []);
  }

  Future<String> _generateSmartResponse({
    required String query,
    required List<FileModel> foundFiles,
    required Map<String, dynamic> intent,
  }) async {
    if (foundFiles.isEmpty) {
      return '🔍 Kechirasiz, "$query" bo\'yicha topilmadi.\n\n'
          'Boshqa so\'z bilan qidiring.';
    }

    return '✅ Topildi! ${foundFiles.length} ta fayl.\n\n'
        'Qidiruv: "$query"\n\n'
        'Fayllarni ochish uchun pastdagi kartochkalarni bosing.';
  }

  List<String> _extractKeywords(String query, Map<String, dynamic> intent) {
    final keywords = <String>[];
    final q = query.toLowerCase();

    final documentTypes = {
      'passport': ['passport', 'pasport'],
      'diplom': ['diplom', 'diploma'],
      'sertifikat': ['sertifikat', 'certificate'],
      'guvohnoma': ['guvohnoma', 'id'],
      'shartnoma': ['shartnoma', 'contract'],
    };

    for (var entry in documentTypes.entries) {
      if (entry.value.any((w) => q.contains(w))) {
        keywords.add(entry.key);
      }
    }

    if (keywords.isEmpty) {
      keywords.addAll(q.split(' ').where((w) => w.length > 3).take(3));
    }

    return keywords;
  }

  Future<Uint8List?> _downloadFile(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) return response.bodyBytes;
    } catch (e) {
      print('⚠️ Download error: $e');
    }
    return null;
  }

  String _getMimeType(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'image':
        return 'image/jpeg';
      case 'video':
        return 'video/mp4';
      case 'document':
      case 'pdf':
        return 'application/pdf';
      default:
        return 'image/jpeg';
    }
  }

  String _getStatisticsResponse(List<FileModel> files) {
    if (files.isEmpty) {
      return '📊 Sizda hali fayllar yo\'q.';
    }

    final types = <String, int>{};
    for (var file in files) {
      types[file.type] = (types[file.type] ?? 0) + 1;
    }

    final typeText = types.entries.map((e) {
      final icon = e.key == 'image' ? '📷' : e.key == 'video' ? '🎥' : '📄';
      return '$icon ${e.key}: ${e.value} ta';
    }).join('\n');

    return '📊 Statistika:\n\n'
        '📁 Jami: ${files.length} ta\n\n'
        '$typeText';
  }

  // Clear cache (call when locker changes)
  void clearCache() {
    _scanCache.clear();
    _totalTokensUsed = 0;
  }

  // Get token usage
  num getTotalTokensUsed() => _totalTokensUsed;
}