import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';
import 'package:finance_copilot/application/providers/auth_provider.dart';
import 'package:finance_copilot/application/providers/currency_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricSupport();
  }

  Future<void> _checkBiometricSupport() async {
    final isAvailable = await _localAuth.canCheckBiometrics;
    setState(() {
      _biometricEnabled = isAvailable;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Account Section
          _buildSectionHeader('Account'),
          _buildSettingTile(
            icon: Icons.person,
            title: 'Profile',
            subtitle: 'Manage your account information',
            onTap: () {
              Navigator.of(context).pushNamed('/profile');
            },
          ),
          _buildSettingTile(
            icon: Icons.lock,
            title: 'Security',
            subtitle: 'Change password and security settings',
            onTap: () {
              // Navigate to security
            },
          ),
          
          // App Settings
          _buildSectionHeader('App Settings'),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint, color: AppTheme.accent),
            title: const Text('Biometric Authentication'),
            subtitle: const Text('Use fingerprint or face ID to unlock'),
            value: _biometricEnabled,
            onChanged: (value) async {
              if (value) {
                final didAuthenticate = await _localAuth.authenticate(
                  localizedReason: 'Enable biometric authentication',
                  options: const AuthenticationOptions(
                    biometricOnly: true,
                  ),
                );
                if (didAuthenticate) {
                  setState(() {
                    _biometricEnabled = true;
                  });
                }
              } else {
                setState(() {
                  _biometricEnabled = false;
                });
              }
            },
          ),
          Consumer(
            builder: (context, ref, child) {
              final currencyState = ref.watch(currencyProvider);
              return _buildSettingTile(
                icon: Icons.language,
                title: 'Currency',
                subtitle: '${currencyState.currentCurrency.code} - ${currencyState.currentCurrency.name}',
                onTap: () {
                  _showCurrencyDialog();
                },
              );
            },
          ),
          _buildSettingTile(
            icon: Icons.download,
            title: 'Export Data',
            subtitle: 'Download your transaction data',
            onTap: () {
              _exportData();
            },
          ),
          
          // About
          _buildSectionHeader('About'),
          _buildSettingTile(
            icon: Icons.info,
            title: 'App Version',
            subtitle: '1.0.0',
            onTap: null,
          ),
          _buildSettingTile(
            icon: Icons.privacy_tip,
            title: 'Privacy Policy',
            subtitle: 'Read our privacy policy',
            onTap: () {
              // Open privacy policy
            },
          ),
          
          // Logout
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () {
                _showLogoutDialog();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                foregroundColor: AppTheme.textPrimary,
              ),
              child: const Text('Logout'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.accent),
        title: Text(title, style: const TextStyle(color: AppTheme.textPrimary)),
        subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary)),
        trailing: onTap != null
            ? const Icon(Icons.chevron_right, color: AppTheme.textSecondary)
            : null,
        onTap: onTap,
      ),
    );
  }

  void _showCurrencyDialog() {
    final currencyState = ref.read(currencyProvider);
    final selectedCode = currencyState.selectedCurrency;
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.cardColor,
          title: const Text('Select Currency', style: TextStyle(color: AppTheme.textPrimary)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: currencyState.currencies.entries.map((entry) {
                final currency = entry.value;
                final isSelected = currency.code == selectedCode;
                
                return ListTile(
                  leading: Text(
                    currency.symbol,
                    style: const TextStyle(
                      fontSize: 24,
                      color: AppTheme.accent,
                    ),
                  ),
                  title: Text(
                    '${currency.code} - ${currency.name}',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: AppTheme.accent)
                      : null,
                  onTap: () {
                    ref.read(currencyProvider.notifier).setCurrency(currency.code);
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Currency changed to ${currency.name}'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data export feature will be implemented'),
        backgroundColor: AppTheme.accent,
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardColor,
          title: const Text('Logout', style: TextStyle(color: AppTheme.textPrimary)),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await ref.read(authProvider.notifier).logout();
                if (mounted) {
                  Navigator.of(context).pushReplacementNamed('/login');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: AppTheme.cardColor,
      selectedItemColor: AppTheme.accent,
      unselectedItemColor: AppTheme.textSecondary,
      currentIndex: 3,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        switch (index) {
          case 0:
            Navigator.of(context).pushReplacementNamed('/dashboard');
            break;
          case 1:
            Navigator.of(context).pushReplacementNamed('/transactions');
            break;
          case 2:
            Navigator.of(context).pushReplacementNamed('/budgets');
            break;
          case 3:
            // Already on settings
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'Transactions',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet),
          label: 'Budgets',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    );
  }
}

