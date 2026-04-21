import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/controllers/profile_controller.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Consumer<ProfileController>(
          builder: (context, profile, _) {
            return ListView(
              padding: const EdgeInsets.all(24),
              physics: const BouncingScrollPhysics(),
              children: [
                // ---------- Preferences ----------
                _buildSectionHeader('Preferences'),
                const SizedBox(height: 12),
                _buildSettingsCard([
                  _ToggleTile(
                    icon: Icons.dark_mode_rounded,
                    label: 'Dark Mode',
                    subtitle: 'Switch to dark interface',
                    color: const Color(0xFF6C63FF),
                    value: profile.isDarkMode,
                    onChanged: (v) => profile.toggleDarkMode(v),
                  ),
                  _ToggleTile(
                    icon: Icons.notifications_rounded,
                    label: 'Notifications',
                    subtitle: 'Daily study reminders',
                    color: AppTheme.secondaryColor,
                    value: profile.notificationsEnabled,
                    onChanged: (v) => profile.toggleNotifications(v),
                  ),
                  _ToggleTile(
                    icon: Icons.volume_up_rounded,
                    label: 'Sound Effects',
                    subtitle: 'Enable TTS pronunciation',
                    color: AppTheme.tertiaryColor,
                    value: profile.soundEnabled,
                    onChanged: (v) => profile.toggleSound(v),
                  ),
                ]),

                const SizedBox(height: 24),

                // ---------- Learning ----------
                _buildSectionHeader('Learning'),
                const SizedBox(height: 12),
                _buildSettingsCard([
                  _TapTile(
                    icon: Icons.flag_rounded,
                    label: 'Daily Goal',
                    subtitle: '${profile.dailyGoal} words per day',
                    color: AppTheme.accentGold,
                    onTap: () => _showGoalSheet(context, profile),
                  ),
                  _TapTile(
                    icon: Icons.language_rounded,
                    label: 'TTS Language',
                    subtitle: 'English (US)',
                    color: AppTheme.accentGreen,
                    onTap: () => _showLanguageSheet(context),
                  ),
                ]),

                const SizedBox(height: 24),

                // ---------- Data ----------
                _buildSectionHeader('Data Management'),
                const SizedBox(height: 12),
                _buildSettingsCard([
                  _TapTile(
                    icon: Icons.download_rounded,
                    label: 'Export Words',
                    subtitle: 'Save your word list',
                    color: AppTheme.primaryColor,
                    onTap: () => _showComingSoon(context, 'Export'),
                  ),
                  _TapTile(
                    icon: Icons.upload_rounded,
                    label: 'Import Words',
                    subtitle: 'Load from a file',
                    color: AppTheme.tertiaryColor,
                    onTap: () => _showComingSoon(context, 'Import'),
                  ),
                  _TapTile(
                    icon: Icons.refresh_rounded,
                    label: 'Reset Progress',
                    subtitle: 'Clear all learning data',
                    color: AppTheme.errorColor,
                    onTap: () => _confirmReset(context, profile),
                  ),
                ]),

                const SizedBox(height: 24),

                // ---------- About ----------
                _buildSectionHeader('About'),
                const SizedBox(height: 12),
                _buildSettingsCard([
                  _TapTile(
                    icon: Icons.info_outline_rounded,
                    label: 'App Version',
                    subtitle: '1.0.0 (Build 1)',
                    color: AppTheme.textSecondary,
                    onTap: () {},
                  ),
                  _TapTile(
                    icon: Icons.privacy_tip_outlined,
                    label: 'Privacy Policy',
                    subtitle: 'How we handle your data',
                    color: AppTheme.primaryColor,
                    onTap: () => _showPrivacyDialog(context),
                  ),
                ]),

                const SizedBox(height: 40),

                // App version footer
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  builder: (_, v, child) => Opacity(opacity: v, child: child),
                  child: const Center(
                    child: Text(
                      'Vocab Learn v1.0.0\nMade with 💙 for personal use',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.8),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100, width: 1.5),
      ),
      child: Column(
        children: children.asMap().entries.map((entry) {
          final i = entry.key;
          final child = entry.value;
          return Column(
            children: [
              child,
              if (i < children.length - 1)
                Divider(height: 1, color: Colors.grey.shade100, indent: 58, endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showGoalSheet(BuildContext context, ProfileController profile) {
    int goal = profile.dailyGoal;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, ss) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Daily Word Goal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('$goal words/day', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              Slider(
                value: goal.toDouble(),
                min: 1,
                max: 50,
                divisions: 49,
                activeColor: AppTheme.primaryColor,
                onChanged: (v) => ss(() => goal = v.toInt()),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    profile.setDailyGoal(goal);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save Goal'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        final languages = ['🇺🇸 English (US)', '🇬🇧 English (UK)', '🇦🇺 English (AU)'];
        int selected = 0;
        return StatefulBuilder(
          builder: (context, ss) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TTS Language', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ...languages.asMap().entries.map((e) => RadioListTile(
                  value: e.key,
                  groupValue: selected,
                  title: Text(e.value),
                  activeColor: AppTheme.primaryColor,
                  onChanged: (v) => ss(() => selected = v!),
                  contentPadding: EdgeInsets.zero,
                )),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature feature coming soon!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  void _confirmReset(BuildContext context, ProfileController profile) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Progress'),
        content: const Text('This will reset all your learning progress. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () { profile.resetProgress(); Navigator.pop(ctx); },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Vocab Learn is a fully offline application. All your data — words, settings, and progress — is stored locally on your device.\n\nWe do not collect, transmit, or share any personal information.\n\nYour vocabulary is yours alone. 🔒',
            style: TextStyle(height: 1.6),
          ),
        ),
        actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it'))],
      ),
    );
  }
}

// ------ Tile Widgets ------

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _IconBadge(icon: icon, color: color),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      trailing: Switch(value: value, onChanged: onChanged),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}

class _TapTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _TapTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _IconBadge(icon: icon, color: color),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
