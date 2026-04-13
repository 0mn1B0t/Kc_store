import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phonestore_manager/core/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:phonestore_manager/core/auth/auth_guard.dart';
import 'package:phonestore_manager/core/auth/auth_service.dart';
import 'package:phonestore_manager/core/constants/app_constants.dart';
import 'package:phonestore_manager/core/di/injection.dart';
import 'package:phonestore_manager/core/theme/app_theme.dart';
import 'package:phonestore_manager/presentation/widgets/app_card.dart';

@RoutePage()
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storeNameCtrl = TextEditingController();
  final _storeAddressCtrl = TextEditingController();
  final _storePhoneCtrl = TextEditingController();
  final _storeEmailCtrl = TextEditingController();
  final _lowStockCtrl = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _storeNameCtrl.dispose();
    _storeAddressCtrl.dispose();
    _storePhoneCtrl.dispose();
    _storeEmailCtrl.dispose();
    _lowStockCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _storeNameCtrl.text =
          prefs.getString(AppConstants.keyStoreName) ?? AppConstants.appName;
      _storeAddressCtrl.text =
          prefs.getString(AppConstants.keyStoreAddress) ?? '';
      _storePhoneCtrl.text = prefs.getString(AppConstants.keyStorePhone) ?? '';
      _storeEmailCtrl.text = prefs.getString(AppConstants.keyStoreEmail) ?? '';
      _lowStockCtrl.text =
          prefs.getInt(AppConstants.keyLowStockThreshold)?.toString() ??
              AppConstants.defaultLowStockThreshold.toString();
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        AppConstants.keyStoreName, _storeNameCtrl.text.trim());
    await prefs.setString(
        AppConstants.keyStoreAddress, _storeAddressCtrl.text.trim());
    await prefs.setString(
        AppConstants.keyStorePhone, _storePhoneCtrl.text.trim());
    await prefs.setString(
        AppConstants.keyStoreEmail, _storeEmailCtrl.text.trim());
    await prefs.setInt(
      AppConstants.keyLowStockThreshold,
      int.tryParse(_lowStockCtrl.text.trim()) ??
          AppConstants.defaultLowStockThreshold,
    );
    setState(() => _isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      body: Column(
        children: [
          // Header
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Row(
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Settings', style: AppTextStyles.heading2),
                    Text('Configure your store',
                        style: AppTextStyles.bodySmall),
                  ],
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveSettings,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_rounded, size: 18),
                  label: const Text('Save Settings'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 700),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SettingsSection(
                              title: 'Store Information',
                              subtitle:
                                  'This info appears on all generated receipts',
                              icon: Icons.store_rounded,
                              children: [
                                _SettingsField(
                                  label: 'Store Name',
                                  controller: _storeNameCtrl,
                                  hint: 'e.g. Lagos Phone Hub',
                                  icon: Icons.store_mall_directory_rounded,
                                ),
                                const SizedBox(height: 16),
                                _SettingsField(
                                  label: 'Address',
                                  controller: _storeAddressCtrl,
                                  hint: 'e.g. 12 Broad Street, Lagos Island',
                                  icon: Icons.location_on_outlined,
                                  maxLines: 2,
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _SettingsField(
                                        label: 'Phone Number',
                                        controller: _storePhoneCtrl,
                                        hint: 'e.g. 0801 234 5678',
                                        icon: Icons.phone_outlined,
                                        keyboardType: TextInputType.phone,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _SettingsField(
                                        label: 'Email Address',
                                        controller: _storeEmailCtrl,
                                        hint: 'e.g. store@example.com',
                                        icon: Icons.email_outlined,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _SettingsSection(
                              title: 'Inventory',
                              subtitle: 'Default settings for stock management',
                              icon: Icons.inventory_2_rounded,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _SettingsField(
                                        label: 'Default Low Stock Threshold',
                                        controller: _lowStockCtrl,
                                        hint: '5',
                                        icon: Icons.warning_amber_rounded,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: AppColors.warningLight,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: AppColors.warning
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.info_outline_rounded,
                                              color: AppColors.warning,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                'Products at or below this quantity will trigger low stock alerts',
                                                style: AppTextStyles.bodySmall
                                                    .copyWith(
                                                  color: AppColors.warning,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _PinSection(),
                            const SizedBox(height: 20),
                            _AboutSection(),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Settings Section ─────────────────────────────────────────────────────────

class _SettingsSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.heading3),
                  Text(subtitle, style: AppTextStyles.bodySmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;

  const _SettingsField({
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null ? Icon(icon, size: 18) : null,
          ),
        ),
      ],
    );
  }
}

// ─── About Section ────────────────────────────────────────────────────────────

class _AboutSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.phone_android_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppConstants.appName, style: AppTextStyles.heading3),
                  Text('Store Management System',
                      style: AppTextStyles.bodySmall),
                ],
              ),
              const Spacer(),
              const StatusBadge(label: 'v1.0.0', type: BadgeType.neutral),
            ],
          ),
          const Divider(height: 24),
          const _AboutRow(
            icon: Icons.storage_rounded,
            label: 'Database',
            value: 'SQLite (Local)',
          ),
          const _AboutRow(
            icon: Icons.sync_rounded,
            label: 'Sync',
            value: 'Offline only',
          ),
          const _AboutRow(
            icon: Icons.code_rounded,
            label: 'Framework',
            value: 'Flutter',
          ),
        ],
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _AboutRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(label, style: AppTextStyles.bodyMedium),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── PIN Security Section ─────────────────────────────────────────────────────

class _PinSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.warning,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Security', style: AppTextStyles.heading3),
                  Text('Manage app PIN', style: AppTextStyles.bodySmall),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          // Change PIN button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _resetPin(context),
              icon: const Icon(Icons.pin_outlined, size: 18),
              label: const Text('Change PIN'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Lock app now button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _lockApp(context),
              icon: const Icon(Icons.lock_rounded, size: 18),
              label: const Text('Lock App Now'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _resetPin(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change PIN'),
        content: const Text(
          'You will be taken to the PIN setup screen. '
          'You will need to set a new PIN to continue using the app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await getIt<AuthService>().clearPin();
      SessionAuth.isAuthenticated = false;
      context.router.replaceAll([const AuthRoute()]);
    }
  }

  void _lockApp(BuildContext context) {
    SessionAuth.isAuthenticated = false;
    context.router.replaceAll([const AuthRoute()]);
  }
}
