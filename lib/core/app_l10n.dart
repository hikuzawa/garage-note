import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../data/database/database.dart';
import '../domain/models/maintenance_catalog.dart';
import '../services/csv_export_service.dart';
import '../services/obd/obd_protocol.dart';
import '../services/vehicle_icon_service.dart';

/// Bilingual (`ja` + `en`) localization for GarageNote.
///
/// Follows the iOS/system locale by default (`AppLanguage.system`) and can also
/// be overridden from Settings (`AppLanguage.ja` / `AppLanguage.en`).
@immutable
class AppL10n {
  const AppL10n(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  static const supportedLocales = <Locale>[
    Locale('ja'),
    Locale('en'),
  ];

  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static AppL10n of(BuildContext context) {
    final l10n = Localizations.of<AppL10n>(context, AppL10n);
    if (l10n != null) return l10n;
    final locale = Localizations.maybeLocaleOf(context);
    return AppL10n(locale ?? const Locale('ja'));
  }

  bool get isJapanese => locale.languageCode == 'ja';
  bool get isEnglish => !isJapanese;

  /// Concise inline selector for Japanese vs English UI copy.
  String t(String ja, String en) => isJapanese ? ja : en;

  String get currencySymbol => isJapanese ? '¥' : '\$';

  // --- Common buttons & labels ----------------------------------------------

  String get save => t('保存', 'Save');
  String get cancel => t('キャンセル', 'Cancel');
  String get delete => t('削除', 'Delete');
  String get edit => t('編集', 'Edit');
  String get add => t('追加', 'Add');
  String get open => t('開く', 'Open');
  String get close => t('閉じる', 'Close');
  String get notes => t('メモ', 'Notes');
  String get notSet => t('未設定', 'Not set');
  String get notRecorded => t('未記録', 'Not recorded');
  String get notRegistered => t('未登録', 'Not registered');

  // --- Enum & domain labels -------------------------------------------------

  String appLanguageLabel(AppLanguage language) => switch (language) {
    AppLanguage.system => t('システム設定', 'System Default'),
    AppLanguage.ja => '日本語',
    AppLanguage.en => 'English',
  };

  String themeModeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => t('システム設定', 'System'),
    ThemeMode.light => t('ライト', 'Light'),
    ThemeMode.dark => t('ダーク', 'Dark'),
  };

  String distanceUnitLabel(DistanceUnit unit) => switch (unit) {
    DistanceUnit.km => 'km',
    DistanceUnit.mile => isJapanese ? 'mile' : 'mi',
  };

  String vehicleKindLabel(VehicleKind kind) => switch (kind) {
    VehicleKind.car => t('普通車', 'Car'),
    VehicleKind.kei => t('軽自動車', 'Kei Car'),
    VehicleKind.motorcycle => t('バイク', 'Motorcycle'),
    VehicleKind.truck => t('貨物・商用車', 'Truck / Van'),
    VehicleKind.other => t('その他', 'Other'),
  };

  String fuelTypeLabel(FuelType type) => switch (type) {
    FuelType.regular => t('レギュラー', 'Regular'),
    FuelType.premium => t('ハイオク', 'Premium'),
    FuelType.diesel => t('軽油', 'Diesel'),
    FuelType.ev => t('電気', 'EV'),
    FuelType.other => t('その他', 'Other'),
  };

  String refuelLabel(FuelType type) =>
      type == FuelType.ev ? t('充電', 'Charge') : t('給油', 'Refuel');

  String recordRefuelLabel(FuelType type) => type == FuelType.ev
      ? t('充電を記録', 'Log Charge')
      : t('給油を記録', 'Log Fuel');

  String fuelVolumeLabel(FuelType type) =>
      type == FuelType.ev ? t('充電量', 'Charge Amount') : t('給油量', 'Fuel Volume');

  String maintenanceCategoryLabel(MaintenanceCategory category) => isJapanese
      ? MaintenanceCatalog.label(category)
      : MaintenanceCatalog.labelEn(category);

  String maintenanceItemName(MaintenanceItem item) =>
      item.category == MaintenanceCategory.custom
      ? (item.customName ?? t('その他', 'Other'))
      : maintenanceCategoryLabel(item.category);

  String maintenanceStatusLabel(MaintenanceStatus status) => switch (status) {
    MaintenanceStatus.overdue => t('超過', 'Overdue'),
    MaintenanceStatus.dueSoon => t('間もなく', 'Due Soon'),
    MaintenanceStatus.caution => t('注意', 'Caution'),
    MaintenanceStatus.ok => t('良好', 'Good'),
    MaintenanceStatus.unknown => t('未記録', 'No Record'),
    MaintenanceStatus.noSchedule => t('期限なし', 'No Schedule'),
  };

  String legalEventTypeLabel(LegalEventType type) => switch (type) {
    LegalEventType.shaken => t('車検', 'Inspection'),
    LegalEventType.inspection12m => t('12ヶ月点検', 'Annual Check'),
    LegalEventType.jibaiseki => t('自賠責保険', 'Liability Ins.'),
    LegalEventType.voluntaryInsurance => t('任意保険', 'Auto Insurance'),
    LegalEventType.autoTax => t('自動車税', 'Vehicle Tax'),
    LegalEventType.custom => t('その他', 'Other'),
  };

  String legalEventName(LegalEvent event) =>
      event.type == LegalEventType.custom
      ? (event.title ?? t('その他', 'Other'))
      : legalEventTypeLabel(event.type);

  String expenseCategoryLabel(ExpenseCategory category) => switch (category) {
    ExpenseCategory.tax => t('税金', 'Tax'),
    ExpenseCategory.insurance => t('保険', 'Insurance'),
    ExpenseCategory.shaken => t('車検', 'Inspection'),
    ExpenseCategory.parking => t('駐車場', 'Parking'),
    ExpenseCategory.toll => t('高速・有料道路', 'Tolls'),
    ExpenseCategory.carWash => t('洗車', 'Car Wash'),
    ExpenseCategory.accessory => t('用品・パーツ', 'Parts & Accessories'),
    ExpenseCategory.loan => t('ローン', 'Loan'),
    ExpenseCategory.other => t('その他', 'Other'),
  };

  String costCategoryLabel(CostCategory category) => switch (category) {
    CostCategory.fuel => t('燃料費', 'Fuel'),
    CostCategory.maintenance => t('整備費', 'Maintenance'),
    CostCategory.tax => t('税金', 'Tax'),
    CostCategory.insurance => t('保険', 'Insurance'),
    CostCategory.shaken => t('車検', 'Inspection'),
    CostCategory.parking => t('駐車場', 'Parking'),
    CostCategory.toll => t('高速・有料道路', 'Tolls'),
    CostCategory.carWash => t('洗車', 'Car Wash'),
    CostCategory.accessory => t('用品・パーツ', 'Parts & Accessories'),
    CostCategory.loan => t('ローン', 'Loan'),
    CostCategory.other => t('その他', 'Other'),
  };

  String paceSourceLabel(PaceSource source) => switch (source) {
    PaceSource.recentReadings => t('直近の走行記録から', 'From recent mileage'),
    PaceSource.allReadings => t('これまでの走行記録から', 'From mileage history'),
    PaceSource.sincePurchase => t('購入時からの平均', 'Average since purchase'),
    PaceSource.fallbackDefault => t('記録が少ないため概算', 'Estimated (limited data)'),
  };

  String vehicleIconStyleLabel(VehicleIconStyle style) => switch (style) {
    VehicleIconStyle.cutout => t('背景切り抜き', 'Cutout'),
    VehicleIconStyle.photo => t('写真そのまま', 'Original'),
    VehicleIconStyle.blueprint => t('精密イラスト調', 'Blueprint'),
  };

  String vehicleIconShapeLabel(VehicleIconShape shape) => switch (shape) {
    VehicleIconShape.roundedSquare => t('角丸スクエア', 'Rounded'),
    VehicleIconShape.circle => t('サークル', 'Circle'),
    VehicleIconShape.plate => t('プレート風', 'Plate'),
  };

  String csvExportKindLabel(CsvExportKind kind) => switch (kind) {
    CsvExportKind.fuel => t('給油記録', 'Fuel Logs'),
    CsvExportKind.maintenance => t('整備記録', 'Maintenance Logs'),
    CsvExportKind.expense => t('その他の費用', 'Other Expenses'),
    CsvExportKind.odometer => t('走行距離の履歴', 'Odometer History'),
    CsvExportKind.obd => t('OBD2の記録', 'OBD2 Logs'),
  };

  String kurumaKartePriorityLabel(String checkPriority) =>
      switch (checkPriority) {
        'high' => t('整備記録確認: 重要', 'Service Record: High Priority'),
        'medium' => t('要チェックあり', 'Check Recommended'),
        _ => t('標準点検', 'Standard Check'),
      };

  String? requiredSpecHint(MaintenanceCategory category) => isJapanese
      ? MaintenanceCatalog.requiredSpecHint(category)
      : MaintenanceCatalog.requiredSpecHintEn(category);

  String daysBeforeLabel(int days) => isJapanese
      ? (days == 1 ? '前日' : '$days日前')
      : (days == 1 ? '1 day before' : '$days days before');

  String intervalSecondsLabel(int seconds) {
    if (isJapanese) {
      return seconds < 60 ? '$seconds秒ごと' : '${seconds ~/ 60}分ごと';
    }
    return seconds < 60 ? 'Every ${seconds}s' : 'Every ${seconds ~/ 60}m';
  }

  String retentionDaysLabel(int days) {
    if (isJapanese) return days <= 0 ? '消さない' : '$days日ぶん';
    return days <= 0 ? 'Keep forever' : '$days days';
  }

  String get amazonProviderLabel => t('Amazonで探す', 'Search on Amazon');

  String get affiliateDisclosure => t(
    'Amazonのアソシエイトとして、GarageNoteは適格販売により収入を得ています。',
    'As an Amazon Associate, GarageNote earns from qualifying purchases.',
  );

  // --- OBD2 PIDs & trouble codes --------------------------------------------

  String obdPidLabel(ObdPid pid) => isJapanese
      ? pid.label
      : switch (pid) {
          ObdPid.engineLoad => 'Engine Load',
          ObdPid.coolantTemp => 'Coolant Temp',
          ObdPid.shortFuelTrim1 => 'Short Fuel Trim (B1)',
          ObdPid.longFuelTrim1 => 'Long Fuel Trim (B1)',
          ObdPid.shortFuelTrim2 => 'Short Fuel Trim (B2)',
          ObdPid.longFuelTrim2 => 'Long Fuel Trim (B2)',
          ObdPid.fuelPressure => 'Fuel Pressure',
          ObdPid.intakePressure => 'Intake Manifold Pressure',
          ObdPid.rpm => 'Engine RPM',
          ObdPid.speed => 'Vehicle Speed',
          ObdPid.timingAdvance => 'Timing Advance',
          ObdPid.intakeTemp => 'Intake Air Temp',
          ObdPid.mafRate => 'MAF Air Flow',
          ObdPid.throttle => 'Throttle Position',
          ObdPid.runTime => 'Engine Run Time',
          ObdPid.distanceWithMil => 'Distance with MIL On',
          ObdPid.fuelLevel => 'Fuel Level',
          ObdPid.distanceSinceCodesCleared => 'Distance Since Cleared',
          ObdPid.barometricPressure => 'Barometric Pressure',
          ObdPid.moduleVoltage => 'Control Module Voltage',
          ObdPid.absoluteLoad => 'Absolute Load',
          ObdPid.ambientTemp => 'Ambient Air Temp',
          ObdPid.oilTemp => 'Engine Oil Temp',
          ObdPid.fuelRate => 'Fuel Rate',
          ObdPid.odometer => 'Odometer',
        };

  String obdPidUnit(ObdPid pid) {
    if (isJapanese) return pid.unit;
    return switch (pid.unit) {
      '℃' => '°C',
      '秒' => 's',
      _ => pid.unit,
    };
  }

  String obdTroubleCodeDescription(String code, String? storedDescription) {
    if (isJapanese) {
      return storedDescription ??
          obdTroubleCodeDescriptions[code] ??
          'コードの意味は整備工場や検索でご確認ください';
    }
    return _enTroubleCodeDescriptions[code] ??
        'Please look up this code or consult a mechanic.';
  }

  static const _enTroubleCodeDescriptions = <String, String>{
    'P0300': 'Random / Multiple Cylinder Misfire',
    'P0301': 'Cylinder 1 Misfire Detected',
    'P0302': 'Cylinder 2 Misfire Detected',
    'P0303': 'Cylinder 3 Misfire Detected',
    'P0304': 'Cylinder 4 Misfire Detected',
    'P0305': 'Cylinder 5 Misfire Detected',
    'P0306': 'Cylinder 6 Misfire Detected',
    'P0171': 'System Too Lean (Bank 1)',
    'P0172': 'System Too Rich (Bank 1)',
    'P0174': 'System Too Lean (Bank 2)',
    'P0175': 'System Too Rich (Bank 2)',
    'P0420': 'Catalyst System Efficiency Below Threshold (Bank 1)',
    'P0430': 'Catalyst System Efficiency Below Threshold (Bank 2)',
    'P0442': 'EVAP Emission Control System Leak (Small)',
    'P0455': 'EVAP Emission Control System Leak (Large)',
    'P0456': 'EVAP Emission Control System Leak (Very Small)',
    'P0128': 'Coolant Thermostat Below Regulating Temp',
    'P0135': 'O2 Sensor Heater Circuit (Bank 1 Sensor 1)',
    'P0141': 'O2 Sensor Heater Circuit (Bank 1 Sensor 2)',
    'P0101': 'Mass Air Flow Circuit Range/Performance',
    'P0113': 'Intake Air Temp Circuit High Input',
    'P0121': 'Throttle Position Sensor Range/Performance',
    'P0217': 'Engine Overtemperature Condition',
    'P0505': 'Idle Control System Malfunction',
    'P0562': 'System Voltage Low',
    'P0563': 'System Voltage High',
  };
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ja' || locale.languageCode == 'en';

  @override
  Future<AppL10n> load(Locale locale) =>
      SynchronousFuture<AppL10n>(AppL10n(locale));

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

extension AppL10nBuildContext on BuildContext {
  AppL10n get l10n => AppL10n.of(this);
}
