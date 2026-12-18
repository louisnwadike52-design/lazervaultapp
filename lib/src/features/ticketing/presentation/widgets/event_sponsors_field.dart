import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../cubit/create_event_form_cubit.dart' show SponsorDraft;
import 'ticketing_theme.dart';

/// The sponsor tiers an organiser may pick, and how each is labelled.
///
/// THE VALUES MATCH THE SERVER'S SET EXACTLY (ticket_sponsors.go
/// `ticketSponsorTiers`). A value the server does not recognise is refused at
/// create time, so inventing one here would be a dropdown choice that can only
/// ever produce an error.
const List<({String value, String label})> sponsorTiers = [
  (value: 'title', label: 'Title sponsor'),
  (value: 'gold', label: 'Gold'),
  (value: 'silver', label: 'Silver'),
  (value: 'bronze', label: 'Bronze'),
  (value: 'partner', label: 'Partner'),
];

/// The sponsors a host credits, behind a disclosure.
///
/// A DYNAMIC LIST, unlike the fixed social-platform set beside it: the organiser
/// adds and removes rows, each a name plus a tier dropdown. Collapsed by default
/// — sponsors are the exception, not the rule — with a count on the header so
/// collapsing after adding some does not hide that anything is there.
class EventSponsorsField extends StatelessWidget {
  const EventSponsorsField({
    super.key,
    required this.sponsors,
    required this.open,
    required this.onToggle,
    required this.onAdd,
    required this.onRemove,
    required this.onTierChanged,
    required this.onChanged,
    this.enabled = true,
  });

  final List<SponsorDraft> sponsors;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;
  final void Function(int index, String tier) onTierChanged;

  /// Called on every keystroke so the parent can keep the collapsed-header count
  /// current.
  final VoidCallback onChanged;
  final bool enabled;

  int get _filled => sponsors.where((s) => s.name.text.trim().isNotEmpty).length;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(10.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: Row(
                children: [
                  Icon(
                      open
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_right,
                      size: 18.w,
                      color: TicketingTheme.textSecondary),
                  SizedBox(width: 4.w),
                  Text('Sponsors (optional)',
                      style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          color: TicketingTheme.textSecondary)),
                  if (_filled > 0) ...[
                    SizedBox(width: 8.w),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: TicketingTheme.ticket.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text('$_filled',
                          style: GoogleFonts.inter(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: TicketingTheme.ticket)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (open) ...[
            SizedBox(height: 4.h),
            for (var i = 0; i < sponsors.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: TextField(
                        controller: sponsors[i].name,
                        enabled: enabled,
                        onChanged: (_) => onChanged(),
                        style: GoogleFonts.inter(
                            color: enabled
                                ? Colors.white
                                : TicketingTheme.textMuted,
                            fontSize: 13.sp),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 12.h),
                          hintText: 'Sponsor name',
                          hintStyle: GoogleFonts.inter(
                              color: TicketingTheme.textMuted,
                              fontSize: 12.5.sp),
                          filled: true,
                          fillColor: TicketingTheme.card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      flex: 3,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: TicketingTheme.card,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: sponsors[i].tier,
                            isDense: true,
                            isExpanded: true,
                            dropdownColor: TicketingTheme.card,
                            iconEnabledColor: TicketingTheme.textSecondary,
                            style: GoogleFonts.inter(
                                color: Colors.white, fontSize: 12.5.sp),
                            items: [
                              for (final t in sponsorTiers)
                                DropdownMenuItem(
                                    value: t.value, child: Text(t.label)),
                            ],
                            onChanged: enabled
                                ? (v) {
                                    if (v != null) onTierChanged(i, v);
                                  }
                                : null,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: enabled ? () => onRemove(i) : null,
                      icon: Icon(Icons.close,
                          size: 18.w, color: TicketingTheme.textSecondary),
                      tooltip: 'Remove sponsor',
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: enabled ? onAdd : null,
                icon: Icon(Icons.add, size: 16.w, color: TicketingTheme.ticket),
                label: Text('Add sponsor',
                    style: GoogleFonts.inter(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: TicketingTheme.ticket)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
