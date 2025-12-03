import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/data/remote/api_client.dart';
import 'package:finance_copilot/application/providers/auth_provider.dart';

final insightProvider = StateNotifierProvider<InsightNotifier, InsightState>((ref) {
  return InsightNotifier(ref.read(apiClientProvider));
});

class InsightState {
  final String? monthlySummary;
  final List<ChatMessage> chatHistory;
  final bool isLoading;
  final String? error;

  InsightState({
    this.monthlySummary,
    this.chatHistory = const [],
    this.isLoading = false,
    this.error,
  });

  InsightState copyWith({
    String? monthlySummary,
    List<ChatMessage>? chatHistory,
    bool? isLoading,
    String? error,
  }) {
    return InsightState(
      monthlySummary: monthlySummary ?? this.monthlySummary,
      chatHistory: chatHistory ?? this.chatHistory,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChatMessage {
  final String message;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.message,
    required this.isUser,
    required this.timestamp,
  });
}

class InsightNotifier extends StateNotifier<InsightState> {
  final ApiClient _apiClient;

  InsightNotifier(this._apiClient) : super(InsightState());

  Future<void> loadMonthlyInsights(String month) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiClient.getInsights(month);
      state = state.copyWith(
        monthlySummary: response['insight'] as String? ?? response['summary'] as String?,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> queryAI(String query) async {
    // Add user message to chat
    final userMessage = ChatMessage(
      message: query,
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      chatHistory: [...state.chatHistory, userMessage],
      isLoading: true,
      error: null,
    );

    try {
      final response = await _apiClient.queryAI({'query': query});
      final aiMessage = ChatMessage(
        message: response['insight'] as String? ?? 'No response',
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        chatHistory: [...state.chatHistory, aiMessage],
        isLoading: false,
      );
    } catch (e) {
      final errorMessage = ChatMessage(
        message: 'Error: ${e.toString()}',
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        chatHistory: [...state.chatHistory, errorMessage],
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearChat() {
    state = state.copyWith(chatHistory: []);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

