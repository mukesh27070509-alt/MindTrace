class UserProfile {
  const UserProfile({
    required this.name,
    required this.goals,
    required this.interests,
    required this.dailyTargetMinutes,
    required this.totalXp,
    required this.streakDays,
    required this.onboardingCompleted,
    this.lastActiveDate,
  });

  final String name;
  final List<String> goals;
  final List<String> interests;
  final int dailyTargetMinutes;
  final int totalXp;
  final int streakDays;
  final bool onboardingCompleted;
  final DateTime? lastActiveDate;

  factory UserProfile.initial() {
    return UserProfile(
      name: 'Agent',
      goals: const ['Sharpen observation', 'Communicate with calm confidence'],
      interests: const ['Observation', 'Deduction', 'Communication'],
      dailyTargetMinutes: 15,
      totalXp: 340,
      streakDays: 4,
      onboardingCompleted: false,
      lastActiveDate: DateTime.now(),
    );
  }

  UserProfile copyWith({
    String? name,
    List<String>? goals,
    List<String>? interests,
    int? dailyTargetMinutes,
    int? totalXp,
    int? streakDays,
    bool? onboardingCompleted,
    DateTime? lastActiveDate,
  }) {
    return UserProfile(
      name: name ?? this.name,
      goals: goals ?? this.goals,
      interests: interests ?? this.interests,
      dailyTargetMinutes: dailyTargetMinutes ?? this.dailyTargetMinutes,
      totalXp: totalXp ?? this.totalXp,
      streakDays: streakDays ?? this.streakDays,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'goals': goals,
        'interests': interests,
        'dailyTargetMinutes': dailyTargetMinutes,
        'totalXp': totalXp,
        'streakDays': streakDays,
        'onboardingCompleted': onboardingCompleted,
        'lastActiveDate': lastActiveDate?.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawGoals = (json['goals'] as List<dynamic>?) ?? const [];
    final rawInterests = (json['interests'] as List<dynamic>?) ?? const [];
    return UserProfile(
      name: json['name'] as String? ?? 'Agent',
      goals: rawGoals.map((e) => e.toString()).toList(),
      interests: rawInterests.map((e) => e.toString()).toList(),
      dailyTargetMinutes: (json['dailyTargetMinutes'] as num?)?.toInt() ?? 15,
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      lastActiveDate:
          DateTime.tryParse(json['lastActiveDate'] as String? ?? ''),
    );
  }
}
