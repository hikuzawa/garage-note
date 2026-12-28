import 'dart:convert';

import 'package:flutter/foundation.dart';

/// メーカー公式リコール検索リンク。
@immutable
class KurumaKarteRecallLink {
  const KurumaKarteRecallLink({required this.label, required this.url});

  final String label;
  final String url;

  factory KurumaKarteRecallLink.fromJson(Map<String, dynamic> json) =>
      KurumaKarteRecallLink(
        label: json['label'] as String? ?? 'メーカー公式リコール検索',
        url: json['url'] as String? ?? '',
      );
}

/// 姉妹Web「クルマ点検カルテ（kuruma-karte.pages.dev）」の1型式データ。
@immutable
class KurumaKarteEntry {
  const KurumaKarteEntry({
    required this.slug,
    required this.maker,
    required this.makerSlug,
    required this.modelName,
    required this.modelCode,
    required this.specGrade,
    required this.yearSpan,
    required this.bodyType,
    required this.powertrain,
    required this.fuelType,
    required this.wltcKmL,
    required this.wltcCityKmL,
    required this.wltcSuburbanKmL,
    required this.wltcHighwayKmL,
    required this.realKmL,
    required this.displacementCc,
    required this.curbWeightKg,
    required this.checkPriority,
    required this.summaryLine,
    required this.recallCheckAreas,
    required this.buyChecklist,
    required this.annualTaxJpy,
  });

  final String slug;
  final String maker;
  final String makerSlug;
  final String modelName;
  final String modelCode;
  final String specGrade;
  final String yearSpan;
  final String bodyType;
  final String powertrain;
  final String fuelType;
  final double wltcKmL;
  final double wltcCityKmL;
  final double wltcSuburbanKmL;
  final double wltcHighwayKmL;
  final double realKmL;
  final int displacementCc;
  final int curbWeightKg;
  final String checkPriority;
  final String summaryLine;
  final List<String> recallCheckAreas;
  final List<String> buyChecklist;
  final int annualTaxJpy;

  /// 点検チェックリストの統合項目（重複排除済み）。
  List<String> get combinedCheckItems {
    final seen = <String>{};
    return [
      for (final item in [...recallCheckAreas, ...buyChecklist])
        if (seen.add(item)) item,
    ];
  }

  String get priorityLabel => switch (checkPriority) {
    'high' => '整備記録確認: 重要',
    'medium' => '要チェックあり',
    _ => '標準点検',
  };

  factory KurumaKarteEntry.fromJson(Map<String, dynamic> json) =>
      KurumaKarteEntry(
        slug: json['slug'] as String,
        maker: json['maker'] as String,
        makerSlug: json['makerSlug'] as String,
        modelName: json['modelName'] as String,
        modelCode: json['modelCode'] as String,
        specGrade: json['specGrade'] as String? ?? '',
        yearSpan: json['yearSpan'] as String? ?? '',
        bodyType: json['bodyType'] as String? ?? '',
        powertrain: json['powertrain'] as String? ?? '',
        fuelType: json['fuelType'] as String? ?? 'regular',
        wltcKmL: (json['wltcKmL'] as num).toDouble(),
        wltcCityKmL: (json['wltcCityKmL'] as num).toDouble(),
        wltcSuburbanKmL: (json['wltcSuburbanKmL'] as num).toDouble(),
        wltcHighwayKmL: (json['wltcHighwayKmL'] as num).toDouble(),
        realKmL: (json['realKmL'] as num).toDouble(),
        displacementCc: (json['displacementCc'] as num).toInt(),
        curbWeightKg: (json['curbWeightKg'] as num).toInt(),
        checkPriority: json['checkPriority'] as String? ?? 'standard',
        summaryLine: json['summaryLine'] as String? ?? '',
        recallCheckAreas: ((json['recallCheckAreas'] as List?) ?? const [])
            .cast<String>(),
        buyChecklist: ((json['buyChecklist'] as List?) ?? const [])
            .cast<String>(),
        annualTaxJpy: (json['annualTaxJpy'] as num).toInt(),
      );
}

/// 同梱 50 型式の「クルマ点検カルテ」カタログ。
///
/// 通信なしで型式マッチ・WLTC比較・年間モデル試算を行い、
/// 詳細確認や最新リコール検索だけ外部ブラウザで公式ページを開く。
class KurumaKarteCatalog {
  const KurumaKarteCatalog({
    required this.siteOrigin,
    required this.officialMlitRecallUrl,
    required this.makerRecallUrls,
    required this.models,
  });

  final String siteOrigin;
  final String officialMlitRecallUrl;
  final Map<String, KurumaKarteRecallLink> makerRecallUrls;
  final List<KurumaKarteEntry> models;

  static const defaultSiteOrigin = 'https://kuruma-karte.pages.dev';
  static const defaultMlitUrl =
      'https://renrakuda.mlit.go.jp/renrakuda/top.html';

  factory KurumaKarteCatalog.parse(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    final rawRecall = (map['makerRecallUrls'] as Map?) ?? const {};
    final recallMap = <String, KurumaKarteRecallLink>{
      for (final entry in rawRecall.entries)
        entry.key as String: KurumaKarteRecallLink.fromJson(
          entry.value as Map<String, dynamic>,
        ),
    };
    final rawModels = (map['models'] as List?) ?? const [];
    return KurumaKarteCatalog(
      siteOrigin: map['siteOrigin'] as String? ?? defaultSiteOrigin,
      officialMlitRecallUrl:
          map['officialMlitRecallUrl'] as String? ?? defaultMlitUrl,
      makerRecallUrls: recallMap,
      models: rawModels
          .map((e) => KurumaKarteEntry.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  KurumaKarteEntry? bySlug(String? slug) {
    if (slug == null || slug.trim().isEmpty) return null;
    final target = slug.trim().toLowerCase();
    for (final m in models) {
      if (m.slug.toLowerCase() == target) return m;
    }
    return null;
  }

  /// 型式コード優先、次にメーカー＋車種名でマッチさせる。
  KurumaKarteEntry? matchVehicle({
    String? modelCode,
    String? maker,
    String? model,
  }) {
    if (modelCode != null && modelCode.trim().isNotEmpty) {
      final raw = modelCode.trim().toUpperCase();
      final parts = raw.split(RegExp(r'[-\s/]+')).where((p) => p.isNotEmpty);
      final compactRaw = _compactToken(raw);

      for (final entry in models) {
        final code = entry.modelCode.toUpperCase();
        if (raw == code || compactRaw == _compactToken(code)) return entry;
      }

      if (parts.isNotEmpty) {
        final suffix = parts.last;
        for (final entry in models) {
          final code = entry.modelCode.toUpperCase();
          if (suffix == code || suffix.endsWith(code) && code.length >= 3) {
            return entry;
          }
        }
      }

      for (final entry in models) {
        final code = _compactToken(entry.modelCode);
        if (code.length >= 3 && compactRaw.endsWith(code)) return entry;
      }
    }

    final makerSlug = _normalizeMakerSlug(maker);
    final normalizedModel = _normalizeModelName(model);
    if (makerSlug != null && normalizedModel.isNotEmpty) {
      final candidates = models.where((m) => m.makerSlug == makerSlug);
      // まず完全一致
      for (final entry in candidates) {
        if (_normalizeModelName(entry.modelName) == normalizedModel) {
          return entry;
        }
      }
      // 次に部分一致（長い車種名を優先）
      final sorted = candidates.toList()
        ..sort((a, b) => b.modelName.length.compareTo(a.modelName.length));
      for (final entry in sorted) {
        final target = _normalizeModelName(entry.modelName);
        if (target.isNotEmpty &&
            (normalizedModel.contains(target) ||
                target.contains(normalizedModel))) {
          return entry;
        }
      }
    }

    return null;
  }

  Uri carUrl(String slug) => Uri.parse('$siteOrigin/car/$slug/');
  Uri makerUrl(String makerSlug) => Uri.parse('$siteOrigin/maker/$makerSlug/');
  Uri get compareUrl => Uri.parse('$siteOrigin/compare/');
  Uri get homeUrl => Uri.parse('$siteOrigin/');
  Uri get mlitRecallUrl => Uri.parse(officialMlitRecallUrl);

  KurumaKarteRecallLink? makerRecallFor(String makerSlug) =>
      makerRecallUrls[makerSlug];

  /// kuruma-karte の `calcAnnualMaintenance`（実走行目安 × 年間10,000km）と同等の試算。
  static int estimateAnnualModelCost(
    KurumaKarteEntry entry, {
    int annualKm = 10000,
  }) {
    final fuelPrice = switch (entry.fuelType) {
      'premium' => 186,
      'diesel' => 155,
      _ => 175,
    };
    final fuelCost = entry.realKmL > 0
        ? (annualKm / entry.realKmL * fuelPrice).round()
        : 0;
    final weightTax2Year = entry.bodyType == 'kei'
        ? 6600
        : (entry.curbWeightKg / 500).ceil() * 8200;
    final annualWeightTax = (weightTax2Year / 2).round();
    return fuelCost + entry.annualTaxJpy + annualWeightTax;
  }

  static String _compactToken(String s) =>
      s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  static String _normalizeModelName(String? raw) {
    if (raw == null) return '';
    return raw
        .toUpperCase()
        .replaceAll(RegExp(r'[\s\-・/()（）]'), '')
        .replaceAll('E:HEV', '')
        .replaceAll('EPOWER', '')
        .replaceAll('ESMART', '')
        .replaceAll('PHEV', '')
        .replaceAll('HV', '')
        .replaceAll('GT-H', '')
        .replaceAll('GTH', '')
        .replaceAll('XD', '')
        .replaceAll('20S', '')
        .replaceAll('1.5L', '')
        .replaceAll('1.8', '')
        .replaceAll('2代目', '')
        .replaceAll('3代目', '')
        .replaceAll('40系', '')
        .replaceAll('60系', '')
        .replaceAll('C28', '');
  }

  static String? _normalizeMakerSlug(String? maker) {
    if (maker == null || maker.trim().isEmpty) return null;
    final s = maker.trim().toLowerCase();
    const aliases = {
      'toyota': 'toyota',
      'トヨタ': 'toyota',
      'honda': 'honda',
      'ホンダ': 'honda',
      '本田': 'honda',
      'nissan': 'nissan',
      '日産': 'nissan',
      'ニッサン': 'nissan',
      'suzuki': 'suzuki',
      'スズキ': 'suzuki',
      'daihatsu': 'daihatsu',
      'ダイハツ': 'daihatsu',
      'mazda': 'mazda',
      'マツダ': 'mazda',
      'subaru': 'subaru',
      'スバル': 'subaru',
      'mitsubishi': 'mitsubishi',
      '三菱': 'mitsubishi',
      'ミツビシ': 'mitsubishi',
    };
    for (final entry in aliases.entries) {
      if (s.contains(entry.key)) return entry.value;
    }
    return null;
  }
}
