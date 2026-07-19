import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:groq_sdk/groq_sdk.dart';
import '../models/chat_message.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool isListening;
  final bool isTyping;

  ChatState({
    this.messages = const [],
    this.isListening = false,
    this.isTyping = false,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isListening,
    bool? isTyping,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isListening: isListening ?? this.isListening,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  late final Groq _groq;
  late GroqChat _chat;
  late final SpeechToText _speechToText;
  late final FlutterTts _flutterTts;

  bool _isInitialized = false;

  // WARNING: In a production app, do not hardcode your API key.
  // We use fromEnvironment so it can be passed safely during build/run without committing it.
  static const _apiKey = String.fromEnvironment('GROQ_API_KEY', defaultValue: 'YOUR_API_KEY_HERE');

  final String backgroundData = "Current State: Soil Moisture is 80%, Weather is rainy, Cardamom market price is ₹2500/kg.";
  final String systemPrompt = 'You are Agro Guardian, an expert, friendly agricultural AI assistant designed for farmers in Kerala. Your communication must be extremely concise, practical, and easily understandable. You specialize in crops like Cardamom,tomato,brinjal and Black Pepper. Base your answers on the injected background data. Speak simply as a friendly man in a soothening male voice  so a farmer in the field can easily understand.';

  @override
  ChatState build() {
    _initServices();
    return ChatState(
      messages: [
        ChatMessage(
          id: 'initial',
          text: 'Hello! I am your Agro Guardian. How can I assist you with your farm today?',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ],
    );
  }

  Future<void> _initServices() async {
    // 1. Initialize Groq
    _groq = Groq(_apiKey);
    // Start a new chat using llama-3.1-8b-instant with lower maxTokens to prevent rate limit (TPM 6000)
    _chat = _groq.startNewChat(
      GroqModels.llama31_8b_instant,
      settings: GroqChatSettings(
        maxTokens: 512,
      ),
    );

    // 2. Initialize TTS
    _flutterTts = FlutterTts();
    await _flutterTts.setLanguage("en-IN");
    await _flutterTts.setPitch(1.0);

    // 3. Initialize STT
    _speechToText = SpeechToText();
    _isInitialized = await _speechToText.initialize(
      onError: (error) => _stopListeningWithError(),
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          state = state.copyWith(isListening: false);
        }
      },
    );
  }

  void _stopListeningWithError() {
    state = state.copyWith(isListening: false);
  }

  Future<void> startListening() async {
    if (!_isInitialized) {
      _isInitialized = await _speechToText.initialize();
    }
    
    if (_isInitialized) {
      state = state.copyWith(isListening: true);
      // Wait briefly to allow TTS to stop if it was playing
      await _flutterTts.stop();
      
      await _speechToText.listen(
        onResult: (result) {
          if (result.finalResult) {
            state = state.copyWith(isListening: false);
            sendMessage(result.recognizedWords);
          }
        },
      );
    }
  }

  Future<void> stopListening() async {
    await _speechToText.stop();
    state = state.copyWith(isListening: false);
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add User Message to UI
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isTyping: true,
    );

    try {
      // Append background data and system prompt to the message for contextual awareness.
      // Since GroqChat retains history, we inject it inline.
      final combinedPrompt = "[System]: $systemPrompt\n\n[Background Context: $backgroundData]\n\n[User]: $text";
      
      // Call Groq API
      final (response, _) = await _chat.sendMessage(combinedPrompt);
      final aiResponseText = response.choices.first.message.trim();

      // Add AI Message to UI
      final aiMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: aiResponseText,
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isTyping: false,
      );

      // Speak the response
      await _flutterTts.speak(aiResponseText);

    } catch (e) {
      print("Groq API Error: $e");
      // Handle error gracefully
      final errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: "Sorry, I am having trouble connecting to the server. ($e)",
        isUser: false,
        timestamp: DateTime.now(),
      );
      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        isTyping: false,
      );
    }
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(() {
  return ChatNotifier();
});
