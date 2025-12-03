import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/data/local/storage_service.dart';

final currencyProvider = StateNotifierProvider<CurrencyNotifier, CurrencyState>((ref) {
  return CurrencyNotifier();
});

class CurrencyState {
  final String selectedCurrency;
  final Map<String, CurrencyInfo> currencies;

  CurrencyState({
    this.selectedCurrency = 'USD',
    Map<String, CurrencyInfo>? currencies,
  }) : currencies = currencies ?? _defaultCurrencies;

  CurrencyState copyWith({
    String? selectedCurrency,
    Map<String, CurrencyInfo>? currencies,
  }) {
    return CurrencyState(
      selectedCurrency: selectedCurrency ?? this.selectedCurrency,
      currencies: currencies ?? this.currencies,
    );
  }

  CurrencyInfo get currentCurrency => currencies[selectedCurrency]!;

  static final Map<String, CurrencyInfo> _defaultCurrencies = {
    'USD': CurrencyInfo(code: 'USD', symbol: '\$', name: 'US Dollar', rate: 1.0),
    'EUR': CurrencyInfo(code: 'EUR', symbol: '€', name: 'Euro', rate: 0.92),
    'GBP': CurrencyInfo(code: 'GBP', symbol: '£', name: 'British Pound', rate: 0.79),
    'INR': CurrencyInfo(code: 'INR', symbol: '₹', name: 'Indian Rupee', rate: 83.12),
    'JPY': CurrencyInfo(code: 'JPY', symbol: '¥', name: 'Japanese Yen', rate: 149.50),
    'AUD': CurrencyInfo(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar', rate: 1.52),
    'CAD': CurrencyInfo(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar', rate: 1.36),
    'CHF': CurrencyInfo(code: 'CHF', symbol: 'Fr', name: 'Swiss Franc', rate: 0.88),
    'CNY': CurrencyInfo(code: 'CNY', symbol: '¥', name: 'Chinese Yuan', rate: 7.24),
    'AED': CurrencyInfo(code: 'AED', symbol: 'د.إ', name: 'UAE Dirham', rate: 3.67),
  };
}

class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;
  final double rate; // Rate relative to USD

  CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.rate,
  });
}

class CurrencyNotifier extends StateNotifier<CurrencyState> {
  CurrencyNotifier() : super(CurrencyState()) {
    _loadSavedCurrency();
  }

  Future<void> _loadSavedCurrency() async {
    final savedCurrency = await StorageService.getString('selected_currency');
    if (savedCurrency != null && state.currencies.containsKey(savedCurrency)) {
      state = state.copyWith(selectedCurrency: savedCurrency);
    }
  }

  Future<void> setCurrency(String currencyCode) async {
    if (state.currencies.containsKey(currencyCode)) {
      state = state.copyWith(selectedCurrency: currencyCode);
      await StorageService.setString('selected_currency', currencyCode);
    }
  }

  String formatAmount(double amount, {bool showSymbol = true}) {
    final currency = state.currentCurrency;
    final convertedAmount = amount * currency.rate;
    
    if (showSymbol) {
      return '${currency.symbol}${convertedAmount.toStringAsFixed(2)}';
    }
    return convertedAmount.toStringAsFixed(2);
  }

  double convertFromUSD(double usdAmount) {
    return usdAmount * state.currentCurrency.rate;
  }

  double convertToUSD(double amount) {
    return amount / state.currentCurrency.rate;
  }
}

