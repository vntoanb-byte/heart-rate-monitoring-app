import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/health_data.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import '../widgets/heart_rate_graph.dart';
import '../widgets/map_widget.dart';
import '../widgets/metric_card.dart';
import '../widgets/status_banner.dart';
import '../widgets/threshold_bar.dart';
// ── Import file patient_header mới tách vào đây ──
import '../widgets/patient_header.dart'; 

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final _firebaseService = FirebaseService();
  String _currentTime    = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    setState(() {
      _currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handleMenu(String value) async {
    switch (value) {
      case 'history':
        _showHistorySheet();
        break;
      case 'logout':
        _confirmLogout();
        break;
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceAlt,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Đăng xuất?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Bạn sẽ phải đăng nhập lại để tiếp tục.',
            style: AppText.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Provider.of<AuthService>(context, listen: false).logout();
            },
            child: const Text('Đăng xuất',
                style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showHistorySheet() {
    showModalBottomSheet(
      context:          context,
      isScrollControlled: true,
      backgroundColor:  Colors.transparent,
      builder:          (context) => _HistorySheet(service: _firebaseService),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<HealthData>(
        stream: _firebaseService.getRealtimeHealthData(),
        builder: (context, snapshot) {
          final connected = snapshot.connectionState == ConnectionState.active;
          final data      = snapshot.data;

          return CustomScrollView(
            slivers: [
              // ── App Bar ──
              SliverAppBar(
                pinned:          true,
                floating:        false,
                backgroundColor: AppColors.bg,
                title: Row(children: [
                  Container(
                    width: 8, height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: connected ? AppColors.safe : AppColors.neutral,
                      boxShadow: connected
                          ? [BoxShadow(
                              color: AppColors.safe.withOpacity(0.5),
                              blurRadius: 6)]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('HealthWatch'),
                  const SizedBox(width: 8),
                  Text(
                    connected ? 'LIVE' : 'Đang kết nối...',
                    style: TextStyle(
                      fontSize:    10,
                      fontWeight:  FontWeight.w700,
                      color:       connected ? AppColors.safe : AppColors.neutral,
                      letterSpacing: 1.2,
                    ),
                  ),
                ]),
                actions: [
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                    color: AppColors.surfaceAlt,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    onSelected: _handleMenu,
                    itemBuilder: (context) => [
                      _menuItem('history', Icons.history_rounded,    'Lịch sử nhịp tim'),
                      _menuItem('logout',  Icons.logout_rounded,     'Đăng xuất',
                          color: AppColors.danger),
                    ],
                  ),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // ── Patient + time header (Đã chuyển sang file độc lập) ──
                    PatientHeader(time: _currentTime),
                    const SizedBox(height: 20),

                    // ── Status banner ──
                    StatusBanner(status: data?.status ?? 'Đang chờ dữ liệu...'),
                    const SizedBox(height: 20),

                    // ── Metric cards ──
                    Row(children: [
                      Expanded(
                        child: MetricCard(
                          label: 'NHỊP TIM',
                          value: data?.heartRate ?? 0,
                          unit:  'BPM',
                          icon:  Icons.favorite_rounded,
                          color: _heartColor(data?.heartRate ?? 0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MetricCard(
                          label: 'SPO₂',
                          value: data?.spo2 ?? 0,
                          unit:  '%',
                          icon:  Icons.water_drop_rounded,
                          color: _spo2Color(data?.spo2 ?? 0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _FallCard(detected: data?.fallDetected ?? false),
                      ),
                    ]),

                    const SizedBox(height: 20),

                    // ── Threshold bar ──
                    const ThresholdBar(),

                    const SizedBox(height: 20),

                    // ── Map ──
                    MapWidget(data: data),

                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label,
      {Color? color}) {
    return PopupMenuItem(
      value: value,
      child: Row(children: [
        Icon(icon, color: color ?? AppColors.textSecondary, size: 20),
        const SizedBox(width: 12),
        Text(label,
            style: TextStyle(
                color: color ?? AppColors.textPrimary, fontSize: 14)),
      ]),
    );
  }

  Color _heartColor(int hr) {
    if (hr == 0)                           return AppColors.neutral;
    if (hr > 130 || hr < 40)               return AppColors.danger;
    if (hr > 110 || hr < 60)               return AppColors.warn;
    return AppColors.safe;
  }

  Color _spo2Color(int spo2) {
    if (spo2 == 0)    return AppColors.neutral;
    if (spo2 < 90)    return AppColors.danger;
    if (spo2 < 95)    return AppColors.warn;
    return AppColors.safe;
  }
}

// ─── Fall Card ───────────────────────────────────────────────────────────────

class _FallCard extends StatelessWidget {
  final bool detected;
  const _FallCard({required this.detected});

  @override
  Widget build(BuildContext context) {
    final color = detected ? AppColors.danger : AppColors.safe;
    final icon  = detected ? Icons.warning_rounded : Icons.accessibility_new_rounded;
    final label = detected ? 'Phát hiện' : 'An toàn';

    return Container(
      padding:    const EdgeInsets.all(14),
      decoration: detected ? glowDecoration(color) : cardDecoration(),
      child: Column(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.15),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 8),
        const Text('TÉ NGÃ', style: AppText.label),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w700, fontSize: 13),
            textAlign: TextAlign.center),
      ]),
    );
  }
}

// ─── History Bottom Sheet ─────────────────────────────────────────────────────

class _HistorySheet extends StatelessWidget {
  final FirebaseService service;
  const _HistorySheet({required this.service});

  @override
  Widget build(BuildContext context) {
    return Container(
      height:     MediaQuery.of(context).size.height * 0.78,
      decoration: const BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(children: [
        const SizedBox(height: 12),
        Container(width: 40, height: 4,
            decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Lịch sử nhịp tim', style: AppText.heading),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        const Divider(color: AppColors.border, height: 1),
        Expanded(
          child: StreamBuilder<List<HealthData>>(
            stream: service.getHistoryData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: AppColors.accent));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.history_toggle_off,
                        color: AppColors.textMuted, size: 48),
                    const SizedBox(height: 12),
                    const Text('Chưa có dữ liệu lịch sử', style: AppText.body),
                  ]),
                );
              }
              return Padding(
                padding: const EdgeInsets.all(16),
                child: HeartRateGraph(historyData: snapshot.data!),
              );
            },
          ),
        ),
      ],
    ),
   );
  }
}