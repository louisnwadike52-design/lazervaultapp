import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/generated/ticketing.pb.dart' as tk;

import '../cubit/ticketing_cubit.dart';
import '../cubit/ticketing_state.dart';
import '../../data/ticketing_repository.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/buy_tickets_sheet.dart';
import '../widgets/event_axis_field.dart' show axisLabel, axisOptions;
import '../widgets/events_catalogue_chrome.dart' show EventsMessage;
import '../widgets/event_flyer_viewer.dart';
import '../widgets/event_share_sheet.dart';
import '../widgets/ticket_money.dart';
import '../widgets/ticketing_theme.dart';

/// One event, and the way in to buying.
///
/// The price shown on the Buy button is the SERVER'S QUOTE for one ticket
/// ([TicketEventDetail.buyerTotalPerTicketMinor]), not the ticket price: when
/// the buyer bears the commission the two differ, and showing the bare price
/// here and a larger total at the PIN is how a purchase starts to feel like a
/// bait. The quote comes from the same engine that charges.
class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});
  final String eventId;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  // The signed-in user, so this screen knows whether the viewer is the ORGANISER
  // (show Scan + Attendees + Manage) or an attendee (show My tickets). And how
  // many tickets the viewer already holds for THIS event, for the badge.
  String? _myUserId;
  int _myTicketCount = 0;
  // The browse-axis config, so the event's state SLUG (what the server stores)
  // renders as its LABEL beside the venue — "City Gate, Abuja" rather than just
  // "City Gate". The organiser already picks the state at creation; this only
  // shows it, so the location reads accurately.
  tk.GetTicketingConfigResponse? _config;

  // The event last shown on this screen, kept so the post-purchase success view
  // can print a FULL ticket — the show's name, date and venue above each QR —
  // without a second fetch. The purchase response carries only ids and codes;
  // this screen already loaded the event to display it, so the pass reuses it.
  tk.TicketEvent? _lastEvent;

  @override
  void initState() {
    super.initState();
    context.read<TicketingCubit>().loadEvent(widget.eventId);
    _myUserId = serviceLocator<AuthenticationCubit>().userId;
    _loadMyTicketCount();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      final cfg = await serviceLocator<TicketingRepository>().config();
      if (!mounted) return;
      setState(() => _config = cfg);
    } catch (_) {
      // The state label is best-effort; the venue still shows without it.
    }
  }

  Future<void> _loadMyTicketCount() async {
    try {
      final resp = await serviceLocator<TicketingRepository>().myTickets();
      if (!mounted) return;
      setState(() => _myTicketCount =
          resp.tickets.where((t) => t.eventId == widget.eventId).length);
    } catch (_) {
      // The badge is best-effort; the CTA still works without a count.
    }
  }

  /// The success view, enriched with the event context this screen already
  /// holds so each pass is a full ticket (show, date, venue) and not a bare
  /// code. Everything is best-effort: a null cached event just drops the header
  /// lines, leaving the QR and code — which are what the door actually needs.
  Widget _purchaseDone(tk.BuyTicketsResponse purchase) {
    final ev = _lastEvent;
    final stLabel = (ev != null && _config != null)
        ? axisLabel(axisOptions(_config!.states), ev.state)
        : null;
    final venueParts = <String>[
      if (ev != null && ev.venue.isNotEmpty) ev.venue,
      if (stLabel != null && stLabel.isNotEmpty) stLabel,
    ];
    return _PurchaseDone(
      purchase: purchase,
      eventTitle: ev?.title ?? '',
      whenLabel: (ev != null && ev.hasEventAt())
          ? DateFormat('EEE d MMM y, h:mm a')
              .format(ev.eventAt.toDateTime().toLocal())
          : '',
      venueLabel: venueParts.join(', '),
      sponsorNames: ev?.sponsors.map((s) => s.name).toList() ?? const <String>[],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TicketingTheme.bg,
      appBar: AppBar(
        backgroundColor: TicketingTheme.bg,
        foregroundColor: TicketingTheme.onBar,
        elevation: 0,
        title: Text('Event',
            style: GoogleFonts.inter(
                fontSize: 18.sp, fontWeight: FontWeight.w700)),
        actions: [
          // SHARE IS ON THE EVENT, not just the organiser page: a buyer
          // sending an event to a friend is how most tickets get sold, and an
          // event nobody can link to is a list nobody finds.
          BlocBuilder<TicketingCubit, TicketingState>(
            builder: (context, state) {
              if (state is! TicketEventDetail) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Share this event',
                icon: const Icon(Icons.ios_share),
                onPressed: () => _shareEvent(context, state),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<TicketingCubit, TicketingState>(
        builder: (context, state) {
          if (state is TicketingLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TicketingFailure) {
            return EventsMessage(
              icon: Icons.error_outline,
              text: state.message,
              onRetry: state.isRetryable
                  ? () =>
                      context.read<TicketingCubit>().loadEvent(widget.eventId)
                  : null,
            );
          }
          if (state is TicketPurchased) {
            return _purchaseDone(state.purchase);
          }
          if (state is! TicketEventDetail) return const SizedBox.shrink();
          // Cache the event so the success view (a later rebuild, once the
          // state is TicketPurchased and the event is gone from it) can name
          // the show on each ticket.
          _lastEvent = state.event;
          final isOrganiser = _myUserId != null &&
              _myUserId!.isNotEmpty &&
              state.event.organiserUserId == _myUserId;
          final stateLabel = _config != null
              ? axisLabel(axisOptions(_config!.states), state.event.state)
              : null;
          return _Body(
            detail: state,
            isOrganiser: isOrganiser,
            myTicketCount: _myTicketCount,
            stateLabel: stateLabel,
            onShare: () => _shareEvent(context, state),
          );
        },
      ),
    );
  }
}

/// Opens the "share to app / share on the web" sheet for this event.
///
/// Both routes carry the price and the date, because a bare URL in a group chat
/// gets ignored. EventShareSheet owns the actual share and its clipboard
/// fallback, so this is just the labels the recipient sees.
Future<void> _shareEvent(BuildContext context, TicketEventDetail detail) {
  final e = detail.event;
  return EventShareSheet.open(
    context,
    eventId: e.id,
    shareCode: e.shareCode,
    title: e.title,
    whenLabel: e.hasEventAt()
        ? DateFormat('EEE d MMM y, h:mm a').format(e.eventAt.toDateTime())
        : null,
    venue: e.venue,
    priceLabel: ticketMoney(detail.buyerTotalPerTicketMinor, e.currency),
  );
}

class _Body extends StatelessWidget {
  const _Body({
    required this.detail,
    required this.isOrganiser,
    required this.myTicketCount,
    required this.stateLabel,
    required this.onShare,
  });
  final TicketEventDetail detail;
  final bool isOrganiser;
  final int myTicketCount;
  final String? stateLabel;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final tk.TicketEvent e = detail.event;
    final onSale =
        e.status == tk.TicketEventStatus.TICKET_EVENT_STATUS_PUBLISHED;
    final soldOut = e.hasCapacity() && e.remaining <= 0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (e.flyerUrl.isNotEmpty)
            GestureDetector(
              // TAPS INTO THE FULL FLYER, with the same Hero tag the list card
              // uses. A flyer at 16:9 inside a scroll view still crops the
              // small type organisers put at the bottom — the line-up, the
              // dress code, the door time.
              onTap: () => EventFlyerViewer.open(context, e.flyerUrl,
                  heroTag: 'event-flyer-${e.id}'),
              child: Hero(
                tag: 'event-flyer-${e.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(e.flyerUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                            color: TicketingTheme.border,
                            child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: TicketingTheme.textMuted))),
                  ),
                ),
              ),
            ),
          SizedBox(height: 16.h),
          Text(e.title,
              style: GoogleFonts.inter(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          SizedBox(height: 8.h),
          if (e.hasEventAt())
            _Row(
              icon: Icons.event_outlined,
              text: DateFormat('EEEE d MMMM y, h:mm a')
                  .format(e.eventAt.toDateTime()),
            ),
          // Venue AND the state it is in, so the location reads accurately —
          // "City Gate, Abuja" rather than a bare "City Gate". The state is the
          // one the organiser chose at creation (resolved from its slug to its
          // label); it shows even when the free-text venue is blank.
          if (e.venue.isNotEmpty ||
              (stateLabel != null && stateLabel!.isNotEmpty))
            _Row(
              icon: Icons.place_outlined,
              text: [
                if (e.venue.isNotEmpty) e.venue,
                if (stateLabel != null && stateLabel!.isNotEmpty) stateLabel!,
              ].join(', '),
            ),
          if (e.organiserName.trim().isNotEmpty)
            _Row(
              icon: Icons.person_outline,
              text: 'Hosted by ${e.organiserName.trim()}',
              // Opens that host's whole programme. The single most common
              // next question after "what is this" is "what else are they
              // doing", and the answer was previously unreachable.
              onTap: () =>
                  Get.toNamed(AppRoutes.ticketingHostFor(e.organiserName)),
            ),
          if (e.hasSalesCloseAt())
            _Row(
              icon: Icons.timer_outlined,
              text: 'Sales close '
                  '${DateFormat('d MMM, h:mm a').format(e.salesCloseAt.toDateTime())}',
            ),
          _Row(
            icon: Icons.people_outline,
            // See the card: "∞" rather than "/0", because an absent capacity
            // is unlimited and a zero would read as sold out.
            text: e.hasCapacity()
                ? '${e.remaining} of ${e.capacity} tickets left'
                : '${e.ticketsSold} sold · unlimited capacity',
          ),
          // The copyable share code. Tap to copy — this is how an organiser hands
          // a private event to the people they want, and how anyone who was given
          // the code opens it from the landing search. A private event wears a
          // badge so the organiser knows it is not in the public list.
          if (e.shareCode.isNotEmpty)
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: e.shareCode));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Code ${e.shareCode} copied')),
                );
              },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: Row(
                  children: [
                    Icon(
                        e.visibility == 'private'
                            ? Icons.lock_outline
                            : Icons.vpn_key_outlined,
                        size: 16.sp,
                        color: TicketingTheme.textSecondary),
                    SizedBox(width: 10.w),
                    Text('Code ',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            color: TicketingTheme.textSecondary)),
                    Text(e.shareCode,
                        style: GoogleFonts.robotoMono(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    SizedBox(width: 8.w),
                    Icon(Icons.copy,
                        size: 14.sp, color: TicketingTheme.textMuted),
                    if (e.visibility == 'private') ...[
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: TicketingTheme.card,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: TicketingTheme.border),
                        ),
                        child: Text('Private',
                            style: GoogleFonts.inter(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: TicketingTheme.textSecondary)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (e.description.isNotEmpty) ...[
            SizedBox(height: 16.h),
            Text(e.description,
                style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    height: 1.5,
                    color: TicketingTheme.textBody)),
          ],
          if (e.organiserSocials.isNotEmpty) ...[
            SizedBox(height: 16.h),
            _OrganiserSocials(socials: e.organiserSocials),
          ],
          if (e.sponsors.isNotEmpty) ...[
            SizedBox(height: 16.h),
            _EventSponsors(sponsors: e.sponsors),
          ],
          // THE ACTIONS, as labelled circular buttons side by side so each is
          // obvious — Share and My tickets for everyone; Scan and Attendees for
          // the organiser, who manages the event and admits people at the door.
          SizedBox(height: 22.h),
          Center(
            child: Wrap(
              spacing: 20.w,
              runSpacing: 14.h,
              alignment: WrapAlignment.center,
              children: [
                _CircleCta(
                  icon: Icons.ios_share,
                  label: 'Share',
                  onTap: onShare,
                ),
                _CircleCta(
                  icon: Icons.confirmation_number_outlined,
                  label: 'My tickets',
                  badge: myTicketCount,
                  onTap: () => Get.toNamed(AppRoutes.ticketingMyTickets),
                ),
                if (isOrganiser) ...[
                  _CircleCta(
                    icon: Icons.qr_code_scanner,
                    label: 'Scan',
                    onTap: () => Get.toNamed(AppRoutes.ticketingCheckIn
                        .replaceFirst(':eventId', e.id)),
                  ),
                  _CircleCta(
                    icon: Icons.people_outline,
                    label: 'Attendees',
                    badge: e.ticketsSold,
                    onTap: () => Get.toNamed(AppRoutes.ticketingAttendees
                        .replaceFirst(':eventId', e.id)),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 24.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: TicketingTheme.card,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: TicketingTheme.border),
            ),
            child: Column(
              children: [
                _PriceLine(
                    label: 'Ticket',
                    value: ticketMoney(e.unitPriceMinor.toInt(), e.currency)),
                // THE COMMISSION IS NAMED when the buyer bears it. Rolling it
                // silently into one figure is what makes a customer think they
                // were overcharged when the receipt itemises it later.
                if (detail.feePerTicketMinor > 0 &&
                    detail.buyerTotalPerTicketMinor >
                        e.unitPriceMinor.toInt()) ...[
                  SizedBox(height: 6.h),
                  _PriceLine(
                    label: 'Service fee',
                    value: ticketMoney(detail.feePerTicketMinor, e.currency),
                    muted: true,
                  ),
                ],
                SizedBox(height: 10.h),
                Divider(height: 1, color: TicketingTheme.border),
                SizedBox(height: 10.h),
                _PriceLine(
                  label: 'You pay, per ticket',
                  value:
                      ticketMoney(detail.buyerTotalPerTicketMinor, e.currency),
                  bold: true,
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          // The ORGANISER gets BOTH: manage (primary) AND buy a ticket into
          // their own event (secondary). Self-purchase is allowed by the backend
          // — an organiser may want to attend or gift a seat — so the UI must
          // offer it, not hide it. A plain buyer gets the single buy button.
          // Never a dead button: when not on sale, buy is disabled with the
          // reason on it.
          if (isOrganiser)
            Row(
              children: [
                // Manage (primary, filled) and Buy a ticket (secondary, outlined)
                // side by side — equal width via Expanded.
                Expanded(
                  child: SizedBox(
                    height: 52.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TicketingTheme.cta,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                        elevation: 0,
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                      ),
                      onPressed: () => Get.toNamed(AppRoutes.ticketingOrganiser
                          .replaceFirst(':eventId', e.id)),
                      child: Text('Manage event',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: SizedBox(
                    height: 52.h,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: TicketingTheme.cta, width: 1.5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                      ),
                      onPressed: (!onSale || soldOut)
                          ? null
                          : () => showBuyTicketsSheet(context, detail),
                      child: Text(
                        soldOut
                            ? 'Sold out'
                            : !onSale
                                ? 'Not on sale'
                                : 'Buy a ticket',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: (!onSale || soldOut)
                                ? TicketingTheme.textSecondary
                                : TicketingTheme.cta),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: TicketingTheme.cta,
                  disabledBackgroundColor: TicketingTheme.border,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r)),
                  elevation: 0,
                ),
                onPressed: (!onSale || soldOut)
                    ? null
                    : () => showBuyTicketsSheet(context, detail),
                child: Text(
                  soldOut
                      ? 'Sold out'
                      : !onSale
                          ? 'Not on sale'
                          : 'Buy tickets',
                  style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.text, this.onTap});
  final IconData icon;
  final String text;

  /// Tappable rows are tinted with the ticket accent, so a row that does
  /// something is distinguishable from a row that only says something. Without
  /// that, the host row looks identical to the venue row and nobody tries it.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colour =
        onTap == null ? TicketingTheme.textSecondary : TicketingTheme.ticket;
    final row = Padding(
      padding: EdgeInsets.only(top: 6.h),
      child: Row(
        children: [
          Icon(icon, size: 16.w, color: colour),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(text,
                style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight:
                        onTap == null ? FontWeight.w400 : FontWeight.w600,
                    color: colour)),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right, size: 16.w, color: colour),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(8.r), child: row);
  }
}

/// The host's handles, as links.
///
/// EVERY HANDLE IS TURNED INTO A URL HERE, not stored as one. The server
/// stores what the organiser typed — "lagosjazz" — because that is what they
/// know; which site it belongs to is the map key. Building the URL at render
/// time means a stored handle can never be a link to somewhere else, which is
/// the thing that matters when the text came from a user.
class _OrganiserSocials extends StatelessWidget {
  const _OrganiserSocials({required this.socials});
  final Map<String, String> socials;

  static const _labels = <String, String>{
    'instagram': 'Instagram',
    'x': 'X',
    'tiktok': 'TikTok',
    'facebook': 'Facebook',
    'youtube': 'YouTube',
    'whatsapp': 'WhatsApp',
    'website': 'Website',
  };

  static const _icons = <String, IconData>{
    'instagram': Icons.camera_alt_outlined,
    'x': Icons.alternate_email,
    'tiktok': Icons.music_note_outlined,
    'facebook': Icons.facebook_outlined,
    'youtube': Icons.play_circle_outline,
    'whatsapp': Icons.chat_bubble_outline,
    'website': Icons.link,
  };

  /// null when the platform is not one we know how to build a link for — the
  /// chip then renders as plain text rather than as a link that goes nowhere.
  Uri? _uri(String platform, String handle) {
    final h = handle.trim().replaceFirst(RegExp(r'^@'), '');
    if (h.isEmpty) return null;
    switch (platform) {
      case 'instagram':
        return Uri.parse('https://instagram.com/$h');
      case 'x':
        return Uri.parse('https://x.com/$h');
      case 'tiktok':
        return Uri.parse('https://tiktok.com/@$h');
      case 'facebook':
        return Uri.parse('https://facebook.com/$h');
      case 'youtube':
        // A channel handle, not a user id: youtube.com/@handle is the form
        // that resolves for both.
        return Uri.parse('https://youtube.com/@$h');
      case 'whatsapp':
        // Digits only — wa.me refuses anything else, including the leading
        // plus people naturally type.
        final digits = h.replaceAll(RegExp(r'[^0-9]'), '');
        return digits.isEmpty ? null : Uri.parse('https://wa.me/$digits');
      case 'website':
        final withScheme = h.startsWith('http://') || h.startsWith('https://')
            ? h
            : 'https://$h';
        final parsed = Uri.tryParse(withScheme);
        // ONLY http(s). The server validates on the way in, but a stored row
        // predates that check and a `javascript:`/`file:` URL must never be
        // handed to the launcher.
        if (parsed == null ||
            (parsed.scheme != 'http' && parsed.scheme != 'https')) {
          return null;
        }
        return parsed;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries =
        socials.entries.where((e) => e.value.trim().isNotEmpty).toList()
          // Key order so the chips do not reshuffle between rebuilds — a map's
          // iteration order is not a promise to the reader.
          ..sort((a, b) => a.key.compareTo(b.key));
    if (entries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Follow the host',
            style: GoogleFonts.inter(
                fontSize: 12.sp, color: TicketingTheme.textSecondary)),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final entry in entries)
              _SocialChip(
                label: _labels[entry.key] ?? entry.key,
                icon: _icons[entry.key] ?? Icons.link,
                handle: entry.value.trim(),
                uri: _uri(entry.key, entry.value),
              ),
          ],
        ),
      ],
    );
  }
}

class _SocialChip extends StatelessWidget {
  const _SocialChip({
    required this.label,
    required this.icon,
    required this.handle,
    required this.uri,
  });
  final String label;
  final IconData icon;
  final String handle;
  final Uri? uri;

  @override
  Widget build(BuildContext context) {
    final enabled = uri != null;
    return InkWell(
      onTap: enabled
          ? () async {
              // externalApplication so Instagram/X open in their own app when
              // installed. A failure is swallowed: there is nothing useful to
              // say to someone whose phone has no browser, and a red snackbar
              // over an event page reads as the event being broken.
              try {
                await launchUrl(uri!, mode: LaunchMode.externalApplication);
              } catch (_) {}
            }
          : null,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: TicketingTheme.card,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
              color: enabled
                  ? TicketingTheme.ticket.withValues(alpha: 0.4)
                  : TicketingTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 13.w,
                color:
                    enabled ? TicketingTheme.ticket : TicketingTheme.textMuted),
            SizedBox(width: 6.w),
            Text(label == 'Website' ? label : '$label · $handle',
                style: GoogleFonts.inter(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: enabled ? Colors.white : TicketingTheme.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({
    required this.label,
    required this.value,
    this.bold = false,
    this.muted = false,
  });
  final String label;
  final String value;
  final bool bold;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colour = muted ? TicketingTheme.textSecondary : Colors.white;
    return Row(
      children: [
        Text(label,
            style: GoogleFonts.inter(
                fontSize: bold ? 14.sp : 13.sp, color: colour)),
        const Spacer(),
        Text(value,
            style: GoogleFonts.inter(
                fontSize: bold ? 16.sp : 13.sp,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                color: colour)),
      ],
    );
  }
}

/// What the buyer sees the moment the purchase lands: the full tickets,
/// scannable, so there is nothing left to do before the door. Mirrors the web
/// order page (WebTicketPass) so a ticket looks the same wherever it was bought.
class _PurchaseDone extends StatelessWidget {
  const _PurchaseDone({
    required this.purchase,
    this.eventTitle = '',
    this.whenLabel = '',
    this.venueLabel = '',
    this.sponsorNames = const <String>[],
  });
  final tk.BuyTicketsResponse purchase;
  final String eventTitle;
  final String whenLabel;
  final String venueLabel;
  final List<String> sponsorNames;

  @override
  Widget build(BuildContext context) {
    final codes = purchase.ticketCodes;
    final many = codes.length > 1;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 8.h),
          Icon(Icons.check_circle, size: 56.w, color: TicketingTheme.success),
          SizedBox(height: 16.h),
          Text(
            // A REPLAY SAYS SO. Without this the buyer sees a second
            // "purchased" screen for money that did not move again and
            // reasonably concludes they were charged twice.
            purchase.alreadyPurchased
                ? 'You already have these tickets'
                : 'Tickets bought',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white),
          ),
          // WHEN the event is — a buyer's receipt should name the date they
          // just bought into, not only the price. Omitted before.
          if (whenLabel.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              whenLabel,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: TicketingTheme.textSecondary),
            ),
          ],
          SizedBox(height: 8.h),
          Text(
            '${purchase.quantity} × '
            '${ticketMoney(purchase.unitPriceMinor.toInt(), purchase.currency)}'
            '  ·  paid '
            '${ticketMoney(purchase.buyerTotalMinor.toInt(), purchase.currency)}',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
                fontSize: 13.sp, color: TicketingTheme.textSecondary),
          ),
          if (sponsorNames.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              'Sponsors: ${sponsorNames.join(', ')}',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 11.sp, color: TicketingTheme.textSecondary),
            ),
          ],
          // The fee the buyer actually paid, itemised — a receipt that shows a
          // total but hides the fee reads as a hidden charge. Only when the buyer
          // bore a fee (fee_payer=organiser leaves this zero).
          if (purchase.feeMinor.toInt() > 0) ...[
            SizedBox(height: 2.h),
            Text(
              'includes ${ticketMoney(purchase.feeMinor.toInt(), purchase.currency)} service fee',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 11.sp, color: TicketingTheme.textMuted),
            ),
          ],
          if (codes.isNotEmpty) ...[
            SizedBox(height: 18.h),
            Text(many ? 'Your ${codes.length} tickets' : 'Your ticket',
                style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
            SizedBox(height: 2.h),
            Text(
              many
                  ? 'Each person shows their own QR at the door.'
                  : 'Show the QR at the door to be scanned.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 11.sp, color: TicketingTheme.textMuted),
            ),
            SizedBox(height: 14.h),
            // ONE QR PER TICKET — a multi-ticket order gets one scannable pass
            // each, numbered, so each person at the door scans their own.
            for (var i = 0; i < codes.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: _TicketQrPass(
                  code: codes[i],
                  index: i,
                  total: codes.length,
                  eventTitle: eventTitle,
                  whenLabel: whenLabel,
                  venueLabel: venueLabel,
                ),
              ),
          ],
          // Codes come from a second read the server does after the charge; it
          // logs and returns the purchase without them rather than failing a
          // completed payment. On that rare path the passes are in My tickets,
          // so point there instead of leaving a bare "bought" with nothing to show.
          if (codes.isEmpty) ...[
            SizedBox(height: 16.h),
            Text(
              'Your ticket${purchase.quantity > 1 ? 's are' : ' is'} saved. '
              'Open “My tickets” to see your QR code'
              '${purchase.quantity > 1 ? 's' : ''}.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 12.sp, color: TicketingTheme.textSecondary),
            ),
          ],
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: TicketingTheme.cta,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
              // Straight to My tickets — where the passes live for the door, and
              // the obvious next step after buying.
              onPressed: () {
                Get.back();
                Get.toNamed(AppRoutes.ticketingMyTickets);
              },
              child: Text('View my tickets',
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
          SizedBox(height: 10.h),
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Done',
                style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: TicketingTheme.textSecondary)),
          ),
        ],
      ),
    );
  }
}

/// A single scannable ticket stub: a coloured header naming the show, the QR of
/// the RAW code (exactly what the door scanner reads), the code with a copy
/// action, and the date/venue beneath a perforation. The same shape as the
/// web's WebTicketPass, so a ticket reads the same on a phone and on paper.
class _TicketQrPass extends StatelessWidget {
  const _TicketQrPass({
    required this.code,
    required this.index,
    required this.total,
    this.eventTitle = '',
    this.whenLabel = '',
    this.venueLabel = '',
  });
  final String code;
  final int index;
  final int total;
  final String eventTitle;
  final String whenLabel;
  final String venueLabel;

  @override
  Widget build(BuildContext context) {
    final hasFooterMeta = whenLabel.isNotEmpty || venueLabel.isNotEmpty;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: TicketingTheme.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: TicketingTheme.border),
      ),
      child: Column(
        children: [
          // Branded header — the show's name, and which of the set this is.
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [TicketingTheme.cta, TicketingTheme.ticket],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('LAZERVAULT TICKET',
                        style: GoogleFonts.inter(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: Colors.white)),
                    if (total > 1)
                      Text('${index + 1} of $total',
                          style: GoogleFonts.inter(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                  ],
                ),
                if (eventTitle.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(eventTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ],
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 14.h),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: QrImageView(
                    data: code,
                    version: QrVersions.auto,
                    size: 160.w,
                    gapless: true,
                  ),
                ),
                SizedBox(height: 12.h),
                Text('TICKET CODE',
                    style: GoogleFonts.inter(
                        fontSize: 9.5.sp,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                        color: TicketingTheme.textMuted)),
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(code,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.robotoMono(
                              fontSize: 14.sp,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                    SizedBox(width: 8.w),
                    _CopyCodeButton(code: code),
                  ],
                ),
                if (hasFooterMeta) ...[
                  SizedBox(height: 12.h),
                  const _DashedDivider(),
                  SizedBox(height: 10.h),
                  if (whenLabel.isNotEmpty)
                    Text(whenLabel,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                            fontSize: 11.5.sp, color: TicketingTheme.textBody)),
                  if (venueLabel.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(venueLabel,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                            fontSize: 11.sp,
                            color: TicketingTheme.textSecondary)),
                  ],
                ],
              ],
            ),
          ),
          // Footer — what the code is for, so nobody deletes the email/screen.
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 14.w),
            decoration: const BoxDecoration(
              color: Color(0x08FFFFFF),
              border: Border(top: BorderSide(color: TicketingTheme.border)),
            ),
            child: Text('Show this at the door — it is scanned for entry.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 10.sp, color: TicketingTheme.textMuted)),
          ),
        ],
      ),
    );
  }
}

/// Copies the ticket code and briefly confirms, for a door that enters the
/// code by hand when a screen will not scan.
class _CopyCodeButton extends StatefulWidget {
  const _CopyCodeButton({required this.code});
  final String code;

  @override
  State<_CopyCodeButton> createState() => _CopyCodeButtonState();
}

class _CopyCodeButtonState extends State<_CopyCodeButton> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _copy,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_copied ? Icons.check : Icons.copy_outlined,
                size: 14.sp, color: TicketingTheme.cta),
            SizedBox(width: 3.w),
            Text(_copied ? 'Copied' : 'Copy',
                style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: TicketingTheme.cta)),
          ],
        ),
      ),
    );
  }
}

/// The ticket-stub perforation: a thin dashed rule that fills its width.
class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const dash = 5.0;
        const gap = 4.0;
        final count = (c.maxWidth / (dash + gap)).floor().clamp(1, 200).toInt();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
                width: dash, height: 1, color: TicketingTheme.border),
          ),
        );
      },
    );
  }
}

/// A labelled circular action button — an icon in a tinted circle with a label
/// beneath and an optional count badge, so each action reads clearly rather than
/// being a bare icon the user has to guess at.
class _CircleCta extends StatelessWidget {
  const _CircleCta({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30.r),
      child: SizedBox(
        width: 70.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 54.w,
                  height: 54.w,
                  decoration: BoxDecoration(
                    color: TicketingTheme.ticket.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: TicketingTheme.ticket.withValues(alpha: 0.4)),
                  ),
                  child: Icon(icon, size: 23.sp, color: TicketingTheme.ticket),
                ),
                if (badge > 0)
                  Positioned(
                    right: -4.w,
                    top: -4.h,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      constraints: BoxConstraints(minWidth: 20.w),
                      decoration: BoxDecoration(
                        color: TicketingTheme.cta,
                        borderRadius: BorderRadius.circular(10.r),
                        border:
                            Border.all(color: TicketingTheme.bg, width: 1.5),
                      ),
                      child: Text(badge > 99 ? '99+' : '$badge',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 7.h),
            Text(label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: TicketingTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// The sponsors credited on an event, shown as name + tier chips. Display-only
/// — the list is purely informational and moves no money.
class _EventSponsors extends StatelessWidget {
  const _EventSponsors({required this.sponsors});
  final List<tk.TicketSponsor> sponsors;

  static const Map<String, String> _tierLabel = {
    'title': 'Title sponsor',
    'gold': 'Gold',
    'silver': 'Silver',
    'bronze': 'Bronze',
    'partner': 'Partner',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SPONSORS',
            style: GoogleFonts.inter(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: TicketingTheme.textSecondary)),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final s in sponsors)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                decoration: BoxDecoration(
                  color: TicketingTheme.card,
                  borderRadius: BorderRadius.circular(999.r),
                  border: Border.all(
                      color: TicketingTheme.ticket.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.name,
                        style: GoogleFonts.inter(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    SizedBox(width: 6.w),
                    Text(_tierLabel[s.tier] ?? s.tier,
                        style: GoogleFonts.inter(
                            fontSize: 11.sp,
                            color: TicketingTheme.textSecondary)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
