import 'package:flutter/material.dart';

// ============================================================
// ゴミ種別
// ============================================================
enum GarbageType {
  burnable,    // 燃やせるごみ
  nonBurnable, // 燃やせないごみ
  recyclable,  // 資源ゴミ（缶・びん）
  petBottle,   // ペットボトル
  plastic,     // プラスチック製容器包装
  metal,       // 金属類
  otherResource, // その他資源（蛍光管・乾電池等）
  clothPaper,  // 古布・古紙
}

extension GarbageTypeExtension on GarbageType {
  String get label {
    switch (this) {
      case GarbageType.burnable:       return '燃やせるごみ';
      case GarbageType.nonBurnable:    return '燃やせないごみ';
      case GarbageType.recyclable:     return '缶・びん';
      case GarbageType.petBottle:      return 'ペットボトル';
      case GarbageType.plastic:        return 'プラスチック';
      case GarbageType.metal:          return '金属類';
      case GarbageType.otherResource:  return 'その他資源';
      case GarbageType.clothPaper:     return '古布・古紙';
    }
  }

  Color get color {
    switch (this) {
      case GarbageType.burnable:       return const Color(0xFFE53935);
      case GarbageType.nonBurnable:    return const Color(0xFF1E88E5);
      case GarbageType.recyclable:     return const Color(0xFFF9A825);
      case GarbageType.petBottle:      return const Color(0xFF8E24AA);
      case GarbageType.plastic:        return const Color(0xFF43A047);
      case GarbageType.metal:          return const Color(0xFF757575);
      case GarbageType.otherResource:  return const Color(0xFFFF7043);
      case GarbageType.clothPaper:     return const Color(0xFFEC407A);
    }
  }

  String get emoji {
    switch (this) {
      case GarbageType.burnable:       return '🔥';
      case GarbageType.nonBurnable:    return '🗑️';
      case GarbageType.recyclable:     return '🥫';
      case GarbageType.petBottle:      return '🍶';
      case GarbageType.plastic:        return '♻️';
      case GarbageType.metal:          return '🔩';
      case GarbageType.otherResource:  return '💡';
      case GarbageType.clothPaper:     return '📰';
    }
  }
}

// ============================================================
// スケジュールエントリ（曜日ベース）
// weekday: 1=月, 2=火, 3=水, 4=木, 5=金, 6=土, 7=日
// weekOfMonth: null=毎週, 1=第1週, 2=第2週, etc.
// excludeWeek5: 第5週を除く
// ============================================================
class GarbageScheduleEntry {
  final GarbageType type;
  final List<int> weekdays;
  final int? weekOfMonth;
  final bool excludeWeek5;

  const GarbageScheduleEntry({
    required this.type,
    required this.weekdays,
    this.weekOfMonth,
    this.excludeWeek5 = false,
  });
}

// ============================================================
// 地区データ
// ============================================================
class AreaData {
  final String id;
  final String name;
  final String subArea;
  final String description;
  final List<GarbageScheduleEntry> schedule;

  const AreaData({
    required this.id,
    required this.name,
    required this.subArea,
    required this.description,
    required this.schedule,
  });

  String get displayName => subArea.isEmpty ? name : '$name $subArea';
}

// ============================================================
// 宮崎市公式ゴミ収集データ（令和8年度）
// ============================================================
class MiyazakiGarbageData {
  static const List<AreaData> areas = [

    // ────────────────────────────────────────────────────────
    // 宮崎市北 Aコース（令和8年度PDF確認済）
    // 燃やせる: 月・木 / 不燃・金属: 第1水 / プラ: 毎週金
    // ペット: 第1・3火 / 缶びん: 第2・4火 / その他資源: 第3水
    // 古布・古紙: 第1〜4金（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'north_a',
      name: '宮崎市北',
      subArea: 'Aコース',
      description: '大淀川から北側／国道10号・220号から西側（住吉地域含む）',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [1, 4]),          // 毎週月・木
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [3], weekOfMonth: 1), // 第1水
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [3], weekOfMonth: 1), // 第1水
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [5]),                 // 毎週金
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [2], weekOfMonth: 1,), // 第1火
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [2], weekOfMonth: 3), // 第3火
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [2], weekOfMonth: 2), // 第2火
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [2], weekOfMonth: 4), // 第4火
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [3], weekOfMonth: 3), // 第3水
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [5], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [5], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [5], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [5], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 宮崎市北 Bコース（令和8年度PDF確認済）
    // 燃やせる: 月・木 / 不燃・金属: 第2水 / プラ: 毎週金
    // ペット: 第2・4火 / 缶びん: 第1・3火 / その他資源: 第4水
    // 古布・古紙: 第1〜4火（第5週除く） ※PDF確認：火曜
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'north_b',
      name: '宮崎市北',
      subArea: 'Bコース',
      description: '大淀川から北側／国道10号・220号から東側（住吉地域除く）',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [1, 4]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [3], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [3], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [5]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [2], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [2], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [2], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [2], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [3], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [2], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [2], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [2], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [2], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 宮崎市南 Aコース（令和8年度PDF確認済）
    // 燃やせる: 火・金 / 不燃・金属: 第3月 / プラ: 毎週水
    // ペット: 第1・3木 / 缶びん: 第2・4木 / その他資源: 第1水
    // 古布・古紙: 第1〜4月（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'south_a',
      name: '宮崎市南',
      subArea: 'Aコース',
      description: '大淀川から南側／国道269号から西側・加江田川南側（銅湯地区含む）',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [2, 5]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [1], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [1], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [3]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [4], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [4], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [3], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [1], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [1], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [1], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [1], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 宮崎市南 Bコース（令和8年度PDF確認済）
    // 燃やせる: 火・金 / 不燃・金属: 第4月 / プラ: 毎週水
    // ペット: 第2・4木 / 缶びん: 第1・3木 / その他資源: 第2水
    // 古布・古紙: 第1〜4月（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'south_b',
      name: '宮崎市南',
      subArea: 'Bコース',
      description: '大淀川から南側／国道269号から東側・加江田川北側（鏡洲地区除く）',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [2, 5]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [1], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [1], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [3]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [4], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [4], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [3], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [1], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [1], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [1], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [1], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 佐土原地区 北部（令和8年度PDF確認済）
    // 燃やせる: 月・木 / 不燃・金属: 第1火 / プラ: 毎週水
    // ペット: 第1・3金 / 缶びん: 第2・4金 / その他資源: 第3火
    // 古布・古紙: 第1〜4水（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'sadowara_north',
      name: '佐土原地区',
      subArea: '北部',
      description: '上田島全域・新城・下田島一部・上江・佐賀利・田島・天神等',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [1, 4]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [2], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [2], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [3]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [5], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [5], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [5], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [5], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [2], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 佐土原地区 南部（令和8年度PDF確認済）
    // 燃やせる: 火・金 / 不燃・金属: 第1月 / プラ: 毎週水
    // ペット: 第1・3木 / 缶びん: 第2・4木 / その他資源: 第3火
    // 古布・古紙: 第1〜4水（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'sadowara_south',
      name: '佐土原地区',
      subArea: '南部',
      description: '佐土原地区南部一帯',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [2, 5]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [1], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [1], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [3]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [4], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [4], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [2], weekOfMonth: 3), // 第3火曜（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 田野地区 1班（令和8年度PDF確認済）
    // 燃やせる: 月・木 / 不燃・金属: 第1火 / プラ: 毎週金
    // ペット: 第2・4木 / 缶びん: 第1・3水 / その他資源: 第2月
    // 古布・古紙: 第1〜4水（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'tano_1',
      name: '田野地区',
      subArea: '1班',
      description: '田野地区1班一帯',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [1, 4]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [2], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [2], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [5]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 2), // 第2・4木（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 1), // 第1・3水
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [1], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 田野地区 2班（令和8年度PDF確認済）
    // 燃やせる: 火・金 / 不燃・金属: 第2火 / プラ: 毎週木
    // ペット: 第1・3木 / 缶びん: 第2・4水 / その他資源: 第3月
    // 古布・古紙: 第1〜4水（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'tano_2',
      name: '田野地区',
      subArea: '2班',
      description: '田野地区2班一帯',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [2, 5]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [2], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [2], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [4]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 1), // 第1・3木（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [4], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 2), // 第2・4水
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [1], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 高岡地区 1班（令和8年度PDF確認済）
    // 燃やせる: 火・金 / 不燃・金属: 第1月 / プラ: 毎週木
    // ペット: 第2・4水 / 缶びん: 第1・2・4月＋第3水
    // その他資源: 第2水 / 古布・古紙: 第1〜4水（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'takaoka_1',
      name: '高岡地区',
      subArea: '1班',
      description: '東区・井上・町・中村・丸山・飯田・花見・城ヶ峰等',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [2, 5]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [1], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [1], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [4]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [3], weekOfMonth: 2), // 第2・4水（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [3], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [1], weekOfMonth: 1), // 第1・2・4月
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [1], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [1], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 3), // 第3水
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [3], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 高岡地区 2班（令和8年度PDF確認済）
    // 燃やせる: 月・木 / 不燃・金属: 第3月 / プラ: 毎週金
    // ペット: 第2・4火 / 缶びん: 第1・3火 / その他資源: 第1木
    // 古布・古紙: 第1〜4水（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'takaoka_2',
      name: '高岡地区',
      subArea: '2班',
      description: '押角・南城寺・板ヶ八重・田中・原田・上新田・下新田等',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [1, 4]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [1], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [1], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [5]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [2], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [2], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [2], weekOfMonth: 1), // 第1・3火（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [2], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [4], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 清武地区 北部（令和8年度PDF確認済）
    // 燃やせる: 木（毎週） / 不燃・金属: 第3火 / プラ: 毎週金
    // ペット: 第1・3水 / 缶びん: 第2・4水 / その他資源: 第1火
    // 古布・古紙: 第1〜4水（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'kiyotake_north',
      name: '清武地区',
      subArea: '北部',
      description: '上加納・上中野・かのう台・下中野・南加納・桜瀬・黒北・美ヶ丘団地等',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [4]),       // 毎週木（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [2], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [2], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [5]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [3], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [3], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 2), // 第2・4水（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [2], weekOfMonth: 1),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),

    // ────────────────────────────────────────────────────────
    // 清武地区 南部（令和8年度PDF確認済）
    // 燃やせる: 火・金 / 不燃・金属: 第4火 / プラ: 毎週木
    // ペット: 第2・4水 / 缶びん: 第1・3水 / その他資源: 第2火
    // 古布・古紙: 第1〜4水（第5週除く）
    // ────────────────────────────────────────────────────────
    AreaData(
      id: 'kiyotake_south',
      name: '清武地区',
      subArea: '南部',
      description: '正面・西新町・尾平・舛掛・大久保・谷ノ口・松ノ木田・岡等',
      schedule: [
        GarbageScheduleEntry(type: GarbageType.burnable,      weekdays: [2, 5]),
        GarbageScheduleEntry(type: GarbageType.nonBurnable,   weekdays: [2], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.metal,         weekdays: [2], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.plastic,       weekdays: [4]),
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [3], weekOfMonth: 2), // 第2・4水（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.petBottle,     weekdays: [3], weekOfMonth: 4),
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 1), // 第1・3水（PDF確認済）
        GarbageScheduleEntry(type: GarbageType.recyclable,    weekdays: [3], weekOfMonth: 3),
        GarbageScheduleEntry(type: GarbageType.otherResource, weekdays: [2], weekOfMonth: 2),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 1, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 2, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 3, excludeWeek5: true),
        GarbageScheduleEntry(type: GarbageType.clothPaper,    weekdays: [3], weekOfMonth: 4, excludeWeek5: true),
      ],
    ),
  ];

  // ----------------------------------------------------------
  // 指定日のゴミ種別を返す
  // ----------------------------------------------------------
  static List<GarbageType> getGarbageTypesForDate(AreaData area, DateTime date) {
    final weekday = date.weekday; // 1=月〜7=日
    final weekOfMonth = _getWeekOfMonth(date);
    final result = <GarbageType>{};

    for (final entry in area.schedule) {
      if (!entry.weekdays.contains(weekday)) continue;
      if (entry.weekOfMonth != null && entry.weekOfMonth != weekOfMonth) continue;
      result.add(entry.type);
    }
    return result.toList();
  }

  // ----------------------------------------------------------
  // 「その曜日が月に何回目か」を返す
  // 例: 月の1日目の火曜 → 1, 8日目の火曜 → 2, 15日目の火曜 → 3
  // ポイント: 暦上の「週番号」ではなく、同一曜日の出現回数で判定
  //   → (day - 1) ~/ 7 + 1 で確実に計算できる
  // ----------------------------------------------------------
  static int _getWeekOfMonth(DateTime date) {
    return (date.day - 1) ~/ 7 + 1;
  }

  // ----------------------------------------------------------
  // 地区名一覧（ユニーク）
  // ----------------------------------------------------------
  static List<String> get areaNames {
    final names = areas.map((a) => a.name).toSet().toList();
    names.sort();
    return names;
  }

  // ----------------------------------------------------------
  // 地区名でフィルタ
  // ----------------------------------------------------------
  static List<AreaData> getByAreaName(String name) {
    return areas.where((a) => a.name == name).toList();
  }

  // ----------------------------------------------------------
  // スケジュールサマリー文字列（設定画面表示用）
  // ----------------------------------------------------------
  static String getScheduleSummary(AreaData area) {
    final weekdayNames = ['', '月', '火', '水', '木', '金', '土', '日'];
    final lines = <String>[];

    final grouped = <GarbageType, List<GarbageScheduleEntry>>{};
    for (final e in area.schedule) {
      grouped.putIfAbsent(e.type, () => []).add(e);
    }

    grouped.forEach((type, entries) {
      // 毎週パターン
      final weekly = entries.where((e) => e.weekOfMonth == null).toList();
      if (weekly.isNotEmpty) {
        final days = weekly.expand((e) => e.weekdays).toSet().toList()..sort();
        final dayStr = days.map((d) => weekdayNames[d]).join('・');
        lines.add('${type.emoji}${type.label}：毎週$dayStr');
      } else {
        // 第N週パターンをまとめる
        final byWeek = <int, Set<int>>{};
        for (final e in entries) {
          if (e.weekOfMonth != null) {
            byWeek.putIfAbsent(e.weekOfMonth!, () => {}).addAll(e.weekdays);
          }
        }
        if (byWeek.isNotEmpty) {
          final weeks = byWeek.keys.toList()..sort();
          final weekStr = weeks.map((w) {
            final days = byWeek[w]!.toList()..sort();
            return '第$w${days.map((d) => weekdayNames[d]).join('・')}';
          }).join('、');
          lines.add('${type.emoji}${type.label}：$weekStr');
        }
      }
    });

    return lines.join('\n');
  }
}
