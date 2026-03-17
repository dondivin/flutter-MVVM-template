class AppSettings {
  final String id;
  final int sessionDurationMinutes;
  final int maxLoginAttempts;
  final int lockDurationMinutes;
  final bool maintenanceMode;

  AppSettings({
    required this.id,
    this.sessionDurationMinutes = 60,
    this.maxLoginAttempts = 5,
    this.lockDurationMinutes = 15,
    this.maintenanceMode = false,
  });

  factory AppSettings.fromFirebase(Map<String, dynamic> data) {
    return AppSettings(
      id: data['uid'] ?? data['id'] ?? '',
      sessionDurationMinutes: (data['sessionDurationMinutes'] ?? 60) as int,
      maxLoginAttempts: (data['maxLoginAttempts'] ?? 5) as int,
      lockDurationMinutes: (data['lockDurationMinutes'] ?? 15) as int,
      maintenanceMode: data['maintenanceMode'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'sessionDurationMinutes': sessionDurationMinutes,
      'maxLoginAttempts': maxLoginAttempts,
      'lockDurationMinutes': lockDurationMinutes,
      'maintenanceMode': maintenanceMode,
    };
  }

  AppSettings copyWith({
    String? id,
    int? sessionDurationMinutes,
    int? maxLoginAttempts,
    int? lockDurationMinutes,
    bool? maintenanceMode,
  }) {
    return AppSettings(
      id: id ?? this.id,
      sessionDurationMinutes:
          sessionDurationMinutes ?? this.sessionDurationMinutes,
      maxLoginAttempts: maxLoginAttempts ?? this.maxLoginAttempts,
      lockDurationMinutes: lockDurationMinutes ?? this.lockDurationMinutes,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
    );
  }

  static final defaults = AppSettings(id: 'default');
}
