import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/garbage_data.dart';
import 'app_state.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // ----------------------------------------------------------
  // 初期化
  // ----------------------------------------------------------
  Future<void> init() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return;
    }

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Tokyo'));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (kDebugMode) {
          debugPrint('通知タップ: payload=${response.payload}');
        }
      },
    );

    // Android 13+ の通知パーミッション要求
    await _requestPermission();

    _initialized = true;
  }

  // ----------------------------------------------------------
  // 通知パーミッション要求（Android 13+）
  // ----------------------------------------------------------
  Future<void> _requestPermission() async {
    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
    }
  }

  // ----------------------------------------------------------
  // 翌日ゴミ収集通知をスケジュール（毎日繰り返し）
  // ----------------------------------------------------------
  Future<void> scheduleNextDayNotification(AppState state) async {
    if (kIsWeb || !_initialized) return;

    // 既存の通知をすべてキャンセル
    await _plugin.cancelAll();

    if (!state.notificationEnabled || state.selectedArea == null) return;

    // 今日の通知予定時刻
    final now = DateTime.now();
    var scheduleTime = DateTime(
      now.year, now.month, now.day,
      state.notificationHour, state.notificationMinute,
    );
    // 今日の時刻が過ぎていたら翌日にシフト
    if (scheduleTime.isBefore(now)) {
      scheduleTime = scheduleTime.add(const Duration(days: 1));
    }

    // 通知当日の「翌日」のゴミを確認
    final checkDate = DateTime(
      scheduleTime.year, scheduleTime.month, scheduleTime.day + 1,
    );
    final types = MiyazakiGarbageData.getGarbageTypesForDate(
      state.selectedArea!, checkDate,
    );

    // ゴミがない日も「お休みです」通知を送る（選択的）
    final String title;
    final String body;

    if (types.isEmpty) {
      title = '🗑️ 明日のゴミ出し情報';
      body = '明日はゴミ出しはありません。ゆっくり休みましょう！';
    } else {
      final typeLabels = types.map((t) => '${t.emoji} ${t.label}').join('、');
      title = '🗑️ 明日はゴミ出しの日！';
      body = typeLabels;
    }

    // Android通知チャンネル設定（ポップアップ = Importance.max）
    const androidDetails = AndroidNotificationDetails(
      'trash_alert_channel_v2',       // チャンネルID
      'ゴミ出しアラート',               // チャンネル名
      channelDescription: '翌日のゴミ出し情報をポップアップでお知らせします',
      importance: Importance.max,      // ← ポップアップ表示に必須
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      // ポップアップ（Heads-up Notification）有効化
      fullScreenIntent: false,
      playSound: true,
      enableVibration: true,
      // 通知の見た目
      styleInformation: BigTextStyleInformation(
        '',                            // bigText は body で設定
        contentTitle: null,
        summaryText: '宮崎ゴミ出しナビ',
      ),
      // LED通知
      enableLights: true,
      ledColor: const Color(0xFFFF6B35),
      ledOnMs: 1000,
      ledOffMs: 500,
      // 通知グループ
      groupKey: 'trash_alert_group',
      setAsGroupSummary: false,
      // タイムアウト後も残す
      timeoutAfter: null,
      autoCancel: true,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    // 毎日同じ時刻に繰り返し通知をスケジュール
    await _plugin.zonedSchedule(
      0,
      title,
      body,
      tz.TZDateTime.from(scheduleTime, tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // 毎日同じ時刻
      payload: 'garbage_reminder',
    );

    if (kDebugMode) {
      debugPrint('✅ 通知スケジュール完了: $scheduleTime → $body');
    }
  }

  // ----------------------------------------------------------
  // 即時テスト通知（設定画面から確認用）
  // ----------------------------------------------------------
  Future<void> showTestNotification(AppState state) async {
    if (kIsWeb || !_initialized) return;

    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final types = state.selectedArea != null
        ? MiyazakiGarbageData.getGarbageTypesForDate(state.selectedArea!, tomorrow)
        : <GarbageType>[];

    final String body = types.isEmpty
        ? '明日のゴミ出しはありません'
        : types.map((t) => '${t.emoji} ${t.label}').join('、');

    const androidDetails = AndroidNotificationDetails(
      'trash_alert_channel_v2',
      'ゴミ出しアラート',
      channelDescription: '翌日のゴミ出し情報をポップアップでお知らせします',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
      styleInformation: BigTextStyleInformation(''),
      enableLights: true,
      ledColor: const Color(0xFFFF6B35),
      ledOnMs: 1000,
      ledOffMs: 500,
      autoCancel: true,
    );

    await _plugin.show(
      999,
      '🗑️ テスト通知',
      body,
      const NotificationDetails(android: androidDetails),
      payload: 'test',
    );
  }

  // ----------------------------------------------------------
  // 全通知キャンセル
  // ----------------------------------------------------------
  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }
}
