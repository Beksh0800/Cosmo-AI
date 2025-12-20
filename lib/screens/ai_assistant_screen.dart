import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/openrouter_service.dart';
import '../models/chat_message.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_exception.dart';

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  AIAssistantScreenState createState() => AIAssistantScreenState();
}

class AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Add initial greeting
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _addInitialGreeting();
    });
  }

  void _addInitialGreeting() {
    final languageCode = AppLocalizations.of(context).locale.languageCode;
    final isRu = languageCode == 'ru';
    final isEn = languageCode == 'en';
    
    final greeting = isRu
        ? 'Привет! Я SpaceGuardian AI. Я могу помочь разобраться в орбитальной механике, объяснить сложные термины или сгенерировать учебный сценарий. О чём хотите узнать?'
        : isEn
            ? 'Hi! I am SpaceGuardian AI. I can help you understand orbital mechanics, explain complex terms, or generate a learning scenario. What would you like to explore?'
            : 'Сәлем! Мен SpaceGuardian AI-мын. Мен сізге орбиталық механиканы түсінуге, күрделі терминдерді түсіндіруге немесе оқу сценарийін жасауға көмектесе аламын. Не туралы білгіңіз келеді?';

    setState(() {
      _messages.add(ChatMessage(
        id: 'init',
        content: greeting,
        role: 'assistant',
      ));
    });
  }

  Future<void> _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(
      id: DateTime.now().toString(),
      content: text,
      role: 'user',
    );

    setState(() {
      _messages.add(userMessage);
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    final openRouterService = Provider.of<OpenRouterService>(context, listen: false);
    final languageCode = AppLocalizations.of(context).locale.languageCode;

    try {
      // Check for special commands like "generate scenario"
      // For now, just simple chat
      final response = await openRouterService.chatWithAI(text, languageCode);
      
      final aiMessage = ChatMessage(
        id: DateTime.now().toString(),
        content: response,
        role: 'assistant',
      );

      if (mounted) {
        setState(() {
          _messages.add(aiMessage);
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            id: DateTime.now().toString(),
            content: AppLocalizations.of(context).t(e.localizationKey),
            role: 'assistant',
            isError: true,
          ));
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            id: DateTime.now().toString(),
            content: AppLocalizations.of(context).t('error_unknown'),
            role: 'assistant',
            isError: true,
          ));
          _isLoading = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final languageCode = s.locale.languageCode;
    final isRu = languageCode == 'ru';
    final isEn = languageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('ai_assistant_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.school),
            tooltip: s.t('scenario_dialog_title'),
            onPressed: () {
              _showScenarioDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: LinearProgressIndicator(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.05 * 255).round()),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: isRu ? 'Спросите что-нибудь...' : 'Бірдеңе сұраңыз...',
                        filled: true,
                        fillColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withAlpha((0.5 * 255).round()),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28.0),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                      ),
                      onSubmitted: _handleSubmitted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton(
                    onPressed: () => _handleSubmitted(_controller.text),
                    elevation: 0,
                    mini: true,
                    child: const Icon(Icons.arrow_upward),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.role == 'user';
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    final align = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final backgroundColor = isUser ? colorScheme.primaryContainer : colorScheme.surfaceContainerHighest;
    final textColor = isUser ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: message.isError ? colorScheme.errorContainer : backgroundColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: isUser ? const Radius.circular(20) : Radius.circular(4),
                bottomRight: isUser ? Radius.circular(4) : const Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.content,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: message.isError ? colorScheme.onErrorContainer : textColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: (message.isError ? colorScheme.onErrorContainer : textColor)
                          .withAlpha((0.7 * 255).round()),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showScenarioDialog(BuildContext context) {
    final s = AppLocalizations.of(context);
    final languageCode = s.locale.languageCode;
    final isRu = languageCode == 'ru';
    final isEn = languageCode == 'en';

    final topics = [
      s.t('scenario_topic_orbital'),
      s.t('scenario_topic_debris'),
      s.t('scenario_topic_safety'),
    ];
    String selectedTopic = topics.first;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(s.t('scenario_dialog_title')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    value: selectedTopic,
                    isExpanded: true,
                    items: topics.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedTopic = val!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(s.t('scenario_cancel')),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _generateScenario(selectedTopic);
                  },
                  child: Text(s.t('scenario_create')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _generateScenario(String topic) async {
    final s = AppLocalizations.of(context);
    final languageCode = s.locale.languageCode;
    final isRu = languageCode == 'ru';
    final isEn = languageCode == 'en';
    setState(() {
      _isLoading = true;
      _messages.add(ChatMessage(
        id: DateTime.now().toString(),
        content: isRu
            ? 'Генерирую учебный сценарий по теме "$topic"...'
            : isEn
                ? 'Generating a learning scenario on "$topic"...'
                : '"$topic" тақырыбы бойынша оқу сценарийін дайындаудамын...',
        role: 'assistant',
      ));
    });

    final openRouterService = Provider.of<OpenRouterService>(context, listen: false);

    try {
      final jsonStr = await openRouterService.generateEducationalScenario(
        topic, 
        'beginner', 
        languageCode
      );
      final formatted = _formatScenario(jsonStr, languageCode);

      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            id: DateTime.now().toString(),
            content: formatted,
            role: 'assistant',
          ));
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            id: DateTime.now().toString(),
            content: AppLocalizations.of(context).t(e.localizationKey),
            role: 'assistant',
            isError: true,
          ));
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
           _messages.add(ChatMessage(
            id: DateTime.now().toString(),
            content: AppLocalizations.of(context).t('error_unknown'),
            role: 'assistant',
            isError: true,
          ));
          _isLoading = false;
        });
      }
    }
  }

  String _formatScenario(String raw, String languageCode) {
    final isRu = languageCode == 'ru';
    final isEn = languageCode == 'en';
    try {
      final decoded = Map<String, dynamic>.from(jsonDecode(raw));
      final buffer = StringBuffer();

      if (decoded['title'] != null) {
        buffer.writeln('📘 ${decoded['title']}');
      }
      if (decoded['description'] != null) {
        buffer.writeln(decoded['description']);
        buffer.writeln();
      }
      if (decoded['difficulty'] != null) {
        final difficultyRaw = decoded['difficulty']?.toString().toLowerCase();
        String difficultyLabel = decoded['difficulty']?.toString() ?? '';
        if (isRu) {
          if (difficultyRaw == 'beginner' || difficultyRaw == 'начальный') {
            difficultyLabel = 'начальный';
          } else if (difficultyRaw == 'intermediate' || difficultyRaw == 'средний') {
            difficultyLabel = 'средний';
          } else if (difficultyRaw == 'advanced' || difficultyRaw == 'продвинутый') {
            difficultyLabel = 'продвинутый';
          }
        } else if (isEn) {
          if (difficultyRaw == 'beginner' || difficultyRaw == 'начальный' || difficultyRaw == 'бастапқы') {
            difficultyLabel = 'beginner';
          } else if (difficultyRaw == 'intermediate' || difficultyRaw == 'средний' || difficultyRaw == 'орта') {
            difficultyLabel = 'intermediate';
          } else if (difficultyRaw == 'advanced' || difficultyRaw == 'продвинутый' || difficultyRaw == 'күрделі') {
            difficultyLabel = 'advanced';
          }
        } else {
          if (difficultyRaw == 'beginner' || difficultyRaw == 'бастапқы') {
            difficultyLabel = 'бастапқы';
          } else if (difficultyRaw == 'intermediate' || difficultyRaw == 'орта') {
            difficultyLabel = 'орта';
          } else if (difficultyRaw == 'advanced' || difficultyRaw == 'күрделі') {
            difficultyLabel = 'күрделі';
          }
        }
        buffer.writeln('▫️ $difficultyLabel');
      }

      final steps = decoded['steps'];
      if (steps is List) {
        for (var i = 0; i < steps.length; i++) {
          final step = steps[i];
          if (step is Map<String, dynamic>) {
            buffer.writeln('\n${i + 1}) ${step['task'] ?? ''}');
            final hints = step['hints'];
            if (hints is List && hints.isNotEmpty) {
              for (final hint in hints) {
                buffer.writeln('   • $hint');
              }
            }
            if (step['correctAnswer'] != null) {
              buffer.writeln('   ✅ ${step['correctAnswer']}');
            }
          }
        }
      }

      final formatted = buffer.toString().trim();
      return formatted.isEmpty ? raw : formatted;
    } catch (_) {
      return raw;
    }
  }
}
