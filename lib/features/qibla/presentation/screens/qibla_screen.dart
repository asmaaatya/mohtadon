import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/location_service.dart';
import 'package:sensors_plus/sensors_plus.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<MagnetometerEvent>? _magSub;

  final List<double> _gravity = [0, 0, 0];
  final List<double> _geomagnetic = [0, 0, 0];
  bool _hasAccel = false;
  bool _hasMag = false;
  bool _sensorError = false;

  double _azimuth = 0;
  double _qiblaAngle = 0;
  double _distanceKm = 0;
  bool _loadingLocation = true;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLocationAndCalculate());
    _startSensors();
  }

  @override
  void dispose() {
    unawaited(_accelSub?.cancel());
    unawaited(_magSub?.cancel());
    super.dispose();
  }

  Future<void> _loadLocationAndCalculate() async {
    setState(() => _loadingLocation = true);
    final coords = await LocationService.getCoordinatesOrDefault();
    final bearing = _calculateQiblaBearing(coords.latitude, coords.longitude);
    final dist = _calculateDistanceKm(coords.latitude, coords.longitude);
    if (!mounted) return;
    setState(() {
      _qiblaAngle = bearing;
      _distanceKm = dist;
      _loadingLocation = false;
    });
  }

  double _calculateQiblaBearing(double userLat, double userLng) {
    final lat1 = _degToRad(userLat);
    final lon1 = _degToRad(userLng);
    final lat2 = _degToRad(AppConstants.kaabaLatitude);
    final lon2 = _degToRad(AppConstants.kaabaLongitude);
    final deltaLon = lon2 - lon1;

    final y = math.sin(deltaLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(deltaLon);
    final deg = _radToDeg(math.atan2(y, x));
    return (deg + 360) % 360;
  }

  double _calculateDistanceKm(double userLat, double userLng) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(AppConstants.kaabaLatitude - userLat);
    final dLon = _degToRad(AppConstants.kaabaLongitude - userLng);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(userLat)) *
            math.cos(_degToRad(AppConstants.kaabaLatitude)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  void _startSensors() {
    const alpha = 0.85;
    _accelSub = accelerometerEventStream().listen(
      (event) {
        _gravity[0] = alpha * _gravity[0] + (1 - alpha) * event.x;
        _gravity[1] = alpha * _gravity[1] + (1 - alpha) * event.y;
        _gravity[2] = alpha * _gravity[2] + (1 - alpha) * event.z;
        _hasAccel = true;
        _updateAzimuth();
      },
      onError: (_) {
        if (mounted) setState(() => _sensorError = true);
      },
    );

    _magSub = magnetometerEventStream().listen(
      (event) {
        _geomagnetic[0] = alpha * _geomagnetic[0] + (1 - alpha) * event.x;
        _geomagnetic[1] = alpha * _geomagnetic[1] + (1 - alpha) * event.y;
        _geomagnetic[2] = alpha * _geomagnetic[2] + (1 - alpha) * event.z;
        _hasMag = true;
        _updateAzimuth();
      },
      onError: (_) {
        if (mounted) setState(() => _sensorError = true);
      },
    );
  }

  void _updateAzimuth() {
    if (!_hasAccel || !_hasMag) return;

    final ax = _gravity[0];
    final ay = _gravity[1];
    final az = _gravity[2];
    final ex = _geomagnetic[0];
    final ey = _geomagnetic[1];
    final ez = _geomagnetic[2];

    // Cross product H = E x A (East vector)
    var hx = ey * az - ez * ay;
    var hy = ez * ax - ex * az;
    var hz = ex * ay - ey * ax;
    final normH = math.sqrt(hx * hx + hy * hy + hz * hz);
    if (normH < 0.1) return;
    hx /= normH;
    hy /= normH;
    hz /= normH;

    final normA = math.sqrt(ax * ax + ay * ay + az * az);
    if (normA < 0.1) return;
    final invA = 1.0 / normA;
    final nAx = ax * invA;
    final nAz = az * invA;

    // M = A x H (Magnetic North vector) — we only need the Y component for azimuth
    final my = nAz * hx - nAx * hz;

    final azimuthRad = math.atan2(hy, my);
    final azimuthDeg = (_radToDeg(azimuthRad) + 360) % 360;

    if (!mounted) return;
    final diff = _angularDifference(azimuthDeg, _qiblaAngle);
    final isAligned = diff <= 5.0;
    if (isAligned && !_wasAligned) {
      unawaited(HapticFeedback.mediumImpact());
    }
    _wasAligned = isAligned;

    // Only rebuild when heading moves noticeably
    if (_angularDifference(azimuthDeg, _azimuth) > 0.5) {
      setState(() => _azimuth = azimuthDeg);
    }
  }

  double _angularDifference(double a, double b) {
    final diff = ((a - b + 540) % 360) - 180;
    return diff.abs();
  }

  double _degToRad(double deg) => deg * math.pi / 180.0;
  double _radToDeg(double rad) => rad * 180.0 / math.pi;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final isAligned =
        _hasAccel &&
        _hasMag &&
        _angularDifference(_azimuth, _qiblaAngle) <= 5.0;
    final activeColor = isAligned ? Colors.green : primary;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('اتجاه القبلة'),
          actions: [
            IconButton(
              tooltip: 'تحديث الموقع',
              icon: const Icon(Icons.my_location_rounded),
              onPressed: _loadLocationAndCalculate,
            ),
          ],
        ),
        body: _loadingLocation
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: activeColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: activeColor.withOpacity(0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isAligned
                                ? Icons.check_circle_rounded
                                : Icons.explore_rounded,
                            color: activeColor,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            isAligned
                                ? 'أنت الآن في اتجاه القبلة الشريفة'
                                : 'حرّك الهاتف حتى يتطابق سهم الكعبة',
                            style: TextStyle(
                              color: activeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),

                    // Compass Dial + Qibla Arrow
                    SizedBox(
                      width: 280.w,
                      height: 280.w,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Rotating Compass Dial
                          Transform.rotate(
                            angle: -_degToRad(_azimuth),
                            child: CustomPaint(
                              size: Size(280.w, 280.w),
                              painter: _CompassDialPainter(
                                primaryColor: primary,
                                textColor:
                                    Theme.of(
                                      context,
                                    ).textTheme.bodyLarge?.color ??
                                    Colors.black87,
                              ),
                            ),
                          ),
                          // Rotating Qibla Pointer
                          Transform.rotate(
                            angle: _degToRad(_qiblaAngle - _azimuth),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.navigation_rounded,
                                  color: activeColor,
                                  size: 46.sp,
                                ),
                                Container(
                                  width: 4.w,
                                  height: 70.h,
                                  decoration: BoxDecoration(
                                    color: activeColor,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                                SizedBox(height: 78.h),
                              ],
                            ),
                          ),
                          // Center Kaaba Badge
                          Container(
                            width: 48.w,
                            height: 48.w,
                            decoration: BoxDecoration(
                              color: activeColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: activeColor.withOpacity(0.4),
                                  blurRadius: 12.r,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.mosque_rounded,
                              color: Colors.white,
                              size: 24.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),

                    // Angle & Distance Info Cards
                    Row(
                      children: [
                        Expanded(
                          child: _InfoTile(
                            label: 'زاوية القبلة',
                            value: '${_qiblaAngle.toStringAsFixed(1)}°',
                            icon: Icons.compass_calibration_rounded,
                            color: primary,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _InfoTile(
                            label: 'المسافة لمكة',
                            value: '${_distanceKm.toStringAsFixed(0)} كم',
                            icon: Icons.place_rounded,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                    if (_sensorError || (!_hasAccel && !_hasMag)) ...[
                      SizedBox(height: 16.h),
                      Text(
                        'ملاحظة: يتطلب التوجيه المباشر وجود مستشعر البوصلة المغناطيسية على الجهاز (يمكنك استخدام زاوية القبلة أعلاه).',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassDialPainter extends CustomPainter {
  const _CompassDialPainter({
    required this.primaryColor,
    required this.textColor,
  });

  final Color primaryColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    final circlePaint = Paint()
      ..color = primaryColor.withOpacity(0.08)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, circlePaint);

    final borderPaint = Paint()
      ..color = primaryColor.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(center, radius, borderPaint);

    final tickPaint = Paint()
      ..color = primaryColor.withOpacity(0.45)
      ..strokeWidth = 1.5;

    for (var i = 0; i < 72; i++) {
      final angle = i * 5 * math.pi / 180;
      final isMajor = i % 6 == 0;
      final tickLen = isMajor ? 12.0 : 6.0;
      final start = Offset(
        center.dx + (radius - tickLen) * math.sin(angle),
        center.dy - (radius - tickLen) * math.cos(angle),
      );
      final end = Offset(
        center.dx + radius * math.sin(angle),
        center.dy - radius * math.cos(angle),
      );
      canvas.drawLine(start, end, tickPaint);
    }

    const directions = [
      ('ش', 0.0, true),
      ('ق', 90.0, false),
      ('ج', 180.0, false),
      ('غ', 270.0, false),
    ];

    for (final (label, deg, isNorth) in directions) {
      final rad = deg * math.pi / 180;
      final pos = Offset(
        center.dx + (radius - 28) * math.sin(rad),
        center.dy - (radius - 28) * math.cos(rad),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: isNorth ? Colors.redAccent : textColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.textColor != textColor;
}
