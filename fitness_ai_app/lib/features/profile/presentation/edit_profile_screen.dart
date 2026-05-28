import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/soft_card.dart';
import '../providers/profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  // Controllers
  late TextEditingController _nameCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _calorieGoalCtrl;
  late TextEditingController _waterGoalCtrl;
  late TextEditingController _stepGoalCtrl;
  late TextEditingController _sleepGoalCtrl;

  // Selections
  String _gender = 'other';
  String _fitnessLevel = 'beginner';
  final Set<String> _goals = {};

  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _ageCtrl.dispose();
    _weightCtrl.dispose(); _heightCtrl.dispose();
    _calorieGoalCtrl.dispose(); _waterGoalCtrl.dispose();
    _stepGoalCtrl.dispose(); _sleepGoalCtrl.dispose();
    super.dispose();
  }

  void _init(UserModel user) {
    if (_initialized) return;
    _initialized = true;
    _nameCtrl       = TextEditingController(text: user.displayName);
    _ageCtrl        = TextEditingController(text: user.age.toString());
    _weightCtrl     = TextEditingController(text: user.weight.toStringAsFixed(1));
    _heightCtrl     = TextEditingController(text: user.height.toStringAsFixed(1));
    _calorieGoalCtrl = TextEditingController(text: user.dailyCalorieGoal.toStringAsFixed(0));
    _waterGoalCtrl  = TextEditingController(text: user.dailyWaterGoal.toStringAsFixed(1));
    _stepGoalCtrl   = TextEditingController(text: user.dailyStepGoal.toString());
    _sleepGoalCtrl  = TextEditingController(text: user.dailySleepGoal.toStringAsFixed(1));
    _gender         = user.gender;
    _fitnessLevel   = user.fitnessLevel;
    _goals.addAll(user.goals);
  }

  Future<void> _save(UserModel current) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final updated = current.copyWith(
        displayName:      _nameCtrl.text.trim(),
        age:              int.tryParse(_ageCtrl.text) ?? current.age,
        weight:           double.tryParse(_weightCtrl.text) ?? current.weight,
        height:           double.tryParse(_heightCtrl.text) ?? current.height,
        gender:           _gender,
        fitnessLevel:     _fitnessLevel,
        goals:            _goals.toList(),
        dailyCalorieGoal: double.tryParse(_calorieGoalCtrl.text) ?? current.dailyCalorieGoal,
        dailyWaterGoal:   double.tryParse(_waterGoalCtrl.text) ?? current.dailyWaterGoal,
        dailyStepGoal:    int.tryParse(_stepGoalCtrl.text) ?? current.dailyStepGoal,
        dailySleepGoal:   double.tryParse(_sleepGoalCtrl.text) ?? current.dailySleepGoal,
      );
      await ref.read(currentUserProvider.notifier).update(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile saved! 🎉', style: GoogleFonts.poppins()),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(authStateProvider);
    return authAsync.when(
      loading: () => _loading(),
      error: (e, _) => _errorScreen(e.toString()),
      data: (fu) {
        if (fu == null) return _errorScreen('Not signed in');
        final userAsync = ref.watch(userStreamProvider(fu.uid));
        return userAsync.when(
          loading: () => _loading(),
          error: (e, _) => _errorScreen(e.toString()),
          data: (user) {
            if (user == null) return _loading();
            _init(user);
            return _buildBody(user);
          },
        );
      },
    );
  }

  Widget _loading() => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
  Widget _errorScreen(String e) => Scaffold(
        body: Center(child: Text(e)),
      );

  Widget _buildBody(UserModel user) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary, size: 20),
          ),
          onPressed: () => context.pop(),
        ),
        title: Text('Edit Profile', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _saving
                ? const SizedBox(width: 24, height: 24,
                    child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5))
                : TextButton(
                    onPressed: () => _save(user),
                    child: Text('Save', style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          physics: const BouncingScrollPhysics(),
          children: [
            FadeInDown(child: _section('Personal Info')),
            FadeInDown(delay: const Duration(milliseconds: 60), child: _textField(_nameCtrl, 'Full Name', Icons.person_outline_rounded)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _textField(_ageCtrl, 'Age', Icons.cake_rounded, number: true)),
              const SizedBox(width: 10),
              Expanded(child: _textField(_weightCtrl, 'Weight (kg)', Icons.monitor_weight_outlined, decimal: true)),
              const SizedBox(width: 10),
              Expanded(child: _textField(_heightCtrl, 'Height (cm)', Icons.height_rounded, decimal: true)),
            ]),
            const SizedBox(height: 16),

            FadeInDown(delay: const Duration(milliseconds: 80), child: _section('Gender')),
            FadeInDown(delay: const Duration(milliseconds: 100), child: _chipRow(
              options: {'male': 'Male 👨', 'female': 'Female 👩', 'other': 'Other 🧑'},
              selected: _gender,
              onSelect: (v) => setState(() => _gender = v),
            )),
            const SizedBox(height: 16),

            FadeInDown(delay: const Duration(milliseconds: 120), child: _section('Fitness Level')),
            FadeInDown(delay: const Duration(milliseconds: 140), child: _chipRow(
              options: {'beginner': 'Beginner 🌱', 'intermediate': 'Intermediate 💪', 'advanced': 'Advanced 🔥'},
              selected: _fitnessLevel,
              onSelect: (v) => setState(() => _fitnessLevel = v),
            )),
            const SizedBox(height: 16),

            FadeInDown(delay: const Duration(milliseconds: 160), child: _section('Goals (select all that apply)')),
            FadeInDown(delay: const Duration(milliseconds: 180), child: _multiChip(
              options: {
                'lose_weight': '🏃 Lose Weight',
                'gain_muscle': '💪 Gain Muscle',
                'improve_endurance': '❤️ Endurance',
                'increase_flexibility': '🧘 Flexibility',
                'better_health': '🌿 Better Health',
              },
              selected: _goals,
              onToggle: (v) => setState(() => _goals.contains(v) ? _goals.remove(v) : _goals.add(v)),
            )),
            const SizedBox(height: 16),

            FadeInDown(delay: const Duration(milliseconds: 200), child: _section('Daily Goals')),
            FadeInDown(
              delay: const Duration(milliseconds: 220),
              child: SoftCard(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  _goalField(_calorieGoalCtrl, 'Calorie Goal', 'kcal', Icons.local_fire_department_rounded, AppColors.primary),
                  const SizedBox(height: 10),
                  _goalField(_waterGoalCtrl, 'Water Goal', 'litres', Icons.water_drop_rounded, AppColors.secondary),
                  const SizedBox(height: 10),
                  _goalField(_stepGoalCtrl, 'Step Goal', 'steps', Icons.directions_walk_rounded, AppColors.green),
                  const SizedBox(height: 10),
                  _goalField(_sleepGoalCtrl, 'Sleep Goal', 'hours', Icons.bedtime_rounded, Colors.purple),
                ]),
              ),
            ),
            const SizedBox(height: 24),

            FadeInUp(
              child: SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton(
                  onPressed: _saving ? null : () => _save(user),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 0,
                  ),
                  child: _saving
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : Text('Save Profile', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      );

  Widget _textField(TextEditingController ctrl, String label, IconData icon,
      {bool number = false, bool decimal = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : number ? TextInputType.number : TextInputType.text,
      style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary),
      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
        prefixIcon: Icon(icon, size: 18, color: AppColors.textLight),
        filled: true, fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppColors.textLight.withValues(alpha: 0.3))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
      ),
    );
  }

  Widget _goalField(TextEditingController ctrl, String label, String unit, IconData icon, Color color) {
    return Row(children: [
      Container(width: 38, height: 38,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: color, size: 18)),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary))),
      SizedBox(
        width: 80,
        child: TextFormField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          decoration: InputDecoration(
            filled: true, fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.textLight.withValues(alpha: 0.3))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: color, width: 1.5)),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text(unit, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
    ]);
  }

  Widget _chipRow({required Map<String, String> options, required String selected, required ValueChanged<String> onSelect}) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: options.entries.map((e) {
        final active = e.key == selected;
        return GestureDetector(
          onTap: () => onSelect(e.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: active ? AppColors.orangeGradient : null,
              color: active ? null : AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: (active ? AppColors.primary : Colors.black).withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Text(e.value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600,
                color: active ? Colors.white : AppColors.textPrimary)),
          ),
        );
      }).toList(),
    );
  }

  Widget _multiChip({required Map<String, String> options, required Set<String> selected, required ValueChanged<String> onToggle}) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: options.entries.map((e) {
        final active = selected.contains(e.key);
        return GestureDetector(
          onTap: () => onToggle(e.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.primary.withValues(alpha: 0.12) : AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: active ? AppColors.primary : AppColors.textLight.withValues(alpha: 0.3)),
            ),
            child: Text(e.value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600,
                color: active ? AppColors.primary : AppColors.textPrimary)),
          ),
        );
      }).toList(),
    );
  }
}
