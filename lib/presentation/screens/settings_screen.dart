import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/session_provider.dart';
import 'appearance_screen.dart';
import '../../core/utils/haptics_service.dart';

/// Settings screen for app preferences
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              // Playback section
              _buildSectionHeader(context, 'Playback'),

              // Default WPM
              ListTile(
                leading: const Icon(Icons.speed),
                title: const Text('Default Speed'),
                subtitle: Text('${settings.defaultWpm} words per minute'),
                trailing: SizedBox(
                  width: 150,
                  child: Slider(
                    value: settings.defaultWpm.toDouble(),
                    min: 60,
                    max: 800,
                    divisions: 74,
                    onChanged: (value) {
                      HapticsService.scrubTick();
                      settings.setDefaultWpm(value.round());
                    },
                  ),
                ),
              ),

              // Reader haptics
              ListTile(
                leading: const Icon(Icons.vibration),
                title: const Text('Reader haptics'),
                subtitle: Text(_hapticsLabel(settings.readerHapticsStrength)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HapticsStrength.values.map((strength) {
                    final isSelected =
                        settings.readerHapticsStrength == strength.id;
                    return _buildOptionChip(
                      context,
                      _hapticsLabel(strength.id),
                      isSelected,
                      () {
                        HapticsService.selection();
                        settings.setReaderHapticsStrength(strength.id);
                      },
                    );
                  }).toList(),
                ),
              ),

              const Divider(height: 32),

              // Appearance section
              _buildSectionHeader(context, 'Appearance'),

              // Theme picker
              ListTile(
                leading: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        settings.currentThemePreset.primary,
                        settings.currentThemePreset.secondary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                title: const Text('App Theme'),
                subtitle: Text(settings.currentThemePreset.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  HapticsService.tap();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AppearanceScreen()),
                  );
                },
              ),

              const Divider(height: 32),

              // Data section
              _buildSectionHeader(context, 'Data'),

              // Clear all sessions
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  'Clear all sessions',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                subtitle: const Text('Delete all saved reading sessions'),
                onTap: () {
                  HapticsService.tap();
                  _confirmClearSessions(context);
                },
              ),

              const SizedBox(height: 32),

              // App info
              Center(
                child: Column(
                  children: [
                    Text(
                      'KeyStream Reader',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Version 1.0.0', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      'AI-Powered RSVP Speed Reading',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOptionChip(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.2)
              : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  String _hapticsLabel(String strength) {
    switch (strength) {
      case 'off':
        return 'Off';
      case 'subtle':
        return 'Subtle';
      case 'normal':
        return 'Normal';
      case 'strong':
        return 'Strong';
      default:
        return 'Subtle';
    }
  }

  Future<void> _confirmClearSessions(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all sessions?'),
        content: const Text(
          'This will permanently delete all your saved reading sessions. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<SessionProvider>().clearAllSessions();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All sessions cleared'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
