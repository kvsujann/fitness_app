import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  String? _selectedGoal;
  String? _fitnessLevel;

  late final AnimationController _blobCtrl;
  late final Animation<double> _blobAnim;

  @override
  void initState() {
    super.initState();
    _blobCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _blobAnim = CurvedAnimation(parent: _blobCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _blobCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await ref.read(authNotifierProvider.notifier).signUp(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
          displayName: _nameCtrl.text.trim(),
        );
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      body: Stack(
        children: [
          // ── Animated soft blobs ──────────────────────────────────
          AnimatedBuilder(
            animation: _blobAnim,
            builder: (_, _) => Stack(
              children: [
                Positioned(
                  top: -80 + _blobAnim.value * 25,
                  right: -60 + _blobAnim.value * 15,
                  child: _blob(280, AppColors.secondary, 0.14),
                ),
                Positioned(
                  top: 220 + _blobAnim.value * 20,
                  left: -80,
                  child: _blob(260, AppColors.primary, 0.11),
                ),
                Positioned(
                  bottom: -60 + _blobAnim.value * 20,
                  right: size.width * 0.1,
                  child: _blob(240, AppColors.green, 0.11),
                ),
              ],
            ),
          ),

          // ── Content ──────────────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: AppColors.softShadow,
                          ),
                          child: const Icon(Icons.arrow_back_rounded,
                              color: AppColors.textPrimary, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Headline
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeInDown(
                            child: Text(
                              'Create your',
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                height: 1.1,
                              ),
                            ),
                          ),
                          FadeInDown(
                            delay: const Duration(milliseconds: 60),
                            child: ShaderMask(
                              shaderCallback: (b) =>
                                  AppColors.purpleGradient.createShader(b),
                              child: Text(
                                'fit account ✨',
                                style: GoogleFonts.poppins(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FadeInDown(
                            delay: const Duration(milliseconds: 100),
                            child: Text(
                              'Start your transformation journey today',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Form
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Error banner
                          if (authState.error != null) ...[
                            _buildError(authState.error ?? ''),
                            const SizedBox(height: 16),
                          ],

                          _buildField(
                            ctrl: _nameCtrl,
                            label: 'Full Name',
                            icon: Icons.person_outline_rounded,
                            delay: 160,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter your name'
                                : null,
                          ),
                          const SizedBox(height: 12),

                          _buildField(
                            ctrl: _emailCtrl,
                            label: 'Email address',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            delay: 200,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Enter your email';
                              if (!v.contains('@')) return 'Invalid email';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          _buildField(
                            ctrl: _passCtrl,
                            label: 'Password',
                            icon: Icons.lock_outline_rounded,
                            obscure: _obscure,
                            delay: 240,
                            suffix: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.textLight,
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Enter a password';
                              if (v.length < 6) return 'Min 6 characters';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          _buildField(
                            ctrl: _confirmCtrl,
                            label: 'Confirm Password',
                            icon: Icons.lock_outline_rounded,
                            obscure: true,
                            delay: 280,
                            validator: (v) {
                              if (v != _passCtrl.text) return 'Passwords do not match';
                              return null;
                            },
                          ),
                          const SizedBox(height: 32),

                          // ── Goal Selection ──────────────────────
                          FadeInUp(
                            delay: const Duration(milliseconds: 300),
                            child: _buildSectionHeader('🎯', 'Your Fitness Goal'),
                          ),
                          const SizedBox(height: 14),
                          FadeInUp(
                            delay: const Duration(milliseconds: 320),
                            child: _buildGoalSelector(),
                          ),
                          const SizedBox(height: 28),

                          // ── Fitness Level ───────────────────────
                          FadeInUp(
                            delay: const Duration(milliseconds: 340),
                            child: _buildSectionHeader('📊', 'Fitness Level'),
                          ),
                          const SizedBox(height: 14),
                          FadeInUp(
                            delay: const Duration(milliseconds: 360),
                            child: _buildLevelSelector(),
                          ),
                          const SizedBox(height: 36),

                          // Create Account button
                          FadeInUp(
                            delay: const Duration(milliseconds: 380),
                            child: _buildSubmitButton(authState.isLoading),
                          ),
                          const SizedBox(height: 24),

                          // Sign In link
                          Center(
                            child: GestureDetector(
                              onTap: () => context.pop(),
                              child: RichText(
                                text: TextSpan(
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: AppColors.textSecondary),
                                  children: [
                                    const TextSpan(
                                        text: 'Already have an account? '),
                                    TextSpan(
                                      text: 'Sign In',
                                      style: GoogleFonts.poppins(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Widget helpers ────────────────────────────────────────────────

  Widget _blob(double size, Color color, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0.0),
          ]),
        ),
      );

  Widget _buildSectionHeader(String emoji, String label) => Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 17))),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      );

  Widget _buildGoalSelector() {
    const goals = [
      ('💪', 'Build Muscle'),
      ('🔥', 'Lose Weight'),
      ('⚡', 'Stay Fit'),
      ('🧘', 'Flexibility'),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: goals.map((g) {
        final emoji = g.$1;
        final label = g.$2;
        final selected = _selectedGoal == label;
        return GestureDetector(
          onTap: () => setState(() => _selectedGoal = label),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.orangeGradient : null,
              color: selected ? null : Colors.white,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: selected
                    ? Colors.transparent
                    : AppColors.textLight.withValues(alpha: 0.3),
              ),
              boxShadow: selected
                  ? AppColors.primaryGlow(0.22)
                  : AppColors.softShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLevelSelector() {
    final entries = [
      ('🌱', 'Beginner', AppColors.mintGradient),
      ('⚡', 'Intermediate', AppColors.purpleGradient),
      ('🔥', 'Advanced', AppColors.orangeGradient),
    ];
    return Row(
      children: List.generate(entries.length, (i) {
        final emoji = entries[i].$1;
        final label = entries[i].$2;
        final grad = entries[i].$3;
        final selected = _fitnessLevel == label;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _fitnessLevel = label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                left: i == 0 ? 0 : 5,
                right: i == entries.length - 1 ? 0 : 5,
              ),
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                gradient: selected ? grad : null,
                color: selected ? null : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : AppColors.textLight.withValues(alpha: 0.25),
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: grad.colors.first.withValues(alpha: 0.32),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : AppColors.softShadow,
              ),
              child: Column(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSubmitButton(bool isLoading) => Container(
        width: double.infinity,
        height: 58,
        decoration: BoxDecoration(
          gradient: AppColors.orangeGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.primaryGlow(0.38),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLoading ? null : _submit,
            borderRadius: BorderRadius.circular(20),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Create Account',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded,
                            color: Colors.white, size: 20),
                      ],
                    ),
            ),
          ),
        ),
      );

  Widget _buildError(String error) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
        ),
        child: Row(children: [
          const Icon(Icons.error_outline_rounded,
              color: Colors.redAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(error,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: Colors.redAccent)),
          ),
        ]),
      );

  Widget _buildField({
    required TextEditingController ctrl,
    required String label,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
    int delay = 0,
    String? Function(String?)? validator,
  }) =>
      FadeInUp(
        delay: Duration(milliseconds: delay),
        child: TextFormField(
          controller: ctrl,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: GoogleFonts.poppins(
              fontSize: 14, color: AppColors.textPrimary),
          validator: validator,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: GoogleFonts.poppins(
                fontSize: 14, color: AppColors.textSecondary),
            prefixIcon: Icon(icon, color: AppColors.textLight, size: 20),
            suffixIcon: suffix,
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                  color: AppColors.textLight.withValues(alpha: 0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide:
                  const BorderSide(color: Colors.redAccent, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          ),
        ),
      );
}
