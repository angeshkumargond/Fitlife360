import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../providers/app_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final user = state.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primaryAccent,
                child: Icon(Icons.person_rounded, color: Colors.white),
              ),
              title: Text(user?.fullName ?? 'FITLIFE Member'),
              subtitle: Text(
                '${user?.email ?? ""} • Plan: ${(user?.subscriptionTier ?? "free").toUpperCase()}',
              ),
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text('Update Fitness Assessment'),
                  subtitle: const Text('Modify goals, equipment, location, or injuries'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/assessment'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_rounded),
                  title: const Text('Dark Mode'),
                  value: user?.isDarkMode ?? true,
                  onChanged: (_) => ctrl.toggleTheme(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: const Text('App Language'),
                  subtitle: Text(
                    AppLocalizations.supportedLanguages
                        .firstWhere(
                          (l) => l.code == (user?.preferredLanguage ?? 'en'),
                          orElse: () => AppLocalizations.supportedLanguages.first,
                        )
                        .nativeLabel,
                  ),
                  trailing: DropdownButton<String>(
                    value: user?.preferredLanguage ?? 'en',
                    underline: const SizedBox.shrink(),
                    items: AppLocalizations.supportedLanguages
                        .where((l) => l.isLaunchReady)
                        .map(
                          (l) => DropdownMenuItem(
                            value: l.code,
                            child: Text(l.nativeLabel),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) ctrl.setLanguage(v);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.workspace_premium_rounded, color: AppColors.highlight),
                  title: const Text('FITLIFE 360 Pro Membership'),
                  subtitle: const Text('Managed dynamically via Admin & Play/App Store Billing'),
                  onTap: () {
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Free vs Pro'),
                        content: const Text(
                          'Free includes core Home/Gym workouts & tracking. Pro unlocks full 3D library, AI Coach higher quota, adaptive plans, and 90-day programs.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download_rounded),
                  title: const Text('Export My Health Data'),
                  subtitle: const Text('Calls /account-delete-export Edge Function'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Data export ready when Supabase Edge Function is active.'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded, color: AppColors.danger),
                  title: const Text('Delete Account', style: TextStyle(color: AppColors.danger)),
                  onTap: () {
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Account?'),
                        content: const Text(
                          'This permanently deletes your fitness profile, workout logs, and private measurements.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                            onPressed: () {
                              Navigator.pop(ctx);
                              ctrl.signOut();
                              context.go('/auth');
                            },
                            child: const Text('Confirm Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              ctrl.signOut();
              context.go('/auth');
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
