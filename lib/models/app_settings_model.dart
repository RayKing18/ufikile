/// Configurable application settings for Ufikile safety companion.
class AppSettings {
  final double shakeSensitivity; // Acceleration threshold in m/s^2 (default 25.0)
  final int gracePeriodSeconds;  // Warning screen countdown before auto-SMS dispatch
  final bool autoSmsEnabled;     // Automatically send SMS when walk timer expires
  final bool isVibrationEnabled; // Haptic feedback on timer updates and panic
  final String customSmsTemplate; // Editable SMS text containing location placeholder

  const AppSettings({
    this.shakeSensitivity = 25.0,
    this.gracePeriodSeconds = 30,
    this.autoSmsEnabled = true,
    this.isVibrationEnabled = true,
    this.customSmsTemplate =
        "EMERGENCY [Ufikile Alert]: I have not checked in from my commute. My last location: {LOCATION}. Please call or check on me immediately.",
  });

  /// Factory producing default configuration
  factory AppSettings.defaults() => const AppSettings();

  /// Creates a copy with modified values
  AppSettings copyWith({
    double? shakeSensitivity,
    int? gracePeriodSeconds,
    bool? autoSmsEnabled,
    bool? isVibrationEnabled,
    String? customSmsTemplate,
  }) {
    return AppSettings(
      shakeSensitivity: shakeSensitivity ?? this.shakeSensitivity,
      gracePeriodSeconds: gracePeriodSeconds ?? this.gracePeriodSeconds,
      autoSmsEnabled: autoSmsEnabled ?? this.autoSmsEnabled,
      isVibrationEnabled: isVibrationEnabled ?? this.isVibrationEnabled,
      customSmsTemplate: customSmsTemplate ?? this.customSmsTemplate,
    );
  }

  /// Converts settings to JSON Map
  Map<String, dynamic> toJson() {
    return {
      'shakeSensitivity': shakeSensitivity,
      'gracePeriodSeconds': gracePeriodSeconds,
      'autoSmsEnabled': autoSmsEnabled,
      'isVibrationEnabled': isVibrationEnabled,
      'customSmsTemplate': customSmsTemplate,
    };
  }

  /// Restores settings from JSON Map
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      shakeSensitivity: (json['shakeSensitivity'] as num?)?.toDouble() ?? 25.0,
      gracePeriodSeconds: json['gracePeriodSeconds'] as int? ?? 30,
      autoSmsEnabled: json['autoSmsEnabled'] as bool? ?? true,
      isVibrationEnabled: json['isVibrationEnabled'] as bool? ?? true,
      customSmsTemplate: json['customSmsTemplate'] as String? ??
          "EMERGENCY [Ufikile Alert]: I have not checked in from my commute. My last location: {LOCATION}. Please call or check on me immediately.",
    );
  }
}
