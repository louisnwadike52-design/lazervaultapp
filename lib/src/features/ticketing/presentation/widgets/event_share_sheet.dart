import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/event_share_service.dart';
import 'ticketing_theme.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

/// "How do you want to share this event?" — the one sheet both the buyer's and
/// the organiser's event screens open. Two ways, on purpose: APP shares a
/// `/tickets/<id>` link the OS opens in Lazervault (buy from the wallet); WEB
/// shares a `/buy/<code>` link that stays on the website, where anyone buys and
/// pays by bank transfer with no app and no account. It owns the share and its
/// clipboard fallback, so a caller is a single `EventShareSheet.open(...)`.
class EventShareSheet {
  const EventShareSheet._();

  static Future<void> open(
    BuildContext context, {
    required String eventId,
    required String shareCode,
    required String title,
    String? whenLabel,
    String? venue,
    String? priceLabel,
  }) async {
    final choice = await showAppBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ShareSheetBody(),
    );
    if (choice == null || !context.mounted) return;

    final svc = EventShareService();
    final String message;
    if (choice == 'web') {
      // Prefer the short, typeable code (also works for a private event); fall
      // back to the id. Both resolve at /buy/<key> on the website.
      final key = shareCode.isNotEmpty ? shareCode : eventId;
      message = svc.webMessageFor(
        idOrShareCode: key,
        title: title,
        code: shareCode,
        whenLabel: whenLabel,
        venue: venue,
        priceLabel: priceLabel,
      );
    } else {
      message = svc.messageFor(
        eventId: eventId,
        title: title,
        code: shareCode,
        whenLabel: whenLabel,
        venue: venue,
        priceLabel: priceLabel,
      );
    }

    final box = context.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(ShareParams(
        text: message,
        subject: title,
        sharePositionOrigin: (box != null && box.hasSize)
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
      ));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: message));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Link copied',
              style: GoogleFonts.inter(fontSize: 13.sp)),
          backgroundColor: TicketingTheme.card,
        ),
      );
    }
  }
}

class _ShareSheetBody extends StatelessWidget {
  const _ShareSheetBody();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: TicketingTheme.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        border: Border.all(color: TicketingTheme.border),
      ),
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: TicketingTheme.handle,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              'Share this event',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 14.h),
            _ShareOption(
              icon: Icons.phone_iphone_rounded,
              title: 'Open in the app',
              subtitle: 'A link that opens the event in Lazervault to buy.',
              onTap: () => Navigator.of(context).pop('app'),
            ),
            SizedBox(height: 10.h),
            _ShareOption(
              icon: Icons.public_rounded,
              title: 'Buy on the web',
              subtitle:
                  'Anyone can buy and pay by bank transfer. No app or account needed.',
              onTap: () => Navigator.of(context).pop('web'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareOption extends StatelessWidget {
  const _ShareOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: TicketingTheme.card,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: TicketingTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: TicketingTheme.ticket.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 20.sp, color: TicketingTheme.ticket),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      color: TicketingTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 20.sp, color: TicketingTheme.textMuted),
          ],
        ),
      ),
    );
  }
}
