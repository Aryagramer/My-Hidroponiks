import 'package:material_ui/material_ui.dart';

class SensorChartCard extends StatelessWidget {
  final String label;
  final List<double> values;
  final double minY;
  final double maxY;
  final List<double> yTicks;
  final Color lineColor;
  final String Function(double) formatValue;
  final String Function(double) formatAxis;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final bool isLoading;
  final String? subtitle;

  const SensorChartCard({
    super.key,
    required this.label,
    required this.values,
    required this.minY,
    required this.maxY,
    required this.yTicks,
    required this.lineColor,
    required this.formatValue,
    required this.formatAxis,
    this.actionLabel,
    this.onActionTap,
    this.isLoading = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 18, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 155,
            width: double.infinity,
            child: CustomPaint(
              painter: _LineChartPainter(
                values: values,
                minY: minY,
                maxY: maxY,
                yTicks: yTicks,
                lineColor: lineColor,
                formatValue: formatValue,
                formatAxis: formatAxis,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 16,
                height: 6,
                decoration: BoxDecoration(
                  color: lineColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B2620),
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF607268),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              if (actionLabel != null && onActionTap != null)
                Material(
                  color: lineColor.withAlpha(22),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: isLoading ? null : onActionTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLoading)
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: lineColor,
                              ),
                            )
                          else
                            Icon(
                              Icons.refresh_rounded,
                              size: 16,
                              color: lineColor,
                            ),
                          const SizedBox(width: 6),
                          Text(
                            isLoading ? 'Mengecek...' : actionLabel!,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: lineColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final double minY;
  final double maxY;
  final List<double> yTicks;
  final Color lineColor;
  final String Function(double) formatValue;
  final String Function(double) formatAxis;

  _LineChartPainter({
    required this.values,
    required this.minY,
    required this.maxY,
    required this.yTicks,
    required this.lineColor,
    required this.formatValue,
    required this.formatAxis,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPad = 52;
    const double rightPad = 16;
    const double topPad = 18;
    const double bottomPad = 10;

    final double chartW = size.width - leftPad - rightPad;
    final double chartH = size.height - topPad - bottomPad;

    final gridPaint = Paint()
      ..color = const Color(0xFFE5ECE8)
      ..strokeWidth = 1;

    // Gambar label sumbu Y & garis horizontal
    for (final tick in yTicks) {
      final ratio = (tick - minY) / (maxY - minY);
      final y = topPad + chartH * (1 - ratio);

      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: formatAxis(tick),
          style: const TextStyle(
            color: Color(0xFF607268),
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, Offset(leftPad - tp.width - 8, y - tp.height / 2));
    }

    if (values.isEmpty) return;

    // Hitung titik koordinat
    final List<Offset> points = [];
    final stepX = values.length > 1 ? chartW / (values.length - 1) : 0.0;

    for (int i = 0; i < values.length; i++) {
      final clamped = values[i].clamp(minY, maxY);
      final ratio = (clamped - minY) / (maxY - minY);
      final x = leftPad + (stepX * i);
      final y = topPad + chartH * (1 - ratio);
      points.add(Offset(x, y));
    }

    // Area gradasi di bawah garis
    final fillPath = Path()..moveTo(points.first.dx, topPad + chartH);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath.lineTo(points.last.dx, topPad + chartH);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [lineColor.withAlpha(55), lineColor.withAlpha(12)],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));

    canvas.drawPath(fillPath, fillPaint);

    // Garis utama
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // Titik lingkaran & angka di atas tiap titik
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final isLast = i == points.length - 1;

      final labelPainter = TextPainter(
        text: TextSpan(
          text: formatValue(values[i]),
          style: TextStyle(
            color: isLast ? lineColor : const Color(0xFF1B2620),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final rawLabelX = p.dx - labelPainter.width / 2;
      final labelX = i == 0
          ? leftPad - 2
          : (i == points.length - 1
                ? (size.width - rightPad - labelPainter.width)
                : rawLabelX);
      labelPainter.paint(canvas, Offset(labelX, p.dy - 21));

      if (isLast) {
        canvas.drawCircle(p, 5.5, Paint()..color = lineColor);
      } else {
        canvas.drawCircle(p, 4.2, Paint()..color = Colors.white);
        canvas.drawCircle(
          p,
          4.2,
          Paint()
            ..color = lineColor
            ..strokeWidth = 2.2
            ..style = PaintingStyle.stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}
