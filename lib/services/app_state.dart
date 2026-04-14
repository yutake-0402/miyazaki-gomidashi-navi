import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/garbage_data.dart';

class AppState extends ChangeNotifier {
  AreaData? _selectedArea;
  bool _notificationEnabled = true;
  int _notificationHour = 20; // 通知時刻(時)
  int _notificationMinute = 0;

  AreaData? get selectedArea => _selectedArea;
  bool get notificationEnabled => _notificationEnabled;
  int get notificationHour => _notificationHour;
  int get notificationMinute => _notificationMinute;

  String get notificationTimeLabel =>
      '${_notificationHour.toString().padLeft(2, '0')}:${_notificationMinute.toString().padLeft(2, '0')}';

  AppState() {
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final areaId = prefs.getString('selected_area_id');
    if (areaId != null) {
      try {
        _selectedArea = MiyazakiGarbageData.areas
            .firstWhere((a) => a.id == areaId);
      } catch (_) {
        _selectedArea = null;
      }
    }
    _notificationEnabled = prefs.getBool('notification_enabled') ?? true;
    _notificationHour   = prefs.getInt('notification_hour')    ?? 20;
    _notificationMinute = prefs.getInt('notification_minute')  ?? 0;
    notifyListeners();
  }

  Future<void> selectArea(AreaData area) async {
    _selectedArea = area;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_area_id', area.id);
    notifyListeners();
  }

  Future<void> setNotificationEnabled(bool enabled) async {
    _notificationEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_enabled', enabled);
    notifyListeners();
  }

  Future<void> setNotificationTime(int hour, int minute) async {
    _notificationHour   = hour;
    _notificationMinute = minute;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notification_hour',   hour);
    await prefs.setInt('notification_minute', minute);
    notifyListeners();
  }

  /// 指定日のゴミ種別を返す
  List<GarbageType> getGarbageForDate(DateTime date) {
    if (_selectedArea == null) return [];
    return MiyazakiGarbageData.getGarbageTypesForDate(_selectedArea!, date);
  }

  /// 明日のゴミ種別
  List<GarbageType> get tomorrowGarbage {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return getGarbageForDate(tomorrow);
  }

  /// 今日のゴミ種別
  List<GarbageType> get todayGarbage {
    return getGarbageForDate(DateTime.now());
  }
}
