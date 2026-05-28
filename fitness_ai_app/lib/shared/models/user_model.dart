import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final double weight;       // kg
  final double height;       // cm
  final int age;
  final String gender;       // male / female / other
  final String fitnessLevel; // beginner / intermediate / advanced
  final List<String> goals;  // lose_weight, gain_muscle, improve_endurance, etc.
  final double dailyCalorieGoal;
  final double dailyWaterGoal; // litres
  final int dailyStepGoal;
  final double dailySleepGoal; // hours
  final int currentStreak;
  final DateTime? lastActiveDate;
  final String? aiApiKey;       // Anthropic API key (stored client-side only)
  final bool notificationsEnabled;
  final String units;    // metric / imperial
  final bool isDarkMode;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.weight = 70.0,
    this.height = 170.0,
    this.age = 25,
    this.gender = 'other',
    this.fitnessLevel = 'beginner',
    this.goals = const ['better_health'],
    this.dailyCalorieGoal = 2000.0,
    this.dailyWaterGoal = 2.5,
    this.dailyStepGoal = 8000,
    this.dailySleepGoal = 8.0,
    this.currentStreak = 0,
    this.lastActiveDate,
    this.aiApiKey,
    this.notificationsEnabled = true,
    this.units = 'metric',
    this.isDarkMode = false,
    required this.createdAt,
  });

  double get bmi => weight / ((height / 100) * (height / 100));

  String get bmiCategory {
    final b = bmi;
    if (b < 18.5) return 'Underweight';
    if (b < 25.0) return 'Normal';
    if (b < 30.0) return 'Overweight';
    return 'Obese';
  }

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'weight': weight,
        'height': height,
        'age': age,
        'gender': gender,
        'fitnessLevel': fitnessLevel,
        'goals': goals,
        'dailyCalorieGoal': dailyCalorieGoal,
        'dailyWaterGoal': dailyWaterGoal,
        'dailyStepGoal': dailyStepGoal,
        'dailySleepGoal': dailySleepGoal,
        'currentStreak': currentStreak,
        'lastActiveDate': lastActiveDate != null
            ? Timestamp.fromDate(lastActiveDate!)
            : null,
        'notificationsEnabled': notificationsEnabled,
        'units': units,
        'isDarkMode': isDarkMode,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory UserModel.fromFirestore(Map<String, dynamic> map) => UserModel(
        uid: map['uid'] as String? ?? '',
        email: map['email'] as String? ?? '',
        displayName: map['displayName'] as String? ?? 'User',
        photoUrl: map['photoUrl'] as String?,
        weight: (map['weight'] as num?)?.toDouble() ?? 70.0,
        height: (map['height'] as num?)?.toDouble() ?? 170.0,
        age: (map['age'] as num?)?.toInt() ?? 25,
        gender: map['gender'] as String? ?? 'other',
        fitnessLevel: map['fitnessLevel'] as String? ?? 'beginner',
        goals: List<String>.from(map['goals'] as List? ?? ['better_health']),
        dailyCalorieGoal:
            (map['dailyCalorieGoal'] as num?)?.toDouble() ?? 2000.0,
        dailyWaterGoal: (map['dailyWaterGoal'] as num?)?.toDouble() ?? 2.5,
        dailyStepGoal: (map['dailyStepGoal'] as num?)?.toInt() ?? 8000,
        dailySleepGoal: (map['dailySleepGoal'] as num?)?.toDouble() ?? 8.0,
        currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
        lastActiveDate: map['lastActiveDate'] != null
            ? (map['lastActiveDate'] as Timestamp).toDate()
            : null,
        notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
        units: map['units'] as String? ?? 'metric',
        isDarkMode: map['isDarkMode'] as bool? ?? false,
        createdAt: map['createdAt'] != null
            ? (map['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
      );

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    double? weight,
    double? height,
    int? age,
    String? gender,
    String? fitnessLevel,
    List<String>? goals,
    double? dailyCalorieGoal,
    double? dailyWaterGoal,
    int? dailyStepGoal,
    double? dailySleepGoal,
    int? currentStreak,
    DateTime? lastActiveDate,
    String? aiApiKey,
    bool? notificationsEnabled,
    String? units,
    bool? isDarkMode,
  }) =>
      UserModel(
        uid: uid,
        email: email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
        weight: weight ?? this.weight,
        height: height ?? this.height,
        age: age ?? this.age,
        gender: gender ?? this.gender,
        fitnessLevel: fitnessLevel ?? this.fitnessLevel,
        goals: goals ?? this.goals,
        dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
        dailyWaterGoal: dailyWaterGoal ?? this.dailyWaterGoal,
        dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
        dailySleepGoal: dailySleepGoal ?? this.dailySleepGoal,
        currentStreak: currentStreak ?? this.currentStreak,
        lastActiveDate: lastActiveDate ?? this.lastActiveDate,
        aiApiKey: aiApiKey ?? this.aiApiKey,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        units: units ?? this.units,
        isDarkMode: isDarkMode ?? this.isDarkMode,
        createdAt: createdAt,
      );
}
