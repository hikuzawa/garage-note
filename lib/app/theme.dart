import 'package:flutter/material.dart';

import '../domain/models/enums.dart';

/// GarageNote「精密コックピット＆整備手帳」デザインシステム。
///
/// 素の Material 3 ではなく、#F5F7FA キャンバス・1px #E2E8F0 境界線の
/// 白カード・スチールブルー #2C5F8D・等幅数字で計器盤のような視認性を実現する。
abstract final class AppTheme {
  /// 深いスチールブルー。工具箱・計器盤のイメージ。
  static const seed = Color(0xFF2C5F8D);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final surfaces = AppSurfaceColors.of(brightness);
    final isLight = brightness == Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    ).copyWith(
      primary: surfaces.primary,
      onPrimary: isLight ? Colors.white : const Color(0xFF0A141E),
      primaryContainer: surfaces.primarySoft,
      onPrimaryContainer: surfaces.primary,
      surface: surfaces.canvas,
      onSurface: surfaces.textPrimary,
      onSurfaceVariant: surfaces.textSecondary,
      surfaceContainerLowest: surfaces.card,
      surfaceContainerLow: surfaces.card,
      surfaceContainer: surfaces.cardMuted,
      surfaceContainerHigh: surfaces.cardMuted,
      surfaceContainerHighest: surfaces.cardMuted,
      outline: surfaces.border,
      outlineVariant: surfaces.border,
    );

    final baseText = ThemeData(brightness: brightness).textTheme.apply(
      bodyColor: surfaces.textPrimary,
      displayColor: surfaces.textPrimary,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: surfaces.canvas,
      textTheme: baseText,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        backgroundColor: surfaces.canvas,
        foregroundColor: surfaces.textPrimary,
        titleTextStyle: baseText.titleLarge?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: surfaces.textPrimary,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaces.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: surfaces.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: surfaces.border,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: 12,
        iconColor: surfaces.textSecondary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaces.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: surfaces.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: surfaces.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: surfaces.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: surfaces.primary,
          foregroundColor: isLight ? Colors.white : const Color(0xFF0A141E),
          elevation: 0,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: surfaces.primary,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          side: BorderSide(color: surfaces.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: surfaces.primary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? surfaces.primary
              : (isLight ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaces.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaces.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      extensions: [StatusColors.of(brightness), surfaces],
    );
  }
}

/// サーフェス・ブランド・連携色の拡張トークン。
@immutable
class AppSurfaceColors extends ThemeExtension<AppSurfaceColors> {
  const AppSurfaceColors({
    required this.canvas,
    required this.card,
    required this.cardMuted,
    required this.border,
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.primaryBorder,
    required this.sisterNavy,
    required this.textPrimary,
    required this.textSecondary,
    required this.tabBarBg,
  });

  factory AppSurfaceColors.of(Brightness brightness) =>
      brightness == Brightness.light
      ? const AppSurfaceColors(
          canvas: Color(0xFFF5F7FA),
          card: Color(0xFFFFFFFF),
          cardMuted: Color(0xFFEEF2F6),
          border: Color(0xFFE2E8F0),
          primary: Color(0xFF2C5F8D),
          primaryDark: Color(0xFF1E4366),
          primarySoft: Color(0xFFEAF1F7),
          primaryBorder: Color(0xFFC7D9EA),
          sisterNavy: Color(0xFF0F2B46),
          textPrimary: Color(0xFF16202A),
          textSecondary: Color(0xFF5F6C7B),
          tabBarBg: Color(0xF5FFFFFF),
        )
      : const AppSurfaceColors(
          canvas: Color(0xFF0E141B),
          card: Color(0xFF161F2A),
          cardMuted: Color(0xFF1E2936),
          border: Color(0xFF263445),
          primary: Color(0xFF6DA6DB),
          primaryDark: Color(0xFF1A3550),
          primarySoft: Color(0xFF1A2C3E),
          primaryBorder: Color(0xFF2D4660),
          sisterNavy: Color(0xFF162C46),
          textPrimary: Color(0xFFF0F4F8),
          textSecondary: Color(0xFF94A3B8),
          tabBarBg: Color(0xF5121A24),
        );

  final Color canvas;
  final Color card;
  final Color cardMuted;
  final Color border;
  final Color primary;
  final Color primaryDark;
  final Color primarySoft;
  final Color primaryBorder;
  final Color sisterNavy;
  final Color textPrimary;
  final Color textSecondary;
  final Color tabBarBg;

  @override
  AppSurfaceColors copyWith({
    Color? canvas,
    Color? card,
    Color? cardMuted,
    Color? border,
    Color? primary,
    Color? primaryDark,
    Color? primarySoft,
    Color? primaryBorder,
    Color? sisterNavy,
    Color? textPrimary,
    Color? textSecondary,
    Color? tabBarBg,
  }) => AppSurfaceColors(
    canvas: canvas ?? this.canvas,
    card: card ?? this.card,
    cardMuted: cardMuted ?? this.cardMuted,
    border: border ?? this.border,
    primary: primary ?? this.primary,
    primaryDark: primaryDark ?? this.primaryDark,
    primarySoft: primarySoft ?? this.primarySoft,
    primaryBorder: primaryBorder ?? this.primaryBorder,
    sisterNavy: sisterNavy ?? this.sisterNavy,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    tabBarBg: tabBarBg ?? this.tabBarBg,
  );

  @override
  AppSurfaceColors lerp(AppSurfaceColors? other, double t) {
    if (other == null) return this;
    return AppSurfaceColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardMuted: Color.lerp(cardMuted, other.cardMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      primaryBorder: Color.lerp(primaryBorder, other.primaryBorder, t)!,
      sisterNavy: Color.lerp(sisterNavy, other.sisterNavy, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      tabBarBg: Color.lerp(tabBarBg, other.tabBarBg, t)!,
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
    MaintenanceStatus.overdue => Icons.error_outline,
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
  AppSurfaceColors get surfaces =>
      Theme.of(this).extension<AppSurfaceColors>() ??
      AppSurfaceColors.of(Theme.of(this).brightness);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get texts => Theme.of(this).textTheme;
}

/// 走行距離・燃費・残日数・金額を等幅数字（tabular-nums）で表示するヘルパー。
extension TabularTextStyleX on TextStyle {
  TextStyle get tabular => copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
