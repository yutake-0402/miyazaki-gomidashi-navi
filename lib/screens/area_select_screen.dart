import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/garbage_data.dart';
import '../services/app_state.dart';
import '../services/notification_service.dart';
import 'calendar_screen.dart';

class AreaSelectScreen extends StatefulWidget {
  const AreaSelectScreen({super.key});

  @override
  State<AreaSelectScreen> createState() => _AreaSelectScreenState();
}

class _AreaSelectScreenState extends State<AreaSelectScreen> {
  String? _selectedAreaName;

  // 地区ごとのアイコン（公式地区名に対応）
  static const Map<String, String> _areaIcons = {
    '宮崎市北': '🏙️',
    '宮崎市南': '🌆',
    '清武地区':     '🌿',
    '田野地区':     '🌾',
    '佐土原地区':   '⛩️',
    '高岡地区':     '🌄',
  };

  static const Map<String, Color> _areaColors = {
    '宮崎市北': Color(0xFFFF6B35),
    '宮崎市南': Color(0xFFE91E8C),
    '清武地区':     Color(0xFF27AE60),
    '田野地区':     Color(0xFFF39C12),
    '佐土原地区':   Color(0xFF9B59B6),
    '高岡地区':     Color(0xFF1ABC9C),
  };

  @override
  Widget build(BuildContext context) {
    final areaNames = MiyazakiGarbageData.areaNames;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildTodayBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'お住まいの地区を選んでください',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  ...areaNames.map((name) => _buildAreaCard(name)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFFB347)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('🗑️', style: TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '宮崎ゴミ出しナビ',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Trash Alert',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const Spacer(),
          const Text('🔔', style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }

  Widget _buildTodayBanner() {
    final state = context.watch<AppState>();
    final today = state.todayGarbage;
    final tomorrow = state.tomorrowGarbage;

    if (state.selectedArea == null) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('👆', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'まずは地区を選んでゴミ出し情報を確認しましょう！',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📍', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text(
                state.selectedArea!.displayName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6B35),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDayRow('今日', today, Colors.orange),
          const SizedBox(height: 6),
          _buildDayRow('明日', tomorrow, Colors.blue),
        ],
      ),
    );
  }

  Widget _buildDayRow(String label, List<GarbageType> types, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (types.isEmpty)
          Text(
            'ゴミ出しなし',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          )
        else
          Expanded(
            child: Wrap(
              spacing: 4,
              children: types
                  .map((t) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: t.color,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${t.emoji} ${t.label}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ))
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildAreaCard(String areaName) {
    final subAreas =
        MiyazakiGarbageData.getByAreaName(areaName);
    final icon = _areaIcons[areaName] ?? '📍';
    final color = _areaColors[areaName] ?? Colors.orange;
    final isExpanded = _selectedAreaName == areaName;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isExpanded
            ? Border.all(color: color, width: 2)
            : Border.all(color: Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                _selectedAreaName = isExpanded ? null : areaName;
              });
            },
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(icon,
                          style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      areaName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${subAreas.length}コース',
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(
                height: 1,
                color: color.withValues(alpha: 0.3),
                indent: 16,
                endIndent: 16),
            ...subAreas.map((area) => _buildSubAreaTile(area, color)),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }

  Widget _buildSubAreaTile(AreaData area, Color color) {
    final state = context.read<AppState>();
    final isSelected = state.selectedArea?.id == area.id;

    return InkWell(
      onTap: () async {
        await state.selectArea(area);
        await NotificationService()
            .scheduleNextDayNotification(state);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${area.displayName} を設定しました！'),
              backgroundColor: color,
              duration: const Duration(seconds: 2),
            ),
          );
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const CalendarScreen(),
            ),
          );
        }
      },
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        color: isSelected
            ? color.withValues(alpha: 0.08)
            : Colors.transparent,
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? color : Colors.grey[400],
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                area.subArea.isEmpty ? area.name : area.subArea,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isSelected ? color : Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '設定中',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
