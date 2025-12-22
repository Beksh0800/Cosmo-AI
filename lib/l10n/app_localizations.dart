import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const supportedLocales = [
    Locale('kk'),
    Locale('ru'),
    Locale('en'),
  ];

  static const _localizedValues = <String, Map<String, String>>{
    'kk': {
      'app_title': 'Cosmo AI',
      // Common
      'ok': 'OK',
      'retry': 'Қайталау',
      'back': 'Артқа',
      'yes': 'Иә',
      'no': 'Жоқ',
      'language': 'Тіл',
      'language_auto': 'Жүйелік (әдепкі)',
      'language_kz': 'Қазақ тілі (негізгі)',
      'language_ru': 'Орыс тілі',
      'language_en': 'Ағылшын тілі',
      'scenario_dialog_title': 'Сценарий жасау',
      'scenario_topic_label': 'Тақырып',
      'scenario_cancel': 'Болдырмау',
      'scenario_create': 'Жасау',
      'scenario_topic_orbital': 'Орбиталық механика',
      'scenario_topic_debris': 'Ғарыш қоқысы',
      'scenario_topic_safety': 'Ұшу қауіпсіздігі',
      'unit_km': 'км',
      'unit_m': 'м',

      // Info
      'info_title': 'Ақпарат',
      'info_tab_project': 'Жоба туралы',
      'info_tab_objects': 'Нысандар',
      'info_project_intro_title': 'Cosmo AI',
      'info_project_intro_body':
          'Бұл қосымша спутник орбитасы мен жақын маңдағы нысандарды талдап, ықтимал жақындасу тәуекелдерін бағалауға көмектеседі.',
      'info_project_how_it_works_title': 'Қалай жұмыс істейді',
      'info_project_how_it_works_body':
          'Қосымша CelesTrak деректерінен TLE (Two-Line Element) жүктейді және SGP4 алгоритмі арқылы орбиталарды есептеп, жақындасу оқиғаларын іздейді.',
      'info_project_sources_title': 'Дереккөздер',
      'info_project_sources_body':
          'Орбиталық деректер: CelesTrak (TLE).\nAI түсіндірме: OpenRouter (қол жетімді болғанда).',
      'info_project_disclaimer_title': 'Ескерту',
      'info_project_disclaimer_body':
          'Нәтижелер оқу/демо мақсатында. Нақты операциялық шешімдер үшін ресми дереккөздер мен мамандардың бағасын қолданыңыз.',
      'info_objects_intro_title': 'Нысандар туралы',
      'info_objects_intro_body':
          'Каталогта әртүрлі орбиталық нысандар бар. Төменде негізгі түрлердің айырмашылығы берілген.',
      'info_object_satellite_title': 'Спутник',
      'info_object_satellite_body':
          'Белсенді немесе басқарылатын ғарыш аппараты. Байланыс, навигация, Жерді бақылау сияқты мақсаттарға қолданылады.',
      'info_object_debris_title': 'Ғарыш қоқысы (Debris)',
      'info_object_debris_body':
          'Сынған бөлшектер мен ұсақ сынықтар. Әдетте басқарылмайды және жоғары жылдамдықта қозғалып, соқтығыс қаупін арттырады.',
      'info_object_rocket_body_title': 'Зымыран қалдығы (Rocket body)',
      'info_object_rocket_body_body':
          'Зымыран-тасығыштың пайдаланылған сатысы немесе ірі бөлігі. Көлемі үлкен болғандықтан қауіпті болуы мүмкін.',
      'info_object_inactive_satellite_title': 'Белсенді емес спутник',
      'info_object_inactive_satellite_body':
          'Қызметін тоқтатқан, бірақ әлі орбитада тұрған аппарат. Кейбірі басқарылмайды және маневр жасамайды.',
      'info_object_tle_title': 'NORAD және TLE деген не?',
      'info_object_tle_body':
          'NORAD ID — нысанның каталогтық нөмірі. TLE — орбитаны сипаттайтын екі жолдық параметрлер жиыны; SGP4 осы дерекпен позицияны есептейді.',
      // Setup
      'setup_title': 'Cosmo AI - Баптаулар',
      'select_satellite_title': '🛰️ Талдау үшін спутник таңдаңыз',
      'filters_title': '🔍 Нысандар сүзгілері',
      'filters_subtitle': 'Жақындасу талдауы үшін нысан түрлерін таңдаңыз:',
      'filter_debris_title': '🗑️ Ғарыш қоқысы (Debris)',
      'filter_debris_subtitle': 'Бұзылған спутник және зымыран сынықтары',
      'filter_rocket_title': '🚀 Зымыран қалдықтары (Rocket bodies)',
      'filter_rocket_subtitle': 'Зымыран-тасығыш сатылары',
      'filter_inactive_title': '🛰️ Белсенді емес спутниктер',
      'filter_inactive_subtitle': 'МКС, Тяньгун және түйіскен объектілер',
      'analysis_params_title': 'Талдау параметрлері',
      'analysis_params_body':
          '• Уақыт диапазоны: 24 сағ\n• Есеп қадамы: 10 мин\n• Дереккөз: CelesTrak TLE\n• AI талдау: OpenRouter',
      'limit_title': 'Талдау үшін нысан лимиті',
      'increased_limit_title': 'Үлкейтілген лимит: талдау ұзаққа созылады',
      'objects_count': 'Нысандар: {count}',
      'objects_count_short': '{count} нысан',
      'start_analysis': 'Талдауды бастау',
      // Loading
      'loading_title': 'Деректерді талдау',
      'loading_connect': 'CelesTrak-қа қосылу...',
      'loading_debris': 'Ғарыш қоқысын жүктеу...',
      'loading_rocket': 'Зымыран қалдықтарын жүктеу...',
      'loading_inactive': 'Белсенді емес спутниктерді жүктеу...',
      'loading_error_target': 'Мақсатты спутник деректерін жүктеу мүмкін емес',
      'loading_error': 'Талдау қатесі',
      'loading_step_tle': 'Актуалды TLE деректерін жүктеу',
      'loading_step_filters': 'Сүзгілерді қолдану',
      'loading_step_analyze': 'Жақындасу талдауы',
      'loading_step_report': 'AI-есепті генерациялау',
      'loading_loaded_objects': 'Жүктелді {count} нысан',
      'loading_analyze_start': 'Жақындасу талдауын бастау (SGP4)...',
      'analysis_error': 'Талдау қатесі',
      // Results
      'results_title': 'Талдау нәтижелері',
      'satellite_label': 'Жерсерік',
      'events_found': 'Жақындасу оқиғалары',
      'analysis_real': 'Нақты талдау SGP4',
      'analysis_demo': 'Демо режим',
      'analyzed_of': 'Талданды',
      'analysis_time': 'Талдау уақыты',
      'seconds_short': 'сек',
      'time': 'Уақыты',
      'recommendation': 'Ұсыныс',
      'no_events_found': 'Қауіпті жақындасу табылған жоқ',
      'events_shown_far': 'Ең жақын {count} нысан көрсетілді (бәрі 500 км-ден алыс)',
      'overview_button': '📊 Нысандар шолуы',
      'ai_report_button': 'AI-есепті көрсету',
      'results_empty_subtitle': 'Орбита әзірге қауіпсіз.',
      'min_distance': 'Ең аз қашықтық',
      'approach_time': 'Жақындасу уақыты',
      'risk_level': 'Қауіп деңгейі',
      'risk_high': 'Жоғары',
      'risk_medium': 'Орташа',
      'risk_low': 'Төмен',
      // Overview
      'overview_title': 'Ғарыш нысандары шолуы',
      'home': 'Басты бет',
      'stats_title': 'Талдау статистикасы',
      'active_satellites': 'Белсенді спутниктер',
      'space_debris': 'Ғарыш қоқысы',
      'rocket_bodies': 'Зымыран қалдықтары',
      'risks': 'Ықтимал қауіптер',
      'distribution_title': 'Типтер бойынша бөлу',
      'orbit_levels': 'Орбиталық деңгейлер',
      'orbit_geo': 'GEO',
      'orbit_meo': 'MEO',
      'orbit_leo': 'LEO',
      'objects_count_suffix': ' нысан',
      'about_debris_title': 'Ғарыш қоқысы туралы',
      'about_debris_body':
          'Ғарыш қоқысы — басқарылмайтын нысандар, олар орбита бойынша қозғалып, белсенді спутниктерге қауіп төндіреді.',
      'about_debris_source':
          'Деректер CelesTrak каталогынан алынған және күн сайын жаңартылады. Талдау дәліздік траекторияны болжау үшін SGP4/SDP4 алгоритмімен орындалады.',
      'open_catalog': 'Ғарыш қоқысы каталогы',
      'back_to_results': 'Нәтижелерге оралу',
      'object_details': 'Нысанның мәліметтері',
      // Catalog
      'catalog_title': 'Ғарыш қоқысы каталогы',
      'filters': 'Сүзгілер',
      'filter_debris_short': 'Ғарыш қоқысы',
      'filter_rocket_short': 'Зымыран қалдықтары',
      'filter_inactive_short': 'Белсенді емес жерсеріктер',
      'filter_active_short': 'Белсенді жерсеріктер',
      'found_objects': 'Табылған нысандар',
      'sort_by': 'Сұрыптау',
      'sort_by_distance': 'Қашықтық бойынша сұрыптау',
      'sort_by_time': 'Уақыт бойынша сұрыптау',
      'sort_distance_label': 'Қашықтық бойынша',
      'sort_time_label': 'Уақыт бойынша',
      'empty_filters': 'Таңдалған сүзгілермен нысандар жоқ',
      'reset_filters': 'Сүзгілерді тастау',
      'orbit': 'Орбита',
      'altitude': 'Биіктік',
      'distance': 'Қашықтық',
      'type': 'Тип',
      'norad': 'NORAD',
      'source': 'Дереккөз',
      'in_risks': 'Қауіпке қатысы бар',
      'yes_short': 'Иә',
      'no_short': 'Жоқ',
      'closest_distance': 'Ең жақын қашықтық',
      'approach_time_short': 'Жақындасу уақыты',
      'close': 'Жабу',
      // AI report
      'ai_report_title': 'AI-есеп',
      'ai_analysis': 'AI-талдау',
      'ai_generating': 'AI-есеп генерациясы...',
      'ai_loading_subtitle': 'Ықтимал қауіптер мен орбита деректерін талдау...',
      'ai_error': 'Есеп генерация қателігі',
      'ai_try_again': 'Қайта көру',
      'ai_footer_info': 'AI талдауы соңғы TLE деректері және орбита параметрлері негізінде жасалды.',
      'ai_tips_title': 'AI Кеңестері',
      'ai_assistant_title': 'AI Көмекші',
      'analysis_mode_real': 'Нақты SGP4 есептері негізінде есеп',
      'analysis_mode_demo': 'Демо режим: деректер кездейсоқ генерацияланған',
      'analysis_mode_sgp4_short': 'SGP4',
      'analysis_mode_demo_short': 'Демо',
      'objects_analyzed': 'Нысандар талданды',

      'unknown': 'Белгісіз',

      // Errors (network/http)
      'error_title': 'Қате',
      'error_no_internet': 'Интернетке қосылу жоқ. Байланысты тексеріп, қайта көріңіз.',
      'error_timeout': 'Сервер жауап бермеді. Біраздан соң қайта көріңіз.',
      'error_ai_unavailable': 'AI сервисі қолжетімсіз. API кілтін тексеріп, кейінірек қайталап көріңіз.',
      'error_http_4xx': 'Сұраныс қатесі. Қайта көріңіз немесе параметрлерді өзгертіңіз.',
      'error_http_5xx': 'Серверде ақау бар. Біраздан соң қайта көріңіз.',
      'error_rate_limit': 'Сұраныстар лимиті асып кетті. Біраздан соң қайта көріңіз.',
      'error_invalid_response': 'Серверден қате жауап келді. Қайта көріңіз.',
      'error_unknown': 'Белгісіз қате. Қайта көріңіз.',
    },
    'ru': {
      'app_title': 'Cosmo AI',
      // Common
      'ok': 'OK',
      'retry': 'Повторить',
      'back': 'Назад',
      'yes': 'Да',
      'no': 'Нет',
      'language': 'Язык',
      'language_auto': 'Системный (по умолчанию)',
      'language_kz': 'Казахский (основной)',
      'language_ru': 'Русский',
      'language_en': 'Английский',
      'scenario_dialog_title': 'Создать сценарий',
      'scenario_topic_label': 'Тема',
      'scenario_cancel': 'Отмена',
      'scenario_create': 'Создать',
      'scenario_topic_orbital': 'Орбитальная механика',
      'scenario_topic_debris': 'Космический мусор',
      'scenario_topic_safety': 'Безопасность полётов',
      'unit_km': 'км',
      'unit_m': 'м',

      // Info
      'info_title': 'Инфо',
      'info_tab_project': 'О проекте',
      'info_tab_objects': 'Объекты',
      'info_project_intro_title': 'Cosmo AI',
      'info_project_intro_body':
          'Приложение помогает анализировать орбиту выбранного спутника и оценивать потенциальные риски сближений с другими объектами.',
      'info_project_how_it_works_title': 'Как это работает',
      'info_project_how_it_works_body':
          'Приложение загружает TLE (Two-Line Element) из CelesTrak и рассчитывает орбиты через SGP4, чтобы искать события сближения.',
      'info_project_sources_title': 'Источники данных',
      'info_project_sources_body':
          'Орбитальные данные: CelesTrak (TLE).\nAI пояснения: OpenRouter (если доступно).',
      'info_project_disclaimer_title': 'Важно',
      'info_project_disclaimer_body':
          'Результаты носят учебный/демо характер. Для реальных решений используйте официальные источники и оценку специалистов.',
      'info_objects_intro_title': 'Об объектах',
      'info_objects_intro_body':
          'В каталоге встречаются разные типы орбитальных объектов. Ниже кратко объяснены основные различия.',
      'info_object_satellite_title': 'Спутник',
      'info_object_satellite_body':
          'Активный или управляемый космический аппарат. Используется для связи, навигации, наблюдения Земли и др.',
      'info_object_debris_title': 'Космический мусор (Debris)',
      'info_object_debris_body':
          'Обломки и мелкие фрагменты. Обычно неуправляемы и движутся на больших скоростях, повышая риск столкновений.',
      'info_object_rocket_body_title': 'Останки ракет (Rocket body)',
      'info_object_rocket_body_body':
          'Отработанная ступень или крупная часть ракеты-носителя. Из-за размеров может быть опасным объектом.',
      'info_object_inactive_satellite_title': 'Неактивный спутник',
      'info_object_inactive_satellite_body':
          'Аппарат, завершивший работу, но остающийся на орбите. Часто не маневрирует и может представлять риск.',
      'info_object_tle_title': 'Что такое NORAD и TLE?',
      'info_object_tle_body':
          'NORAD ID — каталоговый номер объекта. TLE — набор орбитальных параметров в двух строках; SGP4 использует их для расчёта положения.',
      // Setup
      'setup_title': 'Cosmo AI - Настройки',
      'select_satellite_title': '🛰️ Выберите спутник для анализа',
      'filters_title': '🔍 Фильтры объектов',
      'filters_subtitle': 'Выберите типы объектов для анализа сближений:',
      'filter_debris_title': '🗑️ Космический мусор (Debris)',
      'filter_debris_subtitle': 'Обломки разрушенных спутников и ракет',
      'filter_rocket_title': '🚀 Останки ракет (Rocket bodies)',
      'filter_rocket_subtitle': 'Отработанные ступени ракет-носителей',
      'filter_inactive_title': '🛰️ Неактивные спутники',
      'filter_inactive_subtitle': 'МКС, Тяньгун и состыкованные объекты',
      'analysis_params_title': 'Параметры анализа',
      'analysis_params_body':
          '• Временной диапазон: 24 часа\n• Шаг расчёта: 10 минут\n• Источник данных: CelesTrak TLE\n• AI-анализ: OpenRouter',
      'limit_title': 'Лимит объектов для анализа',
      'increased_limit_title': 'Увеличенный лимит: анализ займёт больше времени',
      'objects_count': 'Объектов: {count}',
      'objects_count_short': '{count} объектов',
      'start_analysis': 'Начать анализ',
      // Loading
      'loading_title': 'Анализ данных',
      'loading_connect': 'Подключение к CelesTrak...',
      'loading_debris': 'Загрузка данных о космическом мусоре...',
      'loading_rocket': 'Загрузка данных об останках ракет...',
      'loading_inactive': 'Загрузка данных о неактивных спутниках...',
      'loading_error_target': 'Не удалось загрузить данные целевого спутника',
      'loading_error': 'Ошибка при анализе',
      'loading_step_tle': 'Загрузка актуальных TLE данных',
      'loading_step_filters': 'Применение фильтров',
      'loading_step_analyze': 'Анализ сближений',
      'loading_step_report': 'Генерация AI-отчёта',
      'loading_loaded_objects': 'Загружено {count} объектов',
      'loading_analyze_start': 'Начало анализа сближений (SGP4)...',
      'analysis_error': 'Ошибка при анализе',
      // Results
      'results_title': 'Результаты анализа',
      'satellite_label': 'Спутник',
      'events_found': 'Обнаружено сближений',
      'analysis_real': 'Реальный анализ SGP4',
      'analysis_demo': 'Демо режим',
      'analyzed_of': 'Проанализировано',
      'analysis_time': 'Время анализа',
      'seconds_short': 'сек',
      'time': 'Время',
      'recommendation': 'Рекомендация',
      'no_events_found': 'Потенциальных сближений не обнаружено',
      'events_shown_far': 'Показаны ближайшие {count} объектов (все дальше 500 км)',
      'overview_button': '📊 Обзор объектов',
      'ai_report_button': 'Показать AI-отчёт',
      'results_empty_subtitle': 'Орбита сейчас безопасна.',
      'min_distance': 'Минимальное расстояние',
      'approach_time': 'Время сближения',
      'risk_level': 'Уровень риска',
      'risk_high': 'Высокий',
      'risk_medium': 'Средний',
      'risk_low': 'Низкий',
      // Overview
      'overview_title': 'Обзор космических объектов',
      'home': 'Главная',
      'stats_title': 'Статистика анализа',
      'active_satellites': 'Активные спутники',
      'space_debris': 'Космический мусор',
      'rocket_bodies': 'Останки ракет',
      'risks': 'Потенциальные риски',
      'distribution_title': 'Распределение по типам',
      'orbit_levels': 'Орбитальные уровни',
      'orbit_geo': 'GEO',
      'orbit_meo': 'MEO',
      'orbit_leo': 'LEO',
      'objects_count_suffix': ' объектов',
      'about_debris_title': 'О космическом мусоре',
      'about_debris_body':
          'Космический мусор — это неуправляемые объекты, которые продолжают двигаться по орбите и представляют угрозу активным спутникам.',
      'about_debris_source':
          'Данные получены из каталога CelesTrak и обновляются ежедневно. Анализ выполняется с использованием алгоритма SGP4/SDP4 для точного прогнозирования орбит.',
      'open_catalog': 'Каталог космического мусора',
      'back_to_results': 'Назад к результатам',
      'object_details': 'Детали объекта',
      // Catalog
      'catalog_title': 'Каталог космического мусора',
      'filters': 'Фильтры',
      'filter_debris_short': 'Космический мусор',
      'filter_rocket_short': 'Останки ракет',
      'filter_inactive_short': 'Неактивные спутники',
      'filter_active_short': 'Активные спутники',
      'found_objects': 'Найдено объектов',
      'sort_by': 'Сортировка',
      'sort_by_distance': 'Сортировка по расстоянию',
      'sort_by_time': 'Сортировка по времени',
      'sort_distance_label': 'По расстоянию',
      'sort_time_label': 'По времени',
      'empty_filters': 'Нет объектов с выбранными фильтрами',
      'reset_filters': 'Сбросить фильтры',
      'orbit': 'Орбита',
      'altitude': 'Высота',
      'distance': 'Расстояние',
      'type': 'Тип',
      'norad': 'NORAD',
      'source': 'Источник',
      'in_risks': 'Участвует в рисках',
      'yes_short': 'Да',
      'no_short': 'Нет',
      'closest_distance': 'Ближайшее расстояние',
      'approach_time_short': 'Время сближения',
      'close': 'Закрыть',
      // AI report
      'ai_report_title': 'AI-Отчёт',
      'ai_analysis': 'AI-анализ',
      'ai_generating': 'Генерация AI-отчёта...',
      'ai_loading_subtitle': 'Анализируем потенциальные риски и орбитальные данные...',
      'ai_error': 'Ошибка при генерации отчёта',
      'ai_try_again': 'Попробовать снова',
      'ai_footer_info': 'AI-анализ основан на последних TLE данных и орбитальных параметрах.',
      'ai_tips_title': 'AI советы',
      'ai_assistant_title': 'AI ассистент',
      'analysis_mode_real': 'Отчёт на основе реальных SGP4 расчётов',
      'analysis_mode_demo': 'Демо режим: данные сгенерированы случайно',
      'analysis_mode_sgp4_short': 'SGP4',
      'analysis_mode_demo_short': 'Демо',
      'objects_analyzed': 'Проанализировано объектов',

      'unknown': 'Неизвестно',

      // Errors (network/http)
      'error_title': 'Ошибка',
      'error_no_internet': 'Нет подключения к интернету. Проверьте сеть и попробуйте снова.',
      'error_timeout': 'Сервер не отвечает. Попробуйте позже.',
      'error_ai_unavailable': 'AI недоступен. Проверьте API-ключ или попробуйте позже.',
      'error_http_4xx': 'Ошибка запроса. Попробуйте снова или измените параметры.',
      'error_http_5xx': 'Проблема на стороне сервера. Попробуйте позже.',
      'error_rate_limit': 'Превышен лимит запросов. Попробуйте позже.',
      'error_invalid_response': 'Некорректный ответ сервера. Попробуйте снова.',
      'error_unknown': 'Неизвестная ошибка. Попробуйте снова.',
    },
    'en': {
      'app_title': 'Cosmo AI',
      // Common
      'ok': 'OK',
      'retry': 'Retry',
      'back': 'Back',
      'yes': 'Yes',
      'no': 'No',
      'language': 'Language',
      'language_auto': 'System (default)',
      'language_kz': 'Kazakh (primary)',
      'language_ru': 'Russian',
      'language_en': 'English',
      'scenario_dialog_title': 'Create scenario',
      'scenario_topic_label': 'Topic',
      'scenario_cancel': 'Cancel',
      'scenario_create': 'Create',
      'scenario_topic_orbital': 'Orbital mechanics',
      'scenario_topic_debris': 'Space debris',
      'scenario_topic_safety': 'Flight safety',
      'unit_km': 'km',
      'unit_m': 'm',

      // Info
      'info_title': 'Info',
      'info_tab_project': 'About project',
      'info_tab_objects': 'Objects',
      'info_project_intro_title': 'Cosmo AI',
      'info_project_intro_body':
          'This app helps analyze a satellite\'s orbit and evaluate potential conjunction risks with nearby objects.',
      'info_project_how_it_works_title': 'How it works',
      'info_project_how_it_works_body':
          'The app loads TLE (Two-Line Element) data from CelesTrak and computes orbits via SGP4 to search for conjunction events.',
      'info_project_sources_title': 'Data sources',
      'info_project_sources_body':
          'Orbital data: CelesTrak (TLE).\nAI explanations: OpenRouter (when available).',
      'info_project_disclaimer_title': 'Disclaimer',
      'info_project_disclaimer_body':
          'Results are for education/demo purposes. For real decisions use official sources and expert assessment.',
      'info_objects_intro_title': 'About objects',
      'info_objects_intro_body':
          'The catalog contains various orbital object types. Below are the main differences.',
      'info_object_satellite_title': 'Satellite',
      'info_object_satellite_body':
          'Active or controlled spacecraft used for communications, navigation, Earth observation, etc.',
      'info_object_debris_title': 'Space debris (Debris)',
      'info_object_debris_body':
          'Fragments and small pieces. Typically uncontrolled and moving at high speed, increasing collision risk.',
      'info_object_rocket_body_title': 'Rocket body',
      'info_object_rocket_body_body':
          'A spent stage or large part of a launch vehicle. Its size can make it hazardous.',
      'info_object_inactive_satellite_title': 'Inactive satellite',
      'info_object_inactive_satellite_body':
          'A spacecraft that ended service but remains in orbit. Often non-maneuverable and potentially risky.',
      'info_object_tle_title': 'What are NORAD and TLE?',
      'info_object_tle_body':
          'NORAD ID is an object’s catalog number. TLE is a two-line set of orbital parameters; SGP4 uses it to compute position.',

      // Setup
      'setup_title': 'Cosmo AI - Setup',
      'select_satellite_title': '🛰️ Choose a satellite for analysis',
      'filters_title': '🔍 Object filters',
      'filters_subtitle': 'Select object types for conjunction analysis:',
      'filter_debris_title': '🗑️ Space debris (Debris)',
      'filter_debris_subtitle': 'Fragments of broken satellites and rockets',
      'filter_rocket_title': '🚀 Rocket bodies',
      'filter_rocket_subtitle': 'Spent launch vehicle stages',
      'filter_inactive_title': '🛰️ Inactive satellites',
      'filter_inactive_subtitle': 'ISS, Tiangong, and docked objects',
      'analysis_params_title': 'Analysis parameters',
      'analysis_params_body':
          '• Time range: 24 hours\n• Step: 10 minutes\n• Data source: CelesTrak TLE\n• AI analysis: OpenRouter',
      'limit_title': 'Object limit for analysis',
      'increased_limit_title': 'Increased limit: analysis will take longer',
      'objects_count': 'Objects: {count}',
      'objects_count_short': '{count} objects',
      'start_analysis': 'Start analysis',

      // Loading
      'loading_title': 'Data analysis',
      'loading_connect': 'Connecting to CelesTrak...',
      'loading_debris': 'Loading space debris...',
      'loading_rocket': 'Loading rocket bodies...',
      'loading_inactive': 'Loading inactive satellites...',
      'loading_error_target': 'Failed to load target satellite data',
      'loading_error': 'Analysis error',
      'loading_step_tle': 'Loading up-to-date TLE data',
      'loading_step_filters': 'Applying filters',
      'loading_step_analyze': 'Analyzing conjunctions',
      'loading_step_report': 'Generating AI report',
      'loading_loaded_objects': 'Loaded {count} objects',
      'loading_analyze_start': 'Starting conjunction analysis (SGP4)...',
      'analysis_error': 'Analysis error',

      // Results
      'results_title': 'Analysis results',
      'satellite_label': 'Satellite',
      'events_found': 'Conjunctions found',
      'analysis_real': 'Real SGP4 analysis',
      'analysis_demo': 'Demo mode',
      'analyzed_of': 'Analyzed',
      'analysis_time': 'Analysis time',
      'seconds_short': 'sec',
      'time': 'Time',
      'recommendation': 'Recommendation',
      'no_events_found': 'No potential conjunctions found',
      'events_shown_far': 'Showing nearest {count} objects (all farther than 500 km)',
      'overview_button': '📊 Objects overview',
      'ai_report_button': 'Show AI report',
      'results_empty_subtitle': 'Orbit is safe for now.',
      'min_distance': 'Minimum distance',
      'approach_time': 'Approach time',
      'risk_level': 'Risk level',
      'risk_high': 'High',
      'risk_medium': 'Medium',
      'risk_low': 'Low',

      // Overview
      'overview_title': 'Space objects overview',
      'home': 'Home',
      'stats_title': 'Analysis statistics',
      'active_satellites': 'Active satellites',
      'space_debris': 'Space debris',
      'rocket_bodies': 'Rocket bodies',
      'risks': 'Potential risks',
      'distribution_title': 'Distribution by type',
      'orbit_levels': 'Orbital levels',
      'orbit_geo': 'GEO',
      'orbit_meo': 'MEO',
      'orbit_leo': 'LEO',
      'objects_count_suffix': ' objects',
      'about_debris_title': 'About space debris',
      'about_debris_body':
          'Space debris are uncontrolled objects that continue orbiting and pose a threat to active satellites.',
      'about_debris_source':
          'Data comes from the CelesTrak catalog and is updated daily. Analysis uses SGP4/SDP4 to forecast orbits.',
      'open_catalog': 'Space debris catalog',
      'back_to_results': 'Back to results',
      'object_details': 'Object details',

      // Catalog
      'catalog_title': 'Space debris catalog',
      'filters': 'Filters',
      'filter_debris_short': 'Space debris',
      'filter_rocket_short': 'Rocket bodies',
      'filter_inactive_short': 'Inactive satellites',
      'filter_active_short': 'Active satellites',
      'found_objects': 'Objects found',
      'sort_by': 'Sort',
      'sort_by_distance': 'Sort by distance',
      'sort_by_time': 'Sort by time',
      'sort_distance_label': 'By distance',
      'sort_time_label': 'By time',
      'empty_filters': 'No objects with selected filters',
      'reset_filters': 'Reset filters',
      'orbit': 'Orbit',
      'altitude': 'Altitude',
      'distance': 'Distance',
      'type': 'Type',
      'norad': 'NORAD',
      'source': 'Source',
      'in_risks': 'In risks',
      'yes_short': 'Yes',
      'no_short': 'No',
      'closest_distance': 'Closest distance',
      'approach_time_short': 'Approach time',
      'close': 'Close',

      // AI report
      'ai_report_title': 'AI Report',
      'ai_analysis': 'AI analysis',
      'ai_generating': 'Generating AI report...',
      'ai_loading_subtitle': 'Analyzing potential risks and orbital data...',
      'ai_error': 'Error generating report',
      'ai_try_again': 'Try again',
      'ai_footer_info': 'AI analysis is based on the latest TLE data and orbital parameters.',
      'ai_tips_title': 'AI tips',
      'ai_assistant_title': 'AI Assistant',
      'analysis_mode_real': 'Report based on real SGP4 calculations',
      'analysis_mode_demo': 'Demo mode: data is randomly generated',
      'analysis_mode_sgp4_short': 'SGP4',
      'analysis_mode_demo_short': 'Demo',
      'objects_analyzed': 'Objects analyzed',

      'unknown': 'Unknown',

      // Errors (network/http)
      'error_title': 'Error',
      'error_no_internet': 'No internet connection. Check the network and try again.',
      'error_timeout': 'Server not responding. Try again later.',
      'error_ai_unavailable': 'AI is unavailable. Check the API key or try again later.',
      'error_http_4xx': 'Request error. Try again or change parameters.',
      'error_http_5xx': 'Server issue. Try again later.',
      'error_rate_limit': 'Request limit exceeded. Try again later.',
      'error_invalid_response': 'Invalid server response. Try again.',
      'error_unknown': 'Unknown error. Try again.',
    },
  };

  String t(String key) {
    final values = _localizedValues[locale.languageCode] ?? _localizedValues['ru']!;
    return values[key] ?? key;
  }

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
