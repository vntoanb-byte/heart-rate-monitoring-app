import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../app_theme.dart';
import '../models/health_data.dart';

// Ho Chi Minh City default fallback
const _kDefaultLat = 10.762622;
const _kDefaultLng = 106.660172;

class MapWidget extends StatefulWidget {
  final HealthData? data;
  const MapWidget({super.key, this.data});

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  final MapController _mapController = MapController();

  @override
  void didUpdateWidget(covariant MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final d = widget.data;
    if (d != null && d.hasLocation) {
      if (oldWidget.data?.lat != d.lat || oldWidget.data?.lng != d.lng) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(LatLng(d.lat, d.lng), 16.0);
        });
      }
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final lat  = (data != null && data.hasLocation) ? data.lat : _kDefaultLat;
    final lng  = (data != null && data.hasLocation) ? data.lng : _kDefaultLng;
    final pos  = LatLng(lat, lng);

    return Container(
      decoration: cardDecoration(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const Icon(Icons.location_on_rounded,
                    color: AppColors.accent, size: 18),
                const SizedBox(width: 8),
                const Text('VỊ TRÍ THỰC TẾ', style: AppText.label),
              ]),
              if (data != null && data.indoor != 'Unknown')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color:        AppColors.accentGlow,
                    borderRadius: BorderRadius.circular(20),
                    border:       Border.all(color: AppColors.accent.withOpacity(0.4)),
                  ),
                  child: Text(
                    '${data.zone} · ${data.indoor}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Map ──
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 230,
              child: FlutterMap(
                mapController: _mapController,
                options:       MapOptions(
                  initialCenter: pos,
                  initialZoom:   16.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.health_monitoring_app',
                  ),
                  MarkerLayer(markers: [
                    Marker(
                      point:  pos,
                      width:  44,
                      height: 44,
                      child: _MarkerIcon(
                          fall: data?.fallDetected ?? false,
                          hasData: data?.hasLocation ?? false),
                    ),
                  ]),
                ],
              ),
            ),
          ),

          // ── GPS coords ──
          if (data != null && data.hasLocation) ...[
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.my_location, color: AppColors.textMuted, size: 13),
              const SizedBox(width: 6),
              Text(
                '${data.lat.toStringAsFixed(6)}, ${data.lng.toStringAsFixed(6)}',
                style: AppText.caption.copyWith(fontFamily: 'RobotoMono'),
              ),
            ]),
          ] else ...[
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.gps_not_fixed, color: AppColors.textMuted, size: 13),
              const SizedBox(width: 6),
              const Text('Chưa có dữ liệu GPS', style: AppText.caption),
            ]),
          ],
        ],
      ),
    );
  }
}

class _MarkerIcon extends StatelessWidget {
  final bool fall, hasData;
  const _MarkerIcon({required this.fall, required this.hasData});

  @override
  Widget build(BuildContext context) {
    final color = fall ? AppColors.danger : AppColors.accent;
    return Container(
      decoration: BoxDecoration(
        shape:     BoxShape.circle,
        color:     color.withOpacity(0.2),
        border:    Border.all(color: color, width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)],
      ),
      child: Icon(
        fall ? Icons.warning_rounded : Icons.person_pin_circle_rounded,
        color: color,
        size:  22,
      ),
    );
  }
}
