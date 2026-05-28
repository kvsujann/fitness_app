import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // AI API key
  final _apiKeyController = TextEditingController();
  bool _apiKeyObscured = true;
  bool _apiKeySaving = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill the API key field from stored settings.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = ref.read(settingsProvider).aiApiKey;
      if (key != null) _apiKeyController.text = key;
    });
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  TextStyle _sectionTitle() => GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
        letterSpacing: 0.8,
      );

  TextStyle _itemTitle({Color? color}) => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
      );

  TextStyle _itemSub() => GoogleFonts.poppins(
        fontSize: 12,
        color: AppColors.textSecondary,
      );

  Widget _sectionLabel(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 0, 8),
        child: Text(label.toUpperCase(), style: _sectionTitle()),
      );

  Widget _divider() => Divider(
        height: 1,
        thickness: 1,
        color: AppColors.background,
        indent: 16,
        endIndent: 16,
      );

  // ── Delete account dialog ─────────────────────────────────────────────────

  Future<void> _showDeleteDialog() async {
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Account',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will permanently delete your account and all associated data. '
          'This action cannot be undone.',
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Delete',
                style: GoogleFonts.poppins(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(authRepositoryProvider).deleteAccount();
        if (!mounted) return;
        router.go('/login');
      } catch (e) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  // ── Save API key ──────────────────────────────────────────────────────────

  Future<void> _saveApiKey() async {
    setState(() => _apiKeySaving = true);
    await ref.read(settingsProvider.notifier).setApiKey(_apiKeyController.text.trim());
    setState(() => _apiKeySaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('API key saved',
              style: GoogleFonts.poppins(color: Colors.white)),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App Bar ──────────────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            pinned: true,
            expandedHeight: 80,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(24, 0, 0, 16),
              title: Text(
                'Settings',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Profile Quick Edit ───────────────────────────────────
                FadeInDown(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('Profile'),
                      SoftCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.all(16),
                        onTap: () => context.push('/edit-profile'),
                        child: Row(
                          children: [
                            // Avatar
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: AppColors.orangeGradient,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text('🧑', style: TextStyle(fontSize: 26)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.displayName ?? 'Your Name',
                                    style: _itemTitle(),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(user?.email ?? '', style: _itemSub()),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: AppColors.orangeGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Edit',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── AI Coach ─────────────────────────────────────────────
                FadeInDown(
                  delay: const Duration(milliseconds: 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('AI Coach'),
                      SoftCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.blueGradient,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.psychology_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text('Anthropic API Key',
                                    style: _itemTitle()),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _apiKeyController,
                              obscureText: _apiKeyObscured,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'gsk_... (Groq) or sk-ant-... (Anthropic)',
                                hintStyle: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textLight,
                                ),
                                filled: true,
                                fillColor: AppColors.background,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _apiKeyObscured
                                        ? Icons.visibility_off_rounded
                                        : Icons.visibility_rounded,
                                    color: AppColors.textSecondary,
                                    size: 20,
                                  ),
                                  onPressed: () => setState(
                                      () => _apiKeyObscured = !_apiKeyObscured),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Tip
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline_rounded,
                                      color: AppColors.secondary, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Groq (free): console.groq.com → key starts gsk_\nAnthropic: console.anthropic.com → key starts sk-ant-',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  elevation: 0,
                                ),
                                onPressed: _apiKeySaving ? null : _saveApiKey,
                                child: _apiKeySaving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        'Save API Key',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Appearance ───────────────────────────────────────────
                FadeInDown(
                  delay: const Duration(milliseconds: 160),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('Appearance'),
                      SoftCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: settings.isDarkMode,
                          activeTrackColor: AppColors.primary,
                          onChanged: (v) =>
                              ref.read(settingsProvider.notifier).setDarkMode(v),
                          title: Text('Dark Mode', style: _itemTitle()),
                          subtitle: Text(
                            settings.isDarkMode ? 'Dark theme active' : 'Light theme active',
                            style: _itemSub(),
                          ),
                          secondary: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              settings.isDarkMode
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Units ────────────────────────────────────────────────
                FadeInDown(
                  delay: const Duration(milliseconds: 200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('Units'),
                      SoftCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.green.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.straighten_rounded,
                                      color: AppColors.green, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Text('Measurement Units', style: _itemTitle()),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                _UnitsChip(
                                  label: 'Metric',
                                  sublabel: 'kg, cm',
                                  selected: settings.units == 'metric',
                                  onTap: () => ref
                                      .read(settingsProvider.notifier)
                                      .setUnits('metric'),
                                ),
                                const SizedBox(width: 12),
                                _UnitsChip(
                                  label: 'Imperial',
                                  sublabel: 'lbs, ft',
                                  selected: settings.units == 'imperial',
                                  onTap: () => ref
                                      .read(settingsProvider.notifier)
                                      .setUnits('imperial'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Notifications ────────────────────────────────────────
                FadeInDown(
                  delay: const Duration(milliseconds: 240),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('Notifications'),
                      SoftCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: user?.notificationsEnabled ?? true,
                          activeTrackColor: AppColors.primary,
                          onChanged: user == null
                              ? null
                              : (v) {
                                  ref
                                      .read(currentUserProvider.notifier)
                                      .updateField(user.uid,
                                          {'notificationsEnabled': v});
                                },
                          title: Text('Push Notifications', style: _itemTitle()),
                          subtitle: Text(
                            (user?.notificationsEnabled ?? true)
                                ? 'Workout reminders enabled'
                                : 'All notifications silenced',
                            style: _itemSub(),
                          ),
                          secondary: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              (user?.notificationsEnabled ?? true)
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_off_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Account ──────────────────────────────────────────────
                FadeInDown(
                  delay: const Duration(milliseconds: 280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('Account'),
                      SoftCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            // Change Password
                            ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.lock_reset_rounded,
                                    color: AppColors.secondary, size: 20),
                              ),
                              title:
                                  Text('Change Password', style: _itemTitle()),
                              subtitle: Text('Send reset email',
                                  style: _itemSub()),
                              trailing: Icon(Icons.chevron_right_rounded,
                                  color: AppColors.textLight),
                              onTap: () async {
                                final email = user?.email;
                                if (email == null) return;
                                final messenger =
                                    ScaffoldMessenger.of(context);
                                try {
                                  await ref
                                      .read(authNotifierProvider.notifier)
                                      .sendPasswordReset(email);
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Reset email sent to $email',
                                        style: GoogleFonts.poppins(
                                            color: Colors.white),
                                      ),
                                      backgroundColor: AppColors.green,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      margin: const EdgeInsets.all(16),
                                    ),
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                      SnackBar(content: Text('Error: $e')));
                                }
                              },
                            ),

                            _divider(),

                            // Sign Out
                            ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.logout_rounded,
                                    color: AppColors.primary, size: 20),
                              ),
                              title: Text('Sign Out',
                                  style: _itemTitle(color: AppColors.primary)),
                              onTap: () async {
                                final router = GoRouter.of(context);
                                await ref
                                    .read(authNotifierProvider.notifier)
                                    .signOut();
                                if (!mounted) return;
                                router.go('/login');
                              },
                            ),

                            _divider(),

                            // Delete Account
                            ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.delete_forever_rounded,
                                    color: Colors.redAccent, size: 20),
                              ),
                              title: Text('Delete Account',
                                  style: _itemTitle(color: Colors.redAccent)),
                              subtitle: Text(
                                  'Permanently remove all data',
                                  style: _itemSub()),
                              onTap: _showDeleteDialog,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 120),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helper widget: units segmented chip ──────────────────────────────────────

class _UnitsChip extends StatelessWidget {
  final String label;
  final String sublabel;
  final bool selected;
  final VoidCallback onTap;

  const _UnitsChip({
    required this.label,
    required this.sublabel,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.orangeGradient : null,
            color: selected ? null : AppColors.background,
            borderRadius: BorderRadius.circular(14),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                : null,
          ),
          child: Column(
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
              ),
              Text(
                sublabel,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: selected
                      ? Colors.white70
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
