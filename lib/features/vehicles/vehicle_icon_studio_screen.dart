import 'dart:async';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../services/vehicle_icon_service.dart';
import '../../services/vehicle_photo_service.dart';
import '../shared/widgets.dart';

/// アイコン作成モーダルの返り値（車両未作成時に `VehicleFormScreen` へ返す）。
class VehicleIconResult {
  const VehicleIconResult({required this.photoPath, required this.shape});

  final String photoPath;
  final VehicleIconShape shape;
}

/// 愛車の実写写真からスタジオ風の愛車アイコンを作成するモーダル画面。
///
/// - 1:1 の正方形キャンバス上でズーム・位置調整
/// - 表現スタイル: 背景切り抜き（iOS 17+ 端末内 Vision）/ 写真そのまま / 精密イラスト調
/// - 形状（角丸スクエア / サークル / プレート風）と背景カラー6色
/// - 切替ピル / ホーム / 車両一覧のライブプレビュー
class VehicleIconStudioScreen extends ConsumerStatefulWidget {
  const VehicleIconStudioScreen({
    super.key,
    this.vehicleId,
    this.initialPhotoPath,
    this.vehicleKind = VehicleKind.car,
    this.vehicleName = '愛車',
    this.odometerKm = 0,
  });

  /// null の場合は呼び出し元へ [VehicleIconResult] を返す。
  final String? vehicleId;
  final String? initialPhotoPath;
  final VehicleKind vehicleKind;
  final String vehicleName;
  final double odometerKm;

  @override
  ConsumerState<VehicleIconStudioScreen> createState() =>
      _VehicleIconStudioScreenState();
}

class _VehicleIconStudioScreenState
    extends ConsumerState<VehicleIconStudioScreen> {
  final _photoService = const VehiclePhotoService();
  final _cutoutService = const VehicleIconCutoutService();
  final _exportKey = GlobalKey();
  final _transformController = TransformationController();

  Uint8List? _originalBytes;
  Uint8List? _cutoutBytes;
  String? _loadedPath;
  VehicleIconStyle _style = VehicleIconStyle.cutout;
  VehicleIconShape _shape = VehicleIconShape.roundedSquare;
  VehicleIconBackdrop _backdrop = VehicleIconBackdrop.presets.first;

  double _zoom = 1.0;
  bool _cutoutSupported = false;
  bool _processingCutout = false;
  bool _saving = false;
  bool _initialized = false;

  VehicleKind _kind = VehicleKind.car;
  String _vehicleName = '愛車';
  double _odometerKm = 0;

  @override
  void initState() {
    super.initState();
    _kind = widget.vehicleKind;
    _vehicleName = widget.vehicleName;
    _odometerKm = widget.odometerKm;
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final supported = await _cutoutService.isSupported();
    if (!mounted) return;
    setState(() {
      _cutoutSupported = supported;
      if (!supported) _style = VehicleIconStyle.photo;
    });

    if (widget.vehicleId != null) {
      final vehicle = await ref
          .read(vehicleRepositoryProvider)
          .getById(widget.vehicleId!);
      final shapeName = await ref
          .read(settingsRepositoryProvider)
          .watchVehicleIconShape(widget.vehicleId!)
          .first;
      if (!mounted) return;
      if (vehicle != null) {
        _kind = vehicle.kind;
        _vehicleName = vehicle.name;
        _odometerKm = vehicle.currentOdometerKm;
        _loadedPath = vehicle.photoPath;
      }
      _shape = VehicleIconShape.fromName(shapeName);
    } else {
      _loadedPath = widget.initialPhotoPath;
    }

    if (_loadedPath != null) {
      final bytes = await _photoService.readBytes(_loadedPath);
      if (!mounted) return;
      setState(() {
        _originalBytes = bytes;
        _initialized = true;
      });
      if (bytes != null && _cutoutSupported) {
        await _runCutout(bytes);
      }
    } else {
      setState(() => _initialized = true);
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final bytes = await _photoService.pickImageBytes(source);
      if (bytes == null || !mounted) return;
      setState(() {
        _originalBytes = bytes;
        _cutoutBytes = null;
        _zoom = 1.0;
        _transformController.value = Matrix4.identity();
      });
      if (_cutoutSupported && _style == VehicleIconStyle.cutout) {
        await _runCutout(bytes);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.t('写真を取得できませんでした', 'Could not load photo'),
          ),
        ),
      );
    }
  }

  Future<void> _runCutout(Uint8List bytes) async {
    if (_processingCutout) return;
    setState(() => _processingCutout = true);
    final result = await _cutoutService.removeBackground(bytes);
    if (!mounted) return;
    setState(() {
      _cutoutBytes = result;
      _processingCutout = false;
    });
  }

  Future<void> _selectStyle(VehicleIconStyle style) async {
    setState(() => _style = style);
    if (style == VehicleIconStyle.cutout &&
        _cutoutSupported &&
        _cutoutBytes == null &&
        _originalBytes != null) {
      await _runCutout(_originalBytes!);
    }
  }

  void _setZoom(double value) {
    final clamped = value.clamp(0.8, 2.5);
    setState(() => _zoom = clamped);
    final m = Matrix4.identity()..scaleByDouble(clamped, clamped, 1, 1);
    _transformController.value = m;
  }

  Future<void> _apply() async {
    final l10n = context.l10n;
    if (_originalBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.t('先に愛車の写真を選択してください', 'Please select a vehicle photo first'),
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final boundary =
          _exportKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      Uint8List pngBytes;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) {
          throw StateError('PNG変換に失敗しました');
        }
        pngBytes = byteData.buffer.asUint8List();
      } else {
        pngBytes = _activeBytes()!;
      }

      final newPath = await _photoService.saveProcessedPng(pngBytes);

      if (widget.vehicleId != null) {
        final oldPath = _loadedPath;
        await ref
            .read(vehicleRepositoryProvider)
            .update(
              widget.vehicleId!,
              VehiclesCompanion(photoPath: Value(newPath)),
            );
        await ref
            .read(settingsRepositoryProvider)
            .setVehicleIconShape(widget.vehicleId!, _shape.name);
        if (oldPath != null && oldPath != newPath) {
          unawaited(_photoService.deleteIfLocalFile(oldPath));
        }
        if (mounted) Navigator.pop(context, true);
      } else {
        if (mounted) {
          Navigator.pop(
            context,
            VehicleIconResult(photoPath: newPath, shape: _shape),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.t('アイコンの保存に失敗しました（$e）', 'Failed to save icon ($e)'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Uint8List? _activeBytes() {
    if (_style == VehicleIconStyle.cutout && _cutoutBytes != null) {
      return _cutoutBytes;
    }
    return _originalBytes;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: s.canvas,
      appBar: AppBar(
        leadingWidth: 96,
        leading: TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(
            l10n.cancel,
            style: TextStyle(
              color: s.textSecondary,
              fontWeight: FontWeight.w500,
              fontSize: 13.5,
            ),
          ),
        ),
        centerTitle: true,
        title: Text(l10n.t('愛車アイコンを作成', 'Vehicle Icon Studio')),
        actions: [
          TextButton(
            onPressed: _saving ? null : _apply,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    l10n.save,
                    style: TextStyle(
                      color: s.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: !_initialized
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _buildPreviewCard(context),
                const SizedBox(height: 14),
                _buildStyleCard(context),
                const SizedBox(height: 14),
                _buildShapeAndBackdropCard(context),
                const SizedBox(height: 14),
                _buildLiveUsageCard(context),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _saving ? null : _apply,
                    child: Text(
                      l10n.t('この愛車アイコンを適用する', 'Apply Vehicle Icon'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildPreviewCard(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          children: [
            Container(
              width: 244,
              height: 244,
              decoration: BoxDecoration(
                color: s.canvas,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: s.border),
              ),
              child: CustomPaint(
                painter: _GridPainter(color: s.border.withValues(alpha: 0.7)),
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RepaintBoundary(
                        key: _exportKey,
                        child: _buildIconCanvas(
                          size: 180,
                          interactive: true,
                          shape: _shape,
                        ),
                      ),
                      if (_processingCutout)
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            borderRadius: _shape.borderRadiusFor(180),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.t('背景を切り抜き中…', 'Removing background...'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.zoom_out_rounded, size: 18, color: s.textSecondary),
                Expanded(
                  child: Slider(
                    value: _zoom,
                    min: 0.8,
                    max: 2.5,
                    activeColor: s.primary,
                    inactiveColor: s.cardMuted,
                    onChanged: _originalBytes == null ? null : _setZoom,
                  ),
                ),
                Icon(Icons.zoom_in_rounded, size: 18, color: s.textSecondary),
                const SizedBox(width: 6),
                SizedBox(
                  width: 38,
                  child: Text(
                    '${_zoom.toStringAsFixed(1)}x',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: s.primary,
                    ).tabular,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(l10n.t('写真を変更', 'Library')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: Text(l10n.t('撮影する', 'Camera')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconCanvas({
    required double size,
    required VehicleIconShape shape,
    bool interactive = false,
    VehicleIconStyle? overrideStyle,
  }) {
    final style = overrideStyle ?? _style;
    final bytes = style == VehicleIconStyle.cutout && _cutoutBytes != null
        ? _cutoutBytes
        : _originalBytes;
    final radius = shape.borderRadiusFor(size);
    final isCutoutActive =
        style == VehicleIconStyle.cutout && _cutoutBytes != null;

    Widget content;
    if (bytes == null) {
      content = Icon(
        vehicleIcon(_kind),
        size: size * 0.48,
        color: _backdrop.swatchColor == const Color(0xFF1E293B) ||
                _backdrop.swatchColor == const Color(0xFF2C5F8D)
            ? Colors.white.withValues(alpha: 0.92)
            : context.surfaces.primary,
      );
    } else {
      Widget imageWidget = Image.memory(
        bytes,
        fit: isCutoutActive ? BoxFit.contain : BoxFit.cover,
        width: size,
        height: size,
        gaplessPlayback: true,
      );
      if (style == VehicleIconStyle.blueprint) {
        imageWidget = ColorFiltered(
          colorFilter: blueprintVehicleFilter,
          child: imageWidget,
        );
      }
      if (isCutoutActive) {
        imageWidget = Padding(
          padding: EdgeInsets.all(size * 0.08),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: size * 0.06,
                  offset: Offset(0, size * 0.04),
                ),
              ],
            ),
            child: imageWidget,
          ),
        );
      }

      content = interactive
          ? InteractiveViewer(
              transformationController: _transformController,
              minScale: 0.8,
              maxScale: 2.5,
              boundaryMargin: const EdgeInsets.all(48),
              onInteractionEnd: (_) {
                final scale = _transformController.value.getMaxScaleOnAxis();
                if (mounted) setState(() => _zoom = scale.clamp(0.8, 2.5));
              },
              child: imageWidget,
            )
          : imageWidget;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: _backdrop.gradient,
        borderRadius: radius,
        border: Border.all(color: context.surfaces.border),
      ),
      child: ClipRRect(borderRadius: radius, child: content),
    );
  }

  Widget _buildStyleCard(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.t('表現スタイル', 'Style'),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: s.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  _cutoutSupported
                      ? l10n.t('端末内で処理', 'On-device processing')
                      : l10n.t('フレーム合成モード', 'Studio frame mode'),
                  style: TextStyle(fontSize: 11, color: s.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < VehicleIconStyle.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _StyleTile(
                      style: VehicleIconStyle.values[i],
                      selected: _style == VehicleIconStyle.values[i],
                      recommended:
                          VehicleIconStyle.values[i] == VehicleIconStyle.cutout,
                      thumbnail: _buildIconCanvas(
                        size: 56,
                        shape: VehicleIconShape.roundedSquare,
                        overrideStyle: VehicleIconStyle.values[i],
                      ),
                      onTap: () => _selectStyle(VehicleIconStyle.values[i]),
                    ),
                  ),
                ],
              ],
            ),
            if (!_cutoutSupported && _style == VehicleIconStyle.cutout) ...[
              const SizedBox(height: 10),
              Text(
                l10n.t(
                  '※ 自動背景切り抜きは iOS 17 以降の端末で利用できます。未対応環境ではスタジオフレーム合成として保存されます。',
                  'Automatic background cutout requires iOS 17+. On unsupported devices, a studio frame is applied.',
                ),
                style: TextStyle(fontSize: 11, color: s.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildShapeAndBackdropCard(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.t('形状', 'Shape'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: s.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            AppSegmentedControl<VehicleIconShape>(
              segments: [
                for (final shape in VehicleIconShape.values)
                  (shape, l10n.vehicleIconShapeLabel(shape)),
              ],
              selected: _shape,
              onSelected: (v) => setState(() => _shape = v),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.t('背景カラー', 'Backdrop Color'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: s.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final preset in VehicleIconBackdrop.presets)
                  GestureDetector(
                    onTap: () => setState(() => _backdrop = preset),
                    child: Container(
                      width: 38,
                      height: 38,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _backdrop.id == preset.id
                              ? s.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: preset.swatchColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: s.border),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveUsageCard(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.t('アプリ内での見え方', 'In-App Preview'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: s.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _PreviewBox(
                    label: l10n.t('切替ピル', 'Switcher'),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(4, 3, 6, 3),
                      decoration: BoxDecoration(
                        color: s.card,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: s.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildIconCanvas(
                            size: 20,
                            shape: VehicleIconShape.circle,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _vehicleName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PreviewBox(
                    label: l10n.t('ホーム', 'Home'),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildIconCanvas(size: 32, shape: _shape),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'ODO',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  color: s.textSecondary,
                                ),
                              ),
                              Text(
                                Fmt.distanceValue(_odometerKm),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ).tabular,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PreviewBox(
                    label: l10n.t('車両一覧', 'Garage'),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildIconCanvas(size: 30, shape: _shape),
                        const SizedBox(height: 3),
                        Text(
                          Fmt.distance(_odometerKm, isEn: l10n.isEnglish),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ).tabular,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StyleTile extends StatelessWidget {
  const _StyleTile({
    required this.style,
    required this.selected,
    required this.recommended,
    required this.thumbnail,
    required this.onTap,
  });

  final VehicleIconStyle style;
  final bool selected;
  final bool recommended;
  final Widget thumbnail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: selected ? s.primarySoft.withValues(alpha: 0.5) : s.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? s.primary : s.border,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Column(
              children: [
                thumbnail,
                const SizedBox(height: 6),
                Text(
                  context.l10n.vehicleIconStyleLabel(style),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? s.primary : s.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (recommended)
            Positioned(
              top: -7,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: s.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.l10n.t('おすすめ', 'Best'),
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          if (selected)
            Positioned(
              top: 6,
              right: 6,
              child: Icon(Icons.check_circle, size: 16, color: s.primary),
            ),
        ],
      ),
    );
  }
}

class _PreviewBox extends StatelessWidget {
  const _PreviewBox({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Container(
      height: 76,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: s.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: s.border),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 9.5, color: s.textSecondary),
          ),
          Expanded(child: Center(child: child)),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.7;
    const step = 20.0;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.color != color;
}
