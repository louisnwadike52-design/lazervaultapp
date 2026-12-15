import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lazervault/src/generated/ticketing.pb.dart' as tk;

import 'ticket_money.dart';
import 'ticketing_theme.dart';

/// THE ORGANISER'S STATISTICS, as diagrams rather than a column of numbers.
///
/// Headline counts (sold / issued / admitted), a donut of where the collected
/// money went — the organiser's net against the platform's commission, with the
/// gross in the middle — and, when the event has a capacity, how far sales have
/// filled it. Every figure comes from the GetEventEarnings the screen already
/// loaded, so this adds no call and no new failure mode.
class EventAnalyticsCard extends StatelessWidget {
  const EventAnalyticsCard({super.key, required this.e, this.capacity});
  final tk.GetEventEarningsResponse e;
  final int? capacity;

  @override
  Widget build(BuildContext context) {
    final cur = e.currency;
    final net = e.organiserNetMinor.toInt();
    final fee = e.feeCollectedMinor.toInt();
    final gross = e.grossCollectedMinor.toInt();
    final refunded = e.refundedMinor.toInt();
    final hasMoney = gross > 0 || net > 0 || fee > 0;
    final admitRate =
        e.ticketsIssued > 0 ? (e.ticketsAdmitted / e.ticketsIssued) : 0.0;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: TicketingTheme.card,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: TicketingTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistics',
              style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          SizedBox(height: 14.h),
          Row(
            children: [
              _StatTile(label: 'Sold', value: '${e.ticketsSold}'),
              SizedBox(width: 10.w),
              _StatTile(label: 'Issued', value: '${e.ticketsIssued}'),
              SizedBox(width: 10.w),
              _StatTile(
                  label: 'Admitted',
                  value: '${e.ticketsAdmitted}',
                  sub: e.ticketsIssued > 0
                      ? '${(admitRate * 100).round()}%'
                      : null),
            ],
          ),
          if (hasMoney) ...[
            SizedBox(height: 18.h),
            SizedBox(
              height: 148.h,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 46.r,
                      startDegreeOffset: -90,
                      sections: [
                        if (net > 0)
                          PieChartSectionData(
                            value: net.toDouble(),
                            color: TicketingTheme.ticket,
                            radius: 22.r,
                            showTitle: false,
                          ),
                        if (fee > 0)
                          PieChartSectionData(
                            value: fee.toDouble(),
                            color: TicketingTheme.warning,
                            radius: 22.r,
                            showTitle: false,
                          ),
                        // A FULL CIRCLE EVEN WHEN NOTHING IS BOOKED YET, so the
                        // donut is a ring rather than an empty box before the
                        // first sale.
                        if (net <= 0 && fee <= 0)
                          PieChartSectionData(
                            value: 1,
                            color: TicketingTheme.border,
                            radius: 22.r,
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Collected',
                          style: GoogleFonts.inter(
                              fontSize: 11.sp,
                              color: TicketingTheme.textMuted)),
                      SizedBox(height: 2.h),
                      Text(ticketMoney(gross, cur),
                          style: GoogleFonts.inter(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            _Legend(
                color: TicketingTheme.ticket,
                label: 'Your earnings',
                value: ticketMoney(net, cur)),
            SizedBox(height: 8.h),
            _Legend(
                color: TicketingTheme.warning,
                label: 'Platform commission',
                value: ticketMoney(fee, cur)),
            if (refunded > 0) ...[
              SizedBox(height: 8.h),
              _Legend(
                  color: TicketingTheme.error,
                  label: 'Refunded to buyers',
                  value: ticketMoney(refunded, cur)),
            ],
          ],
          if (capacity != null && capacity! > 0) ...[
            SizedBox(height: 18.h),
            _CapacityBar(sold: e.ticketsSold, capacity: capacity!),
          ],
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, this.sub});
  final String label;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: TicketingTheme.border.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            SizedBox(height: 2.h),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 11.sp, color: TicketingTheme.textSecondary)),
            if (sub != null)
              Text(sub!,
                  style: GoogleFonts.inter(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: TicketingTheme.success)),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(
      {required this.color, required this.label, required this.value});
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10.w,
          height: 10.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(label,
              style: GoogleFonts.inter(
                  fontSize: 12.sp, color: TicketingTheme.textSecondary)),
        ),
        Text(value,
            style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      ],
    );
  }
}

class _CapacityBar extends StatelessWidget {
  const _CapacityBar({required this.sold, required this.capacity});
  final int sold;
  final int capacity;

  @override
  Widget build(BuildContext context) {
    final frac = (sold / capacity).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Capacity filled',
                style: GoogleFonts.inter(
                    fontSize: 12.sp, color: TicketingTheme.textSecondary)),
            const Spacer(),
            Text('$sold of $capacity  ·  ${(frac * 100).round()}%',
                style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ],
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: frac,
            minHeight: 6.h,
            backgroundColor: TicketingTheme.border,
            valueColor:
                const AlwaysStoppedAnimation<Color>(TicketingTheme.ticket),
          ),
        ),
      ],
    );
  }
}
