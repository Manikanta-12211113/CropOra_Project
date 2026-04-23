import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../core/api_client.dart';
import 'package:dio/dio.dart';
import 'package:frontend/l10n/app_localizations.dart';

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String selectedLanguage;
  final String? error;

  ChatState({
    required this.messages,
    this.isLoading = false,
    this.selectedLanguage = 'English',
    this.error,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? selectedLanguage,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      error: error,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier() : super(ChatState(messages: [
    ChatMessage(text: "Hello! I am CropOra's AI Assistant. How can I help you with your farming today?", isUser: false)
  ]));

  void setLanguage(String lang) {
    state = state.copyWith(selectedLanguage: lang);
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    
    // Add user message to UI
    final currentMsgs = List<ChatMessage>.from(state.messages);
    currentMsgs.add(ChatMessage(text: text, isUser: true));
    state = state.copyWith(messages: currentMsgs, isLoading: true, error: null);

    try {
      final response = await apiClient.post('/chat', data: {
        'message': text,
        'language': state.selectedLanguage
      });
      
      final reply = response.data['reply'] ?? "I couldn't process this right now.";
      
      final newMsgs = List<ChatMessage>.from(state.messages);
      newMsgs.add(ChatMessage(text: reply, isUser: false));
      state = state.copyWith(messages: newMsgs, isLoading: false);

    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false, 
        error: e.response?.data['detail'] ?? 'Connection error. Please try again.'
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier();
});

class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  // Language label + API language code pairs
  final List<Map<String, String>> _languages = [
    {'label': 'English', 'code': 'English'},
    {'label': 'हिन्दी', 'code': 'Hindi'},
    {'label': 'తెలుగు', 'code': 'Telugu'},
    {'label': 'മലയാളം', 'code': 'Malayalam'},
    {'label': 'தமிழ்', 'code': 'Tamil'},
    {'label': 'ಕನ್ನಡ', 'code': 'Kannada'},
    {'label': 'ਪੰਜਾਬੀ', 'code': 'Punjabi'},
  ];

  final List<String> _quickSuggestions = [
    'How to grow wheat? 🌾',
    'My soil pH is 5.0 🌱',
    'Rice pest control 🐛',
    'Drip irrigation tips 💧',
    'PM-Kisan scheme 🏛️',
    'Tomato diseases 🍅',
  ];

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

  void _handleSend() {
    if (_controller.text.trim().isEmpty) return;
    ref.read(chatProvider.notifier).sendMessage(_controller.text);
    _controller.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatProvider);

    final loc = AppLocalizations.of(context);
    // Listen to error state
    ref.listen<ChatState>(chatProvider, (prev, next) {
      if (next.error != null && prev?.error != next.error) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.error!)));
      }
      if (prev?.messages.length != next.messages.length) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceHighlight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.primary,
              radius: 16,
              child: Icon(Icons.psychology, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loc?.krishiBot ?? 'KrishiBot AI', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                Text(loc?.farmingExpert ?? 'Farming expert • Always active', style: AppTextStyles.caption.copyWith(color: AppColors.primaryLight)),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: state.selectedLanguage,
                icon: const Icon(Icons.language, color: AppColors.primaryLight),
                dropdownColor: AppColors.surface,
                style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
                items: _languages.map((lang) {
                  return DropdownMenuItem<String>(
                    value: lang['code']!,
                    child: Text(lang['label']!),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    ref.read(chatProvider.notifier).setLanguage(newValue);
                  }
                },
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: state.messages.length + (state.isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == state.messages.length && state.isLoading) {
                        return _buildTypingIndicator(context);
                      }
                      final msg = state.messages[index];
                      return _buildChatBubble(msg);
                    },
                  ),
          ),
          const SizedBox(height: 100), // Added space for bottomSheet
        ],
      ),
      bottomSheet: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildQuickQuestions(context),
          _buildMessageInput(context),
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
        decoration: BoxDecoration(
          color: msg.isUser ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(24),
            topRight: const Radius.circular(24),
            bottomLeft: Radius.circular(msg.isUser ? 24 : 4),
            bottomRight: Radius.circular(msg.isUser ? 4 : 24),
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: SelectableText(
          msg.text,
          style: AppTextStyles.body2.copyWith(
            color: msg.isUser ? Colors.white : AppColors.textPrimary,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(24),
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryLight),
            ),
            const SizedBox(width: 12),
            Text(loc?.processing ?? 'Processing...', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16).copyWith(bottom: 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighlight,
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: AppColors.textPrimary),
                maxLines: 3,
                minLines: 1,
                decoration: InputDecoration(
                  hintText: loc?.chatHint ?? 'Ask about crops, soil, pests, schemes...',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
                onSubmitted: (_) => _handleSend(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _handleSend,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildQuickQuestions(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: AppColors.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _quickSuggestions.map((suggestion) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(suggestion, style: const TextStyle(fontSize: 12)),
                onPressed: () {
                  _controller.text = suggestion.replaceAll(RegExp(r'[🌾🌱🐛💧🏛️🍅]'), '').trim();
                  _handleSend();
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildWelcomeWithSuggestions(ChatState state) {
    final loc = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChatBubble(state.messages.first),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(loc?.quickQuestions ?? '💡 Quick Questions:', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _quickSuggestions.map((suggestion) {
              return GestureDetector(
                onTap: () {
                  _controller.text = suggestion.replaceAll(RegExp(r'[🌾🌱🐛💧🏛️🍅]'), '').trim();
                  _handleSend();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
                  ),
                  child: Text(suggestion, style: AppTextStyles.caption.copyWith(color: AppColors.primaryLight)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
