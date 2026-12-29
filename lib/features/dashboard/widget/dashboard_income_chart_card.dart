import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_data_helper.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_hero_cards.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class DashboardIncomeChartCard extends StatefulWidget {
  final List<ChartPoint> chart30;
  final List<ChartPoint> chart90;
  final double income30;
  final double income90;
  final double netProfit;
  final double totalExpense;

  const DashboardIncomeChartCard({
    super.key,
    required this.chart30,
    required this.chart90,
    required this.income30,
    required this.income90,
    required this.netProfit,
    required this.totalExpense,
  });

  @override
  State<DashboardIncomeChartCard> createState() =>
      _DashboardIncomeChartCardState();
}

class _DashboardIncomeChartCardState extends State<DashboardIncomeChartCard> {
  bool _show90Days = false;

  @override
  Widget build(BuildContext context) {
    final points = _show90Days ? widget.chart90 : widget.chart30;
    final total = _show90Days ? widget.income90 : widget.income30;

    return DashboardCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Income growth', 'আয়ের প্রবৃদ্ধি'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.c6B7280,
                      ),
                    ),
                    UIHelper.verticalSpace(2.h),
                    Wrap(
                      spacing: 8.w,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '+${formatCurrency(total)}',
                          style: GoogleFonts.hindSiliguri(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.c0F172A,
                            height: 1.15,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cECFDF5,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            _show90Days
                                ? tr('Last 90 days', 'গত ৯০ দিন')
                                : tr('Last 30 days', 'গত ৩০ দিন'),
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.c0F766E,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppColors.cF3F4F6,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _RangeToggleChip(
                      label: '30D',
                      selected: !_show90Days,
                      onTap: () => setState(() => _show90Days = false),
                    ),
                    _RangeToggleChip(
                      label: '90D',
                      selected: _show90Days,
                      onTap: () => setState(() => _show90Days = true),
                    ),
                  ],
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          SizedBox(
            height: 155.h,
            width: double.infinity,
            child: CustomPaint(
              painter: _IncomeSplinePainter(points: points),
            ),
          ),
          UIHelper.verticalSpace(10.h),
          Divider(color: const Color(0xFFEDF1F4), height: 1.h),
          UIHelper.verticalSpace(10.h),
          Row(
            children: [
              Text(
                '${tr('Net Profit', 'হাতে থাকলো')}: ',
                style: GoogleFonts.hindSiliguri(
                  fontSize: 11.5.sp,
                  color: AppColors.c6B7280,
                ),
              ),
              Text(
                formatCurrency(widget.netProfit),
                style: GoogleFonts.hindSiliguri(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.c0F172A,
                ),
              ),
              const Spacer(),
              Text(
                '${tr('Expense', 'খরচ')}: ',
                style: GoogleFonts.hindSiliguri(
                  fontSize: 11.5.sp,
                  color: AppColors.c6B7280,
                ),
              ),
              Text(
                formatCurrency(widget.totalExpense),
                style: GoogleFonts.hindSiliguri(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cDC2626,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RangeToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangeToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.c0B1220 : Colors.transparent,
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Text(
          label,
          style: GoogleFonts.hindSiliguri(
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.cFFFFFF : AppColors.c6B7280,
          ),
        ),
      ),
    );
  }
}

class _IncomeSplinePainter extends CustomPainter {
  final List<ChartPoint> points;

  _IncomeSplinePainter({required this.points});

  String _formatAxis(double v) {
    if (v >= 1000) {
      final k = v / 1000;
      return k == k.roundToDouble()
          ? '৳${k.toInt()}k'
          : '৳${k.toStringAsFixed(1)}k';
    }
    return '৳${v.round()}';
  }

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 38.0;
    const bottomPad = 20.0;
    const topPad = 8.0;
    const rightPad = 6.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final rawMax = points.isEmpty
        ? 0.0
        : points.map((p) => p.amount).reduce(math.max);
    final maxVal = rawMax <= 0 ? 1000.0 : (rawMax * 1.2);
    const gridSteps = 4;

    final gridPaint = Paint()
      ..color = const Color(0xFFEBF0F3)
      ..strokeWidth = 1;

    final labelStyle = GoogleFonts.hindSiliguri(
      fontSize: 9.5,
      color: AppColors.c94A3B8,
      fontWeight: FontWeight.w500,
    );

    for (var i = 0; i <= gridSteps; i++) {
      final ratio = i / gridSteps;
      final y = topPad + chartHeight - (chartHeight * ratio);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartWidth, y),
        gridPaint,
      );

      final tp = TextPainter(
        text: TextSpan(text: _formatAxis(maxVal * ratio), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    if (points.isEmpty) return;

    final coords = <Offset>[];
    final count = points.length;
    for (var i = 0; i < count; i++) {
      final x = count == 1
          ? leftPad + chartWidth / 2
          : leftPad + (chartWidth * (i / (count - 1)));
      final normalized = (points[i].amount / maxVal).clamp(0.0, 1.0);
      final y = topPad + chartHeight - (chartHeight * normalized);
      coords.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 0; i < coords.length - 1; i++) {
      final p0 = coords[i];
      final p1 = coords[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(coords.last.dx, topPad + chartHeight)
      ..lineTo(coords.first.dx, topPad + chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.c0F766E.withValues(alpha: 0.22),
          AppColors.c10B981.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = AppColors.c0F766E
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // Subtle dot on last point
    canvas.drawCircle(coords.last, 3.6, Paint()..color = AppColors.c0F766E);
    canvas.drawCircle(coords.last, 2.0, Paint()..color = AppColors.cFFFFFF);

    // X-axis labels (first, middle, last)
    final indices = <int>{0, count ~/ 2, count - 1};
    for (final idx in indices) {
      final tp = TextPainter(
        text: TextSpan(text: points[idx].label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      var dx = coords[idx].dx - tp.width / 2;
      if (dx < leftPad) dx = leftPad;
      if (dx + tp.width > size.width) dx = size.width - tp.width;
      tp.paint(canvas, Offset(dx, topPad + chartHeight + 5));
    }
  }

  @override
  bool shouldRepaint(covariant _IncomeSplinePainter oldDelegate) =>
      oldDelegate.points != points;
}
