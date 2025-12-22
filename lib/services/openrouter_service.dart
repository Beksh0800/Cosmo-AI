import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/risk_event.dart';
import '../models/space_object.dart';
import '../utils/app_exception.dart';

class OpenRouterService {
  static const String baseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  // Longer timeout to allow on-device processing and slow connections.
  static const Duration _timeout = Duration(seconds: 60);
  static const Duration _cacheTtl = Duration(minutes: 10);
  static const int _maxCacheEntries = 20;

  static final Map<String, _CachedReport> _cache = {};

  static const List<_ModelConfig> _modelPriority = [
    _ModelConfig(
      id: 'openai/gpt-4o-mini',
      label: 'GPT-4o mini',
    ),
    _ModelConfig(
      id: 'google/gemini-2.0-flash-exp:free',
      label: 'Gemini Flash Experimental',
    ),
    _ModelConfig(
      id: 'meta-llama/llama-3.2-3b-instruct:free',
      label: 'Llama 3.2 3B',
    ),
  ];

  Future<String> getObjectSelectionTips(String objectName, String userLevel, String languageCode) async {
    final apiKey = dotenv.env['OPENROUTER_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      // Fallback for missing key - local tips
      if (languageCode.startsWith('ru')) {
        return 'Совет: При выборе $objectName обратите внимание на высоту орбиты.';
      } else if (languageCode.startsWith('en')) {
        return 'Tip: When picking $objectName, mind its orbital altitude.';
      }
      return 'Кеңес: $objectName нысанын таңдағанда оның орбиталық биіктігіне назар аударыңыз.';
    }

    final lc = languageCode.toLowerCase();
    final isRu = lc.startsWith('ru');
    final isEn = lc.startsWith('en');
    final prompt = isRu
        ? "Ты эксперт по космическим объектам. Пользователь выбирает $objectName. Уровень знаний: $userLevel. Дай 3 кратких и полезных совета (максимум 20 слов каждый) для этого выбора. Отвечай по-русски. Если пользователь попросит на другом языке, отвечай на нём."
        : isEn
            ? "You are an expert in space objects. The user is choosing $objectName. Knowledge level: $userLevel. Give 3 concise, helpful tips (max 20 words each). Respond in English. If the user asks in another language, respond in that language."
            : "Сен ғарыш нысандары бойынша сарапшысың. Пайдаланушы $objectName таңдауда. Білім деңгейі: $userLevel. Осы таңдау үшін 3 қысқа әрі пайдалы кеңес бер (әрқайсысы максимум 20 сөз). Жауап қазақ тілінде болсын. Егер пайдаланушы басқа тілде сұраса, сол тілде жауап бер.";

    final failures = <_ModelAttemptResult>[];

    for (final model in _modelPriority) {
      final result = await _requestWithModel(
        apiKey: apiKey,
        prompt: prompt,
        model: model,
      );
      if (result.success && result.content != null) {
        return result.content!;
      }
      failures.add(result);
    }
    
    _throwFromFailures(failures);
    return ''; // unreachable
  }

  Future<String> chatWithAI(String message, String languageCode) async {
    final apiKey = dotenv.env['OPENROUTER_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw AppException(AppErrorKind.httpClient, 'error_ai_unavailable');
    }

    // Simple one-shot chat for now, can be expanded to full history
    final lc = languageCode.toLowerCase();
    final isRu = lc.startsWith('ru');
    final isEn = lc.startsWith('en');
    final systemContext = isRu
        ? "Ты - SpaceGuardian AI, помощник по орбитальной механике и космической безопасности. Отвечай кратко, понятно и по сути. По умолчанию используй русский язык, но если пользователь обращается на другом языке или просит сменить язык - отвечай на запрошенном языке."
        : isEn
            ? "You are SpaceGuardian AI, assistant for orbital mechanics and space safety. Answer briefly and clearly. Use English by default, but if the user writes or requests another language — answer in that language."
            : "Сен - SpaceGuardian AI, орбиталық механика және ғарыш қауіпсіздігі бойынша көмекшісің. Қысқа, түсінікті және нақты жауап бер. Әдепкі бойынша қазақ тілін қолдан, бірақ егер пайдаланушы басқа тілде жазса немесе тілді ауыстыруды сұраса - сол тілде жауап бер.";

    final prompt = "$systemContext\n\nUser: $message";

    final failures = <_ModelAttemptResult>[];

    for (final model in _modelPriority) {
      final result = await _requestWithModel(
        apiKey: apiKey,
        prompt: prompt,
        model: model,
      );
      if (result.success && result.content != null) {
        return result.content!;
      }
      failures.add(result);
    }

    _throwFromFailures(failures);
    return ''; // unreachable
  }

  Future<String> generateEducationalScenario(String topic, String difficulty, String languageCode) async {
    final apiKey = dotenv.env['OPENROUTER_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw AppException(AppErrorKind.httpClient, 'error_ai_unavailable');
    }

    final lc = languageCode.toLowerCase();
    final isRu = lc.startsWith('ru');
    final isEn = lc.startsWith('en');
    final prompt = isRu
        ? """
        Создай образовательный сценарий по теме "$topic" для уровня "$difficulty".
        Отвечай строго на русском языке, без английских или казахских слов. Все поля и значения в JSON тоже должны быть на русском.
        Используй термин «Земля» (не Earth).
        Поле difficulty заполняй одним из значений: "начальный", "средний", "продвинутый".
        Верни ТОЛЬКО валидный JSON в следующем формате, без markdown-разметки:
        {
          "title": "Название сценария (на русском)",
          "description": "Краткое описание (на русском)",
          "difficulty": "начальный|средний|продвинутый",
          "steps": [
            {
              "task": "Описание задания (на русском)",
              "hints": ["Подсказка 1", "Подсказка 2"],
              "correctAnswer": "Ожидаемый ответ (если есть, на русском)"
            }
          ]
        }
        """
        : isEn
            ? """
        Create an educational scenario on the topic "$topic" for level "$difficulty".
        RESPOND STRICTLY IN ENGLISH, avoid non-English words. All JSON fields/values must be English.
        Use the term "Earth".
        Fill difficulty with one of: "beginner", "intermediate", "advanced".
        Return ONLY valid JSON in this format, no markdown:
        {
          "title": "Scenario title (English)",
          "description": "Short description (English)",
          "difficulty": "beginner|intermediate|advanced",
          "steps": [
            {
              "task": "Task description (English)",
              "hints": ["Hint 1", "Hint 2"],
              "correctAnswer": "Expected answer (if any, in English)"
            }
          ]
        }
        """
            : """
        "$topic" тақырыбына "$difficulty" деңгейі үшін білім беру сценарийін жаса.
        ЖАУАП ТОЛЫҚ ҚАЗАҚ ТІЛІНДЕ болсын, ағылшын немесе орыс сөздерін қолданба. JSON ішіндегі барлық жолдар да қазақша.
        Earth сөзінің орнына «Жер» қолдан.
        difficulty өрісін мына мәндердің бірімен толтыр: "бастапқы", "орта", "күрделі".
        ТЕК келесі форматтағы валидті JSON қайтар, markdown белгілеуінсіз:
        {
          "title": "Сценарий атауы (қазақша)",
          "description": "Қысқаша сипаттама (қазақша)",
          "difficulty": "бастапқы|орта|күрделі",
          "steps": [
            {
              "task": "Тапсырма сипаттамасы (қазақша)",
              "hints": ["Кеңес 1", "Кеңес 2"],
              "correctAnswer": "Күтілетін жауап (бар болса, қазақша)"
            }
          ]
        }
        """;

    final failures = <_ModelAttemptResult>[];

    for (final model in _modelPriority) {
      final result = await _requestWithModel(
        apiKey: apiKey,
        prompt: prompt,
        model: model,
      );
      if (result.success && result.content != null) {
        // Clean up potential markdown code blocks
        String content = result.content!;
        content = content.replaceAll('```json', '').replaceAll('```', '').trim();
        return content;
      }
      failures.add(result);
    }

    _throwFromFailures(failures);
    return ''; // unreachable
  }

  Future<String> generateReport(
    List<RiskEvent> events,
    String satelliteName, {
    bool isRealAnalysis = false,
    int? totalObjectsAnalyzed,
    int? totalObjectsAvailable,
    String languageCode = 'kk',
  }) async {
    final apiKey = dotenv.env['OPENROUTER_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      return _generateFallbackReport(
        events,
        satelliteName,
        isRealAnalysis,
        totalObjectsAnalyzed,
        totalObjectsAvailable,
        languageCode,
      );
    }

    try {
      final isRu = languageCode.toLowerCase().startsWith('ru');
      final prompt = _buildPrompt(
        events,
        satelliteName,
        isRealAnalysis,
        totalObjectsAnalyzed,
        totalObjectsAvailable,
        languageCode,
      );

      final cacheKey = _generateCacheKey(prompt, languageCode);
      final cached = _getCachedReport(cacheKey);
      if (cached != null) {
        debugPrint('OpenRouter cache hit for $satelliteName');
        return cached;
      }

      final failures = <_ModelAttemptResult>[];

      for (final model in _modelPriority) {
        final result = await _requestWithModel(
          apiKey: apiKey,
          prompt: prompt,
          model: model,
        );

        if (result.success && result.content != null) {
          _storeInCache(cacheKey, result.content!);
          return result.content!;
        }

        failures.add(result);
      }

      final prefix = _buildFailurePrefix(failures, isRu);
      return prefix +
          _generateFallbackReport(
            events,
            satelliteName,
            isRealAnalysis,
            totalObjectsAnalyzed,
            totalObjectsAvailable,
            languageCode,
          );
    } catch (e) {
      debugPrint('Error generating AI report: $e');
      final isRu = languageCode.toLowerCase().startsWith('ru');
      final prefix = isRu
          ? '⚠️ AI сервис недоступен. Показан локальный отчёт.\n\n'
          : '⚠️ AI қызметі қолжетімсіз. Төменде жергілікті есеп көрсетілді.\n\n';
      return prefix +
          _generateFallbackReport(
            events,
            satelliteName,
            isRealAnalysis,
            totalObjectsAnalyzed,
            totalObjectsAvailable,
            languageCode,
          );
    }
  }

  String _buildPrompt(
    List<RiskEvent> events,
    String satelliteName,
    bool isRealAnalysis,
    int? totalObjectsAnalyzed,
    int? totalObjectsAvailable,
    String languageCode,
  ) {
    final buffer = StringBuffer();
    final lc = languageCode.toLowerCase();
    final isRu = lc.startsWith('ru');
    final isEn = lc.startsWith('en');

    if (isRu) {
      buffer.writeln(
          'Ты - эксперт по космической безопасности. Проанализируй следующие данные о потенциальных сближениях с спутником $satelliteName:');
    } else if (isEn) {
      buffer.writeln(
          'You are a space safety expert. Analyze potential conjunctions with satellite $satelliteName:');
    } else {
      buffer.writeln(
          'Сен ғарыш қауіпсіздігі бойынша сарапшысың. $satelliteName жерсерігімен ықтимал жақындасу деректерін талда:');
    }
    buffer.writeln();
    
    if (isRealAnalysis) {
      if (isRu) {
        buffer.writeln(
            'ВАЖНО: Данные получены с использованием реальной SGP4 пропагации орбит на основе актуальных TLE.');
      } else if (isEn) {
        buffer.writeln(
            'IMPORTANT: Data computed with real SGP4 propagation using up-to-date TLE.');
      } else {
        buffer.writeln(
            'МАҢЫЗДЫ: Деректер актуалды TLE негізінде SGP4 орбита пропагациясымен есептелген.');
      }
      if (totalObjectsAnalyzed != null && totalObjectsAvailable != null) {
        if (isRu) {
          buffer.writeln(
              'Проанализировано $totalObjectsAnalyzed объектов из $totalObjectsAvailable доступных.');
        } else if (isEn) {
          buffer.writeln(
              'Analyzed $totalObjectsAnalyzed of $totalObjectsAvailable available objects.');
        } else {
          buffer.writeln(
              '$totalObjectsAvailable нысанның ішінен $totalObjectsAnalyzed нысан талданды.');
        }
      }
    } else {
      if (isRu) {
        buffer.writeln(
            'ВНИМАНИЕ: Это демонстрационный режим. Расстояния и время сгенерированы случайно.');
      } else if (isEn) {
        buffer.writeln(
            'NOTE: This is demo mode. Distances and times are randomly generated.');
      } else {
        buffer.writeln(
            'ЕСКЕРТУ: Бұл демо режим. Қашықтық пен уақыт кездейсоқ генерацияланған.');
      }
    }
    buffer.writeln();

    for (int i = 0; i < events.length; i++) {
      final event = events[i];
      if (isRu) {
        buffer.writeln('Событие ${i + 1}:');
        buffer.writeln('- Объект: ${event.approachingObject.name}');
        buffer.writeln('- Тип: ${_getObjectTypeName(event.approachingObject.type, isRu)}');
        buffer.writeln(
            '- Минимальное расстояние: ${event.closestDistance.toStringAsFixed(2)} км');
        buffer.writeln('- Время сближения: ${event.timeOfClosestApproach}');
        buffer.writeln('- Уровень риска: ${_getRiskLevelName(event.riskLevel, isRu)}');
      } else if (isEn) {
        buffer.writeln('Event ${i + 1}:');
        buffer.writeln('- Object: ${event.approachingObject.name}');
        buffer.writeln('- Type: ${_getObjectTypeName(event.approachingObject.type, isRu)}');
        buffer.writeln('- Closest distance: ${event.closestDistance.toStringAsFixed(2)} km');
        buffer.writeln('- Time of closest approach: ${event.timeOfClosestApproach}');
        buffer.writeln('- Risk level: ${_getRiskLevelName(event.riskLevel, isRu)}');
      } else {
        buffer.writeln('Оқиға ${i + 1}:');
        buffer.writeln('- Нысан: ${event.approachingObject.name}');
        buffer.writeln('- Түрі: ${_getObjectTypeName(event.approachingObject.type, isRu)}');
        buffer.writeln(
            '- Ең аз қашықтық: ${event.closestDistance.toStringAsFixed(2)} км');
        buffer.writeln('- Жақындасу уақыты: ${event.timeOfClosestApproach}');
        buffer.writeln('- Қауіп деңгейі: ${_getRiskLevelName(event.riskLevel, isRu)}');
      }
      buffer.writeln();
    }

    if (isRu) {
      buffer.writeln('Создай краткий и понятный отчет (на русском языке) который включает:');
      buffer.writeln('1. Краткое резюме ситуации');
      buffer.writeln('2. Объяснение уровней риска');
      buffer.writeln('3. Почему именно эти объекты представляют наибольшую опасность');
      buffer.writeln('4. Ограничения данной модели анализа');
      buffer.writeln('5. Рекомендации для следующих шагов');
    } else if (isEn) {
      buffer.writeln('Create a concise, clear report (in English) that includes:');
      buffer.writeln('1. Short summary of the situation');
      buffer.writeln('2. Explanation of risk levels');
      buffer.writeln('3. Why these objects are the most dangerous');
      buffer.writeln('4. Limitations of this analysis model');
      buffer.writeln('5. Recommendations for next steps');
    } else {
      buffer.writeln('Қысқа әрі түсінікті есеп жаса (қазақ тілінде), мыналарды қамтысын:');
      buffer.writeln('1. Жағдайдың қысқаша қорытындысы');
      buffer.writeln('2. Қауіп деңгейлерінің түсіндірмесі');
      buffer.writeln('3. Неге дәл осы нысандар ең қауіпті');
      buffer.writeln('4. Талдау моделінің шектеулері');
      buffer.writeln('5. Келесі қадамдарға ұсыныстар');
    }
    buffer.writeln();
    if (isRu) {
      buffer.writeln(
          'Отчет должен быть понятен неспециалистам, но содержать важные технические детали.');
    } else if (isEn) {
      buffer.writeln(
          'The report must be understandable to non-experts but include key technical details.');
    } else {
      buffer.writeln(
          'Есеп маман емес адамдарға түсінікті болсын, бірақ маңызды техникалық детальдарды қамтысын.');
    }

    return buffer.toString();
  }

  String _generateFallbackReport(
    List<RiskEvent> events,
    String satelliteName,
    bool isRealAnalysis,
    int? totalObjectsAnalyzed,
    int? totalObjectsAvailable,
    String languageCode,
  ) {
    final buffer = StringBuffer();
    final isRu = languageCode.toLowerCase().startsWith('ru');
    if (isRu) {
      buffer.writeln('📊 ОТЧЁТ ПО АНАЛИЗУ СБЛИЖЕНИЙ');
      buffer.writeln('Спутник: $satelliteName');
    } else {
      buffer.writeln('📊 ЖАҚЫНДАСТЫ ТАЛДАУ ЕСЕБІ');
      buffer.writeln('Жерсерік: $satelliteName');
    }
    buffer.writeln();
    
    if (isRealAnalysis) {
      buffer.writeln(isRu ? '✅ Режим: Реальный анализ SGP4' : '✅ Режим: Нақты SGP4 талдауы');
      if (totalObjectsAnalyzed != null && totalObjectsAvailable != null) {
        if (isRu) {
          buffer.writeln(
              '📈 Проанализировано: $totalObjectsAnalyzed из $totalObjectsAvailable объектов');
        } else {
          buffer.writeln(
              '📈 Талданды: $totalObjectsAnalyzed / $totalObjectsAvailable нысан');
        }
      }
    } else {
      buffer.writeln(isRu ? '⚠️ Режим: Демонстрационный (Mock)' : '⚠️ Режим: Демо (Mock)');
    }
    buffer.writeln();

    buffer.writeln(isRu ? '🎯 КРАТКОЕ РЕЗЮМЕ' : '🎯 ҚЫСҚАША ҚОРЫТЫНДЫ');
    buffer.writeln(isRu
        ? 'Обнаружено ${events.length} потенциальных сближений в ближайшие 24 часа.'
        : 'Алдағы 24 сағатта ${events.length} ықтимал жақындасу анықталды.');

    final highRisk = events.where((e) => e.riskLevel == RiskLevel.high).length;
    final mediumRisk = events.where((e) => e.riskLevel == RiskLevel.medium).length;
    final lowRisk = events.where((e) => e.riskLevel == RiskLevel.low).length;

    if (highRisk > 0) {
      buffer.writeln(isRu
          ? '⚠️ ВНИМАНИЕ: Обнаружены сближения с ВЫСОКИМ риском: $highRisk'
          : '⚠️ ЕСКЕРТУ: ЖОҒАРЫ қауіп деңгейі: $highRisk');
    }
    if (mediumRisk > 0) {
      buffer.writeln(isRu
          ? '⚡ Средний риск: $mediumRisk событий'
          : '⚡ Орташа қауіп: $mediumRisk');
    }
    if (lowRisk > 0) {
      buffer.writeln(isRu ? '✅ Низкий риск: $lowRisk событий' : '✅ Төмен қауіп: $lowRisk');
    }
    buffer.writeln();

    if (isRu) {
      buffer.writeln('🔍 ОБЪЯСНЕНИЕ УРОВНЕЙ РИСКА');
      buffer.writeln(
          '🔴 Высокий (< 1 км): Критическая близость, требуется немедленное внимание');
      buffer.writeln('🟡 Средний (1-5 км): Требуется мониторинг и возможные маневры');
      buffer.writeln('🟢 Низкий (> 5 км): Безопасное расстояние, стандартный мониторинг');
    } else {
      buffer.writeln('🔍 ҚАУІП ДЕҢГЕЙЛЕРІ');
      buffer.writeln('🔴 Жоғары (< 1 км): өте қауіпті, шұғыл назар қажет');
      buffer.writeln('🟡 Орташа (1-5 км): мониторинг және ықтимал маневр');
      buffer.writeln('🟢 Төмен (> 5 км): қауіп төмен, стандартты бақылау');
    }
    buffer.writeln();

    buffer.writeln(isRu ? '📋 НАИБОЛЕЕ ОПАСНЫЕ ОБЪЕКТЫ' : '📋 ЕҢ ҚАУІПТІ НЫСАНДАР');
    final topEvents = events.take(3);
    for (int i = 0; i < topEvents.length; i++) {
      final event = topEvents.elementAt(i);
      buffer.writeln('${i + 1}. ${event.approachingObject.name}');
      buffer.writeln(isRu
          ? '   Расстояние: ${event.closestDistance.toStringAsFixed(2)} км'
          : '   Қашықтық: ${event.closestDistance.toStringAsFixed(2)} км');
      buffer.writeln(isRu
          ? '   Тип: ${_getObjectTypeName(event.approachingObject.type, isRu)}'
          : '   Түрі: ${_getObjectTypeName(event.approachingObject.type, isRu)}');
    }
    buffer.writeln();

    if (isRu) {
      buffer.writeln('⚙️ ОГРАНИЧЕНИЯ МОДЕЛИ');
      buffer.writeln('• Расчеты основаны на TLE данных с ограниченной точностью');
      buffer.writeln('• Шаг анализа: 10 минут');
      buffer.writeln('• Не учитываются планируемые маневры');
      buffer.writeln('• Анализ охватывает только ближайшие 24 часа');
    } else {
      buffer.writeln('⚙️ МОДЕЛЬ ШЕКТЕУЛЕРІ');
      buffer.writeln('• Есептеу TLE деректеріне негізделген (дәлдігі шектеулі)');
      buffer.writeln('• Талдау қадамы: 10 минут');
      buffer.writeln('• Жоспарланған маневрлер ескерілмейді');
      buffer.writeln('• Талдау тек алдағы 24 сағатты қамтиды');
    }
    buffer.writeln();

    if (isRu) {
      buffer.writeln('🎯 РЕКОМЕНДАЦИИ');
      buffer.writeln('1. Регулярно обновлять TLE данные');
      buffer.writeln('2. Координировать с центрами управления полетами');
      buffer.writeln('3. Подготовить план уклонения для событий высокого риска');
      buffer.writeln('4. Продолжить мониторинг в режиме реального времени');
    } else {
      buffer.writeln('🎯 ҰСЫНЫСТАР');
      buffer.writeln('1. TLE деректерін тұрақты жаңарту');
      buffer.writeln('2. Ұшу басқару орталықтарымен үйлестіру');
      buffer.writeln('3. Жоғары қауіп оқиғалары үшін қашу жоспарын дайындау');
      buffer.writeln('4. Нақты уақыт режимінде мониторингті жалғастыру');
    }

    return buffer.toString();
  }

  String _getObjectTypeName(ObjectType type, bool isRu) {
    if (isRu) {
      switch (type) {
        case ObjectType.debris:
          return 'Космический мусор';
        case ObjectType.rocketBody:
          return 'Останки ракет';
        case ObjectType.inactiveSatellite:
          return 'Неактивный спутник';
        case ObjectType.activeSatellite:
          return 'Активный спутник';
      }
    } else {
      switch (type) {
        case ObjectType.debris:
          return 'Ғарыш қоқысы';
        case ObjectType.rocketBody:
          return 'Зымыран қалдықтары';
        case ObjectType.inactiveSatellite:
          return 'Белсенді емес жерсерік';
        case ObjectType.activeSatellite:
          return 'Белсенді жерсерік';
      }
    }
  }

  String _getRiskLevelName(RiskLevel level, bool isRu) {
    if (isRu) {
      switch (level) {
        case RiskLevel.high:
          return 'Высокий';
        case RiskLevel.medium:
          return 'Средний';
        case RiskLevel.low:
          return 'Низкий';
      }
    } else {
      switch (level) {
        case RiskLevel.high:
          return 'Жоғары';
        case RiskLevel.medium:
          return 'Орташа';
        case RiskLevel.low:
          return 'Төмен';
      }
    }
  }

  Future<_ModelAttemptResult> _requestWithModel({
    required String apiKey,
    required String prompt,
    required _ModelConfig model,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://cosmo-ai-mvp.app',
          'X-Title': 'Cosmo AI',
        },
        body: jsonEncode({
          'model': model.id,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        }),
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          final content = data['choices']?[0]?['message']?['content'];
          if (content is String && content.trim().isNotEmpty) {
            return _ModelAttemptResult.success(
              providerName: model.label,
              content: content,
            );
          }
          debugPrint('OpenRouter empty response for model ${model.id}');
          return _ModelAttemptResult.failure(
            providerName: model.label,
            reason: _FailureReason.parsing,
            statusCode: response.statusCode,
            errorMessage: 'Empty or invalid content',
          );
        } catch (e) {
          debugPrint('OpenRouter parse error for model ${model.id}: $e');
          return _ModelAttemptResult.failure(
            providerName: model.label,
            reason: _FailureReason.parsing,
            statusCode: response.statusCode,
            errorMessage: 'Parse error: $e',
          );
        }
      }

      debugPrint(
          'OpenRouter API error (${model.id}): ${response.statusCode} ${response.body}');
      final reason = _mapStatusToReason(response.statusCode);

      return _ModelAttemptResult.failure(
        providerName: model.label,
        reason: reason,
        statusCode: response.statusCode,
        errorMessage: 'HTTP ${response.statusCode}',
      );
    } on SocketException catch (e) {
      debugPrint('OpenRouter socket error (${model.id}): $e');
      return _ModelAttemptResult.failure(
        providerName: model.label,
        reason: _FailureReason.network,
        errorMessage: 'Network error',
      );
    } on TimeoutException catch (e) {
      debugPrint('OpenRouter timeout (${model.id}): $e');
      return _ModelAttemptResult.failure(
        providerName: model.label,
        reason: _FailureReason.timeout,
        errorMessage: 'Timeout',
      );
    } on http.ClientException catch (e) {
      debugPrint('OpenRouter client error (${model.id}): $e');
      return _ModelAttemptResult.failure(
        providerName: model.label,
        reason: _FailureReason.network,
        errorMessage: 'Client error',
      );
    } catch (e) {
      debugPrint('Unexpected OpenRouter error (${model.id}): $e');
      return _ModelAttemptResult.failure(
        providerName: model.label,
        reason: _FailureReason.unknown,
        errorMessage: '$e',
      );
    }
  }

  _FailureReason _mapStatusToReason(int statusCode) {
    if (statusCode == 429) {
      return _FailureReason.rateLimited;
    } else if (statusCode >= 500) {
      return _FailureReason.serverError;
    } else if (statusCode >= 400) {
      return _FailureReason.clientError;
    }
    return _FailureReason.unknown;
  }

  String _buildFailurePrefix(List<_ModelAttemptResult> failures, bool isRu) {
    if (failures.any((f) => f.reason == _FailureReason.rateLimited)) {
      return isRu
          ? '⚠️ Доступ к AI временно ограничен. Показан кеш или локальный отчёт.\n\n'
          : '⚠️ AI қолжетімділігі уақытша шектелді. Кэш немесе жергілікті есеп көрсетілді.\n\n';
    }
    if (failures.any((f) => f.reason == _FailureReason.serverError)) {
      return isRu
          ? '⚠️ Серверы AI недоступны. Показан локальный отчёт.\n\n'
          : '⚠️ AI серверлері қолжетімсіз. Төменде жергілікті есеп көрсетілді.\n\n';
    }
    if (failures.any((f) => f.reason == _FailureReason.clientError)) {
      return isRu
          ? '⚠️ Ошибка запроса к AI (4xx). Показан локальный отчёт.\n\n'
          : '⚠️ AI сұраныс қатесі (4xx). Төменде жергілікті есеп көрсетілді.\n\n';
    }
    if (failures.any((f) =>
        f.reason == _FailureReason.network ||
        f.reason == _FailureReason.timeout)) {
      return isRu
          ? '⚠️ Нет стабильного подключения к AI. Показан локальный отчёт.\n\n'
          : '⚠️ AI қызметіне тұрақты қосылу жоқ. Төменде жергілікті есеп көрсетілді.\n\n';
    }
    if (failures.any((f) => f.reason == _FailureReason.parsing)) {
      return isRu
          ? '⚠️ AI вернул некорректный ответ. Показан локальный отчёт.\n\n'
          : '⚠️ AI дұрыс емес жауап берді. Төменде жергілікті есеп көрсетілді.\n\n';
    }
    return isRu
        ? '⚠️ AI сервис недоступен. Показан локальный отчёт.\n\n'
        : '⚠️ AI қызметі қолжетімсіз. Төменде жергілікті есеп көрсетілді.\n\n';
  }

  String _generateCacheKey(String prompt, String languageCode) {
    final key = '$languageCode::$prompt';
    return sha1.convert(utf8.encode(key)).toString();
  }

  String? _getCachedReport(String cacheKey) {
    final cached = _cache[cacheKey];
    if (cached == null) {
      return null;
    }
    if (DateTime.now().difference(cached.timestamp) > _cacheTtl) {
      _cache.remove(cacheKey);
      return null;
    }
    return cached.report;
  }

  void _storeInCache(String cacheKey, String report) {
    if (_cache.length >= _maxCacheEntries) {
      _evictOldestCacheEntry();
    }
    _cache[cacheKey] = _CachedReport(report: report.trim());
  }

  void _throwFromFailures(List<_ModelAttemptResult> failures) {
    if (failures.isEmpty) {
      throw AppException(AppErrorKind.unknown, 'error_unknown');
    }

    // Prioritize errors: Network/Timeout > RateLimit > Server > Client
    final networkError = failures.firstWhere(
      (f) => f.reason == _FailureReason.network || f.reason == _FailureReason.timeout,
      orElse: () => _ModelAttemptResult.failure(providerName: '', reason: null),
    );
    if (networkError.reason != null) {
      throw AppException(AppErrorKind.noInternet, 'error_no_internet');
    }

    final rateLimitError = failures.firstWhere(
      (f) => f.reason == _FailureReason.rateLimited,
      orElse: () => _ModelAttemptResult.failure(providerName: '', reason: null),
    );
    if (rateLimitError.reason != null) {
      throw AppException(AppErrorKind.rateLimit, 'error_rate_limit');
    }

    final serverError = failures.firstWhere(
      (f) => f.reason == _FailureReason.serverError,
      orElse: () => _ModelAttemptResult.failure(providerName: '', reason: null),
    );
    if (serverError.reason != null) {
      throw AppException(AppErrorKind.httpServer, 'error_http_5xx', statusCode: serverError.statusCode);
    }
    final clientError = failures.firstWhere(
      (f) => f.reason == _FailureReason.clientError,
      orElse: () => _ModelAttemptResult.failure(providerName: '', reason: null),
    );
    if (clientError.reason != null) {
      throw AppException(AppErrorKind.httpClient, 'error_http_4xx', statusCode: clientError.statusCode);
    }
    
    // Default fallback
    throw AppException(AppErrorKind.unknown, 'error_unknown');
  }

  void _evictOldestCacheEntry() {
    if (_cache.isEmpty) return;
    String? oldestKey;
    DateTime? oldestTime;
    _cache.forEach((key, value) {
      if (oldestTime == null || value.timestamp.isBefore(oldestTime!)) {
        oldestKey = key;
        oldestTime = value.timestamp;
      }
    });
    if (oldestKey != null) {
      _cache.remove(oldestKey);
    }
  }
}

class _ModelConfig {
  final String id;
  final String label;

  const _ModelConfig({
    required this.id,
    required this.label,
  });
}

class _CachedReport {
  final String report;
  final DateTime timestamp;

  _CachedReport({
    required this.report,
  }) : timestamp = DateTime.now();
}

class _ModelAttemptResult {
  final bool success;
  final String providerName;
  final String? content;
  final int? statusCode;
  final _FailureReason? reason;
  final String? errorMessage;

  const _ModelAttemptResult.success({
    required this.providerName,
    required this.content,
  })  : success = true,
        statusCode = null,
        reason = null,
        errorMessage = null;

  const _ModelAttemptResult.failure({
    required this.providerName,
    required this.reason,
    this.statusCode,
    this.errorMessage,
  })  : success = false,
        content = null;
}

enum _FailureReason {
  rateLimited,
  clientError,
  serverError,
  network,
  timeout,
  parsing,
  unknown,
}
