import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';
import 'package:finance_copilot/application/providers/insight_provider.dart';
import 'package:intl/intl.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  final TextEditingController _queryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load current month insights
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(insightProvider.notifier).loadMonthlyInsights(currentMonth);
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('AI Insights'),
      ),
      body: Column(
        children: [
          // Monthly Summary Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.psychology,
                            color: AppTheme.accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Monthly Summary',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Consumer(
                      builder: (context, ref, child) {
                        final insightState = ref.watch(insightProvider);
                        if (insightState.isLoading && insightState.monthlySummary == null) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        return Text(
                          insightState.monthlySummary ?? 'No insights available',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            height: 1.5,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
                        ref.read(insightProvider.notifier).loadMonthlyInsights(currentMonth);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh Insights'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Query Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ask AI',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _queryController,
                      decoration: InputDecoration(
                        hintText: 'e.g., Why did I overspend on food last month?',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.send, color: AppTheme.accent),
                          onPressed: () {
                            _handleQuery();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Chat History
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final insightState = ref.watch(insightProvider);
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ...insightState.chatHistory.map((msg) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildChatBubble(
                          message: msg.message,
                          isUser: msg.isUser,
                        ),
                      );
                    }).toList(),
                    if (insightState.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble({
    required String message,
    required bool isUser,
  }) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.accent : AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isUser ? AppTheme.backgroundDark : AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  void _handleQuery() {
    final query = _queryController.text.trim();
    if (query.isEmpty) return;

    ref.read(insightProvider.notifier).queryAI(query);
    _queryController.clear();
  }
}

