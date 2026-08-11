import 'package:flutter/material.dart';

import '../domain/models/enums.dart';

/// Material 3 のテーマ。
///
/// 消耗品ステータスの色はブランドカラーとは別軸なので、
/// ColorScheme に混ぜず [StatusColors] として拡張で持つ。
abstract final class AppTheme {
  /// 深いブルー。工具箱・計器盤のイメージ。
  static const seed = Color(0xFF2C5F8D);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      // 日本語のフォールバックは端末任せ。フォントを同梱すると
      // アプリサイズが数MB単位で増えるため v1 では持たない。
      visualDensity: VisualDensity.adaptivePlatformDensity,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        scrolledUnderElevation: 2,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        // 48dp を下回らないようにする（アクセシビリティ）。
        minVerticalPadding: 12,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
      ),
      extensions: [StatusColors.of(brightness)],
    );
  }
}

/// 消耗品・期限のステータス色。
///
/// 色だけに頼らず、UI 側では必ずアイコンとラベルも併記すること
/// （色覚特性への配慮）。
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.overdue,
    required this.dueSoon,
    required this.caution,
    required this.ok,
    required this.neutral,
    required this.onStatus,
  });

  factory StatusColors.of(Brightness brightness) =>
      brightness == Brightness.light
      ? const StatusColors(
          overdue: Color(0xFFD32F2F),
          dueSoon: Color(0xFFE65100),
          caution: Color(0xFFB58900),
          ok: Color(0xFF2E7D32),
          neutral: Color(0xFF757575),
          onStatus: Colors.white,
        )
      : const StatusColors(
          overdue: Color(0xFFEF5350),
          dueSoon: Color(0xFFFF9800),
          caution: Color(0xFFD4AC0D),
          ok: Color(0xFF66BB6A),
          neutral: Color(0xFF9E9E9E),
          onStatus: Color(0xFF101418),
        );

  final Color overdue;
  final Color dueSoon;
  final Color caution;
  final Color ok;
  final Color neutral;
  final Color onStatus;

  Color forStatus(MaintenanceStatus status) => switch (status) {
    MaintenanceStatus.overdue => overdue,
    MaintenanceStatus.dueSoon => dueSoon,
    MaintenanceStatus.caution => caution,
    MaintenanceStatus.ok => ok,
    MaintenanceStatus.unknown => neutral,
    MaintenanceStatus.noSchedule => neutral,
  };

  static IconData iconFor(MaintenanceStatus status) => switch (status) {
    MaintenanceStatus.overdue => Icons.error,
    MaintenanceStatus.dueSoon => Icons.warning_amber_rounded,
    MaintenanceStatus.caution => Icons.info_outline,
    MaintenanceStatus.ok => Icons.check_circle_outline,
    MaintenanceStatus.unknown => Icons.help_outline,
    MaintenanceStatus.noSchedule => Icons.remove_circle_outline,
  };

  @override
  StatusColors copyWith({
    Color? overdue,
    Color? dueSoon,
    Color? caution,
    Color? ok,
    Color? neutral,
    Color? onStatus,
  }) => StatusColors(
    overdue: overdue ?? this.overdue,
    dueSoon: dueSoon ?? this.dueSoon,
    caution: caution ?? this.caution,
    ok: ok ?? this.ok,
    neutral: neutral ?? this.neutral,
    onStatus: onStatus ?? this.onStatus,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      overdue: Color.lerp(overdue, other.overdue, t)!,
      dueSoon: Color.lerp(dueSoon, other.dueSoon, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      onStatus: Color.lerp(onStatus, other.onStatus, t)!,
    );
  }
}

extension StatusColorsX on BuildContext {
  StatusColors get statusColors => Theme.of(this).extension<StatusColors>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get texts => Theme.of(this).textTheme;
}
