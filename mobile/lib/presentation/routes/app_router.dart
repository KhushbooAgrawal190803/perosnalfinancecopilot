import 'package:flutter/material.dart';
import 'package:finance_copilot/presentation/screens/splash_screen.dart';
import 'package:finance_copilot/presentation/screens/onboarding_screen.dart';
import 'package:finance_copilot/presentation/screens/auth/login_screen.dart';
import 'package:finance_copilot/presentation/screens/auth/signup_screen.dart';
import 'package:finance_copilot/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:finance_copilot/presentation/screens/transactions/transactions_screen.dart';
import 'package:finance_copilot/presentation/screens/budgets/budgets_screen.dart';
import 'package:finance_copilot/presentation/screens/insights/insights_screen.dart';
import 'package:finance_copilot/presentation/screens/analytics/analytics_screen.dart';
import 'package:finance_copilot/presentation/screens/settings/settings_screen.dart';
import 'package:finance_copilot/presentation/screens/profile/profile_screen.dart';
import 'package:finance_copilot/presentation/screens/transactions/transaction_details_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  static const String transactions = '/transactions';
  static const String budgets = '/budgets';
  static const String insights = '/insights';
  static const String analytics = '/analytics';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String transactionDetails = '/transaction-details';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/onboarding':
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/signup':
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case '/dashboard':
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case '/transactions':
        return MaterialPageRoute(builder: (_) => const TransactionsScreen());
      case '/budgets':
        return MaterialPageRoute(builder: (_) => const BudgetsScreen());
      case '/insights':
        return MaterialPageRoute(builder: (_) => const InsightsScreen());
      case '/analytics':
        return MaterialPageRoute(builder: (_) => const AnalyticsScreen());
      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case '/transaction-details':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => TransactionDetailsScreen(
            transactionId: args['transactionId'] as String,
            merchant: args['merchant'] as String,
            amount: args['amount'] as double,
            category: args['category'] as String,
            date: args['date'] as DateTime,
            description: args['description'] as String?,
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route ${settings.name} not found'),
            ),
          ),
        );
    }
  }
}

