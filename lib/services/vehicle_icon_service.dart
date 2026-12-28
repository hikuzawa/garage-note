import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 愛車アイコンの表現スタイル。
enum VehicleIconStyle {
  cutout('背景切り抜き'),
  photo('写真そのまま'),
  blueprint('精密イラスト調');

  const VehicleIconStyle(this.label);
  final String label;
}

/// 愛車アイコンの表示形状。
enum VehicleIconShape {
  roundedSquare('角丸スクエア'),
  circle('サークル'),
  plate('プレート風');

  const VehicleIconShape(this.label);
  final String label;

  static VehicleIconShape fromName(String? name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    return VehicleIconShape.roundedSquare;
  }

  BorderRadius borderRadiusFor(double size) => switch (this) {
    VehicleIconShape.circle => BorderRadius.circular(size / 2),
    VehicleIconShape.plate => BorderRadius.circular(size * 0.14),
    VehicleIconShape.roundedSquare => BorderRadius.circular(size * 0.24),
  };
}

/// 愛車アイコンスタジオの背景トーンプリセット。
@immutable
class VehicleIconBackdrop {
  const VehicleIconBackdrop({
    required this.id,
    required this.label,
    required this.topColor,
    required this.bottomColor,
    required this.swatchColor,
  });

  final String id;
  final String label;
  final Color topColor;
  final Color bottomColor;
  final Color swatchColor;

  Gradient get gradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [topColor, bottomColor],
  );

  static const presets = <VehicleIconBackdrop>[
    VehicleIconBackdrop(
      id: 'steel_soft',
      label: '淡スチールブルー',
      topColor: Color(0xFFEAF1F7),
      bottomColor: Color(0xFFD4E4F2),
      swatchColor: Color(0xFFEAF1F7),
    ),
    VehicleIconBackdrop(
      id: 'pure_white',
      label: 'ピュアホワイト',
      topColor: Color(0xFFFFFFFF),
      bottomColor: Color(0xFFF1F5F9),
      swatchColor: Color(0xFFFFFFFF),
    ),
    VehicleIconBackdrop(
      id: 'steel_deep',
      label: 'スチールブルー',
      topColor: Color(0xFF3971A3),
      bottomColor: Color(0xFF1E4366),
      swatchColor: Color(0xFF2C5F8D),
    ),
    VehicleIconBackdrop(
      id: 'night_slate',
      label: 'ナイトスレート',
      topColor: Color(0xFF334155),
      bottomColor: Color(0xFF0F172A),
      swatchColor: Color(0xFF1E293B),
    ),
    VehicleIconBackdrop(
      id: 'warm_silver',
      label: 'ウォームシルバー',
      topColor: Color(0xFFF1F5F9),
      bottomColor: Color(0xFFCBD5E1),
      swatchColor: Color(0xFFE2E8F0),
    ),
    VehicleIconBackdrop(
      id: 'accent_red',
      label: 'アクセントレッド',
      topColor: Color(0xFFFFF1F2),
      bottomColor: Color(0xFFFECDD3),
      swatchColor: Color(0xFFFEE2E2),
    ),
  ];
}

/// iOS 17+ の端末内 Vision フレームワークを用いた背景切り抜きサービス。
///
/// API 課金ゼロ・完全オフラインで動作し、未対応環境（iOS 16 以下 / Web /
/// テスト環境）では例外を出さずに `false` / `null` を返す。
class VehicleIconCutoutService {
  const VehicleIconCutoutService();

  static const _channel = MethodChannel('com.hikuzawa.garagenote/vehicle_icon');

  Future<bool> isSupported() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return false;
    try {
      final result = await _channel.invokeMethod<bool>('isCutoutSupported');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// 画像バイト列から被写体を切り抜いた透過 PNG を返す。
  Future<Uint8List?> removeBackground(Uint8List imageBytes) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return null;
    try {
      return await _channel.invokeMethod<Uint8List>(
        'removeBackground',
        imageBytes,
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

/// 「精密イラスト調」用のオフライン・スチールブルー調カラーフィルタ。
const ColorFilter blueprintVehicleFilter = ColorFilter.matrix(<double>[
  0.22, 0.44, 0.14, 0, 12,
  0.24, 0.48, 0.22, 0, 28,
  0.26, 0.56, 0.42, 0, 56,
  0.00, 0.00, 0.00, 1, 0,
]);
