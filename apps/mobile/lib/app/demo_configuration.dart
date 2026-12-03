/// Compile-time demo switches shared by application features.
///
/// Synthetic data is only enabled for an explicitly requested debug preview.
/// Profile and release builds ignore the `SHOW_*_DEMO` switches.
abstract final class DemoConfiguration {
  static const bool debugBuild =
      !bool.fromEnvironment('dart.vm.product') &&
      !bool.fromEnvironment('dart.vm.profile');
  static const bool today =
      debugBuild && bool.fromEnvironment('SHOW_TODAY_DEMO');
  static const bool calendar =
      debugBuild && bool.fromEnvironment('SHOW_CALENDAR_DEMO');
  static const bool care = debugBuild && bool.fromEnvironment('SHOW_CARE_DEMO');
  static const bool insights =
      debugBuild && bool.fromEnvironment('SHOW_INSIGHTS_DEMO');
  static const bool designSystem =
      debugBuild && bool.fromEnvironment('SHOW_DESIGN_SYSTEM');

  static const String careState = String.fromEnvironment(
    'CARE_DEMO_STATE',
    defaultValue: 'upcoming',
  );

  static const DemoSettings current = DemoSettings(
    today: today,
    calendar: calendar,
    care: care,
    insights: insights,
    designSystem: designSystem,
    careStateName: careState,
  );

  /// Daily Agenda can reuse either of its explicitly enabled schedule demos.
  static const bool agenda = today || calendar;

  /// Exposed so release/profile behavior can be tested without rebuilding the
  /// test process with different Dart environment constants.
  static bool permits({required bool debugBuild, required bool requested}) =>
      debugBuild && requested;
}

/// Immutable snapshot of the already approved compile-time demo switches.
/// Features receive one shared snapshot from the application boundary.
final class DemoSettings {
  const DemoSettings({
    this.today = false,
    this.calendar = false,
    this.care = false,
    this.insights = false,
    this.designSystem = false,
    this.careStateName = 'upcoming',
  });

  final bool today;
  final bool calendar;
  final bool care;
  final bool insights;
  final bool designSystem;
  final String careStateName;

  bool get agenda => today || calendar;
}
