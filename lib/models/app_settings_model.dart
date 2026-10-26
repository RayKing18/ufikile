class AppSettings {
  final String userName;
  final double shakeSensitivity;
  final int gracePeriodSeconds;
  final bool autoSmsEnabled;
  final bool isVibrationEnabled;

  const AppSettings({
    this.userName = '',
    this.shakeSensitivity = 25.0,
    this.gracePeriodSeconds = 30,
    this.autoSmsEnabled = true,
    this.isVibrationEnabled = true,
  });

  factory AppSettings.defaults() => const AppSettings();

  AppSettings copyWith({
    String? userName,
    double? shakeSensitivity,
    int? gracePeriodSeconds,
    bool? autoSmsEnabled,
    bool? isVibrationEnabled,
  }) {
    return AppSettings(
      userName: userName ?? this.userName,
      shakeSensitivity: shakeSensitivity ?? this.shakeSensitivity,
      gracePeriodSeconds: gracePeriodSeconds ?? this.gracePeriodSeconds,
      autoSmsEnabled: autoSmsEnabled ?? this.autoSmsEnabled,
      isVibrationEnabled: isVibrationEnabled ?? this.isVibrationEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'shakeSensitivity': shakeSensitivity,
      'gracePeriodSeconds': gracePeriodSeconds,
      'autoSmsEnabled': autoSmsEnabled,
      'isVibrationEnabled': isVibrationEnabled,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      userName: json['userName'] as String? ?? '',
      shakeSensitivity: (json['shakeSensitivity'] as num?)?.toDouble() ?? 25.0,
      gracePeriodSeconds: json['gracePeriodSeconds'] as int? ?? 30,
      autoSmsEnabled: json['autoSmsEnabled'] as bool? ?? true,
      isVibrationEnabled: json['isVibrationEnabled'] as bool? ?? true,
    );
  }
}
