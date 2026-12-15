import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class PpgWaveformCard extends StatefulWidget {
  final int heartRateBpm;
  final bool isConnected;
  final bool motionSteady;
  final String sensorModel;

  const PpgWaveformCard({
    super.key,
    required this.heartRateBpm,
    this.isConnected = true,
    this.motionSteady = true,
    this.sensorModel = 'MAX30102 • 50 Hz Live Stream',
  });

  @override
  State<PpgWaveformCard> createState() => _PpgWaveformCardState();
}

class _PpgWaveformCardState extends State<PpgWaveformCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _controller.stop();
      } else {
        _controller.repeat();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeStream = widget.isConnected && !_isPaused;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF072521),
            Color(0xFF0B3630),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTealDark.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Real-Time PPG Waveform',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Photoplethysmogram (PPG) • ${widget.sensorModel}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: widget.isConnected ? _togglePause : null,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isPaused
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                        size: 15,
                        color: const Color(0xFF5EEAD4),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        !widget.isConnected
                            ? 'Standby'
                            : (_isPaused ? 'Resume' : 'Live'),
                        style: const TextStyle(
                          color: Color(0xFF5EEAD4),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Live Animated PPG Canvas
          SizedBox(
            height: 132,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _PpgWaveformPainter(
                    phase: _controller.value,
                    bpm: widget.heartRateBpm,
                    isStreaming: activeStream,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Bottom Telemetry Readout & Motion Filter Bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Live BPM Readout
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5EEAD4).withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.sensors_rounded,
                        color: Color(0xFF5EEAD4),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${widget.heartRateBpm}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'BPM',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          widget.heartRateBpm < 55
                              ? 'Bradycardia Alert • Review Dose'
                              : 'Steady • Regular Rhythm',
                          style: TextStyle(
                            color: widget.heartRateBpm < 55
                                ? const Color(0xFFFCD34D)
                                : const Color(0xFF5EEAD4),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Motion Artifact Filter & Contact Status
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5EEAD4).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                          const Color(0xFF5EEAD4).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.motionSteady
                                ? Icons.check_rounded
                                : Icons.warning_amber_rounded,
                            size: 14,
                            color: const Color(0xFF5EEAD4),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.motionSteady
                                ? 'Motion Filter: Hand Steady • MPU6050'
                                : 'Motion Artifact Detected',
                            style: const TextStyle(
                              color: Color(0xFFCCFBF1),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.isConnected
                          ? 'Finger Detected • Sensor Contact 100%'
                          : 'Sensor Idle • Place Finger on Optical Probe',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PpgWaveformPainter extends CustomPainter {
  final double phase;
  final int bpm;
  final bool isStreaming;

  const _PpgWaveformPainter({
    required this.phase,
    required this.bpm,
    required this.isStreaming,
  });

  /// Generates arterial PPG pulse morphology:
  /// sharp systolic upstroke -> systolic peak -> dicrotic notch -> diastolic wave
  double _ppgSample(double cyclePosition) {
    final t = cyclePosition - cyclePosition.floor(); // normalized [0, 1)

    // Primary systolic peak around t = 0.18
    final systolic = math.exp(-math.pow((t - 0.18) / 0.065, 2)) * 1.0;
    // Pre-systolic baseline dip
    final preDip = -math.exp(-math.pow((t - 0.08) / 0.04, 2)) * 0.22;
    // Dicrotic notch indentation around t = 0.34
    final notch = -math.exp(-math.pow((t - 0.34) / 0.035, 2)) * 0.18;
    // Secondary diastolic reflection wave around t = 0.44
    final diastolic = math.exp(-math.pow((t - 0.44) / 0.09, 2)) * 0.36;

    return systolic + preDip + notch + diastolic - 0.25;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle Clinical Grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;

    const horizontalDivisions = 4;
    for (int i = 1; i < horizontalDivisions; i++) {
      final y = size.height * (i / horizontalDivisions);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const verticalSpacing = 36.0;
    for (double x = verticalSpacing; x < size.width; x += verticalSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // 2. Build PPG Waveform Path
    final path = Path();
    final baselineY = size.height * 0.64;
    final amplitude = isStreaming ? size.height * 0.46 : size.height * 0.04;
    final cyclesVisible = (bpm / 16.0).clamp(3.2, 6.5);
    final phaseShift = isStreaming ? phase * 2.0 : 0.0;

    Offset? lastPoint;
    const step = 2.0;

    for (double x = 0; x <= size.width; x += step) {
      final normalizedX = x / size.width;
      final sample = _ppgSample(normalizedX * cyclesVisible - phaseShift);
      final y = (baselineY - sample * amplitude)
          .clamp(8.0, size.height - 8.0);

      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      lastPoint = Offset(x, y);
    }

    // 3. Soft Phosphor Glow + Crisp Primary Trace
    final glowPaint = Paint()
      ..color = const Color(0xFF2DD4BF).withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final tracePaint = Paint()
      ..color = const Color(0xFF5EEAD4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, tracePaint);

    // 4. Active Phosphor Pulse Dot at Leading Edge
    if (lastPoint != null && isStreaming) {
      canvas.drawCircle(
        lastPoint,
        5.5,
        Paint()..color = const Color(0xFF5EEAD4).withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        lastPoint,
        3.0,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PpgWaveformPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.bpm != bpm ||
        oldDelegate.isStreaming != isStreaming;
  }
}