import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/services/secure_storage_service.dart';
import 'package:lazervault/src/features/support/data/support_api.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

/// "Need help?" for somebody who cannot get past the lock.
///
/// ## Why this is not the ordinary support surface
///
/// [SupportContact] resumes a customer's existing thread, which needs a
/// session — and the person this is for has none. Every authenticated support
/// route answers 401 to them, so the one affordance they could actually use
/// was to find an address themselves and hope.
///
/// ## The requests list, and why it is DEVICE-SCOPED
///
/// A locked-out customer cannot be asked "what are MY threads?" without the
/// server being asked "what are ANYONE's?" by email — enumeration by typing an
/// address. So the list here is the requests THIS DEVICE filed (remembered in
/// secure storage on each successful send), not a server query by email.
/// A request this device filed can be OPENED to read the agent's replies and
/// reply back, because the server returns a capability TOKEN at create time (a
/// per-ticket key, so a ticket number alone still opens nothing). A request
/// with no token — read-back not configured server-side, or an older ticket —
/// stays "reply by email", the promise the composer always makes.
///
/// ## What it sends
///
/// The address the device already cached, the screen they are stuck on, and
/// what they typed. The address is NOT verified by anything — support sees the
/// request on a separate, visibly unverified channel and still proves identity
/// before touching an account. It is a way to reach us, not a way in.
///
/// ## Where it belongs
///
/// Every screen a customer can be stranded on before a session exists: the
/// passcode lock, the full phone+passcode login, email sign-in, and the
/// resumption states (verify-email, verify-phone) that can refuse to move on.
class LockedOutSupport {
  const LockedOutSupport._();

  /// The icon to drop into an AppBar or a corner of a lock screen.
  static Widget icon(
    BuildContext context, {
    required String stuckOn,
    Color? color,
  }) {
    return IconButton(
      tooltip: 'Need help signing in?',
      icon: Icon(Icons.support_agent_rounded,
          size: 22.sp, color: color ?? Colors.white70),
      onPressed: () => open(context, stuckOn: stuckOn),
    );
  }

  /// Opens the support sheet. [stuckOn] names the screen, and travels with any
  /// ticket so an agent does not have to ask someone who cannot reply.
  static Future<void> open(BuildContext context,
      {required String stuckOn}) async {
    final store = serviceLocator<SecureStorageService>();
    final email = await _cachedEmail(store);
    final tickets = await store.getPreAuthTickets();
    if (!context.mounted) return;
    await showAppBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LockedOutSupportSheet(
        initialEmail: email ?? '',
        stuckOn: stuckOn,
        initialTickets: tickets,
      ),
    );
  }

  static Future<String?> _cachedEmail(SecureStorageService store) async {
    try {
      return await store.getUserEmail();
    } catch (_) {
      return null;
    }
  }
}

class _LockedOutSupportSheet extends StatefulWidget {
  const _LockedOutSupportSheet({
    required this.initialEmail,
    required this.stuckOn,
    required this.initialTickets,
  });

  final String initialEmail;
  final String stuckOn;
  final List<Map<String, dynamic>> initialTickets;

  @override
  State<_LockedOutSupportSheet> createState() => _LockedOutSupportSheetState();
}

class _LockedOutSupportSheetState extends State<_LockedOutSupportSheet> {
  static const _accent = Color.fromARGB(255, 78, 3, 208);
  static const _card = Color(0xFF1C1C1E);

  late final TextEditingController _email =
      TextEditingController(text: widget.initialEmail);
  final TextEditingController _message = TextEditingController();

  late List<Map<String, dynamic>> _tickets = widget.initialTickets;

  // compose = the form; false = the list of this device's requests. A device
  // with no prior request opens straight into the form — there is nothing to
  // list, and the one thing they want is to reach us.
  late bool _composing = widget.initialTickets.isEmpty;

  bool _sending = false;
  String? _error;
  String? _sentTicket;
  String? _alreadyOpen;

  // The request currently open as a thread, or null for the list/composer.
  Map<String, dynamic>? _thread;

  @override
  void dispose() {
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    final message = _message.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Enter the email address on your account.');
      return;
    }
    if (message.isEmpty) {
      setState(() => _error = 'Tell us what is happening so we can help.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final store = serviceLocator<SecureStorageService>();
      final created = await SupportApi(store).createPreAuthTicket(
        email: email,
        subject: 'Cannot sign in — ${widget.stuckOn}',
        message: message,
        context: 'Stuck on: ${widget.stuckOn}',
      );
      // Remember it on THIS device so the list can show it next time — the
      // only record of a pre-auth request the customer can safely see. The
      // token is what lets this device read the thread back.
      await store.recordPreAuthTicket(
        ticketNumber: created.ticketNumber,
        subject: 'Cannot sign in — ${widget.stuckOn}',
        stuckOn: widget.stuckOn,
        token: created.token,
      );
      if (!mounted) return;
      setState(() {
        _sentTicket = created.ticketNumber;
        _message.clear();
      });
    } on SupportPreAuthOpenException catch (e) {
      if (!mounted) return;
      setState(() => _alreadyOpen = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error =
          'We could not send that just now. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // After a send, reload the device's list so the new request appears, and
  // return to it.
  Future<void> _backToList() async {
    final store = serviceLocator<SecureStorageService>();
    final fresh = await store.getPreAuthTickets();
    if (!mounted) return;
    setState(() {
      _tickets = fresh;
      _composing = false;
      _sentTicket = null;
      _alreadyOpen = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = _sentTicket != null || _alreadyOpen != null;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ConstrainedBox(
        // TALLER THAN THE OLD COMPOSER, which was only as tall as its fields —
        // too short to hold a list of requests. Capped at 85% so the screen
        // behind it stays visible and it still reads as a sheet.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          minHeight: MediaQuery.of(context).size.height * 0.5,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                    ),
                    Flexible(
                      child: _thread != null
                          ? _PreAuthThreadView(
                              ticket: _thread!,
                              onBack: () => setState(() => _thread = null),
                            )
                          : SingleChildScrollView(
                              child:
                                  _composing ? _composeView(done) : _listView(),
                            ),
                    ),
                  ],
                ),
              ),
              // "NEW TICKET" floating action — only on the list, and only when
              // not already showing the composer.
              if (!_composing && _thread == null)
                Positioned(
                  right: 20.w,
                  bottom: 24.h,
                  child: FloatingActionButton.extended(
                    backgroundColor: _accent,
                    // Force a white foreground: without it the icon + label fall
                    // back to the theme's default FAB foreground, which rendered
                    // near-invisible on the purple accent ("New ticket" barely
                    // readable). White gives full contrast on _accent.
                    foregroundColor: Colors.white,
                    onPressed: () => setState(() {
                      _composing = true;
                      _sentTicket = null;
                      _alreadyOpen = null;
                      _error = null;
                    }),
                    icon: Icon(Icons.add_rounded, size: 20.sp),
                    label: Text('New ticket',
                        style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 13.sp, fontWeight: FontWeight.w600)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _listView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your help requests',
            style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 17.sp,
                fontWeight: FontWeight.w700)),
        SizedBox(height: 6.h),
        Text(
          'Requests you have sent from this device. We reply by email — you do '
          'not need to be signed in.',
          style: GoogleFonts.inter(
              color: const Color(0xFF9CA3AF), fontSize: 12.5.sp, height: 1.45),
        ),
        SizedBox(height: 16.h),
        // Padding at the foot so the last row clears the FAB.
        ...List.generate(_tickets.length, (i) => _ticketRow(_tickets[i])),
        SizedBox(height: 64.h),
      ],
    );
  }

  Widget _ticketRow(Map<String, dynamic> t) {
    final ref = (t['ticket_number'] ?? '').toString();
    final subject = (t['subject'] ?? 'Support request').toString();
    final when = _formatWhen((t['created_at'] ?? '').toString());
    final hasToken = (t['token'] ?? '').toString().trim().isNotEmpty;
    final inner = Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.chat_bubble_outline_rounded,
              size: 18.sp, color: const Color(0xFF9F7AEA)),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600)),
                SizedBox(height: 3.h),
                Text(
                  [if (ref.isNotEmpty) ref, if (when.isNotEmpty) when]
                      .join(' · '),
                  style: GoogleFonts.inter(
                      color: const Color(0xFF9CA3AF), fontSize: 11.sp),
                ),
              ],
            ),
          ),
          // With a token the whole thread opens here; without one, the reply
          // still comes by email and the row says so.
          hasToken
              ? Icon(Icons.chevron_right_rounded,
                  size: 20.sp, color: Colors.white38)
              : Text('Reply by email',
                  style: GoogleFonts.inter(
                      color: const Color(0xFF6B7280), fontSize: 10.5.sp)),
        ],
      ),
    );
    if (!hasToken) return inner;
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => setState(() => _thread = t),
      child: inner,
    );
  }

  Widget _composeView(bool done) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (_tickets.isNotEmpty)
              GestureDetector(
                onTap: _backToList,
                child: Padding(
                  padding: EdgeInsets.only(right: 10.w),
                  child: Icon(Icons.arrow_back_rounded,
                      size: 20.sp, color: Colors.white70),
                ),
              ),
            Expanded(
              child: Text(
                done ? 'We have your request' : 'Trouble signing in?',
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        if (done) ...[
          Text(
            _alreadyOpen ??
                'Reference ${_sentTicket!}. We will reply to '
                    '${_email.text.trim()}.',
            style: GoogleFonts.inter(
                color: const Color(0xFF9CA3AF), fontSize: 13.sp, height: 1.5),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  padding: EdgeInsets.symmetric(vertical: 14.h)),
              onPressed: _backToList,
              child: Text('Done',
                  style: GoogleFonts.inter(
                      fontSize: 14.sp, fontWeight: FontWeight.w600)),
            ),
          ),
        ] else ...[
          Text(
            'Send us a message and we will reply by email. You do not need to '
            'be signed in.',
            style: GoogleFonts.inter(
                color: const Color(0xFF9CA3AF), fontSize: 13.sp, height: 1.45),
          ),
          SizedBox(height: 16.h),
          _field(_email, 'Your email', TextInputType.emailAddress),
          SizedBox(height: 12.h),
          _field(_message, 'What is happening?', TextInputType.multiline,
              maxLines: 4),
          if (_error != null) ...[
            SizedBox(height: 10.h),
            Text(_error!,
                style: GoogleFonts.inter(
                    color: const Color(0xFFEF4444), fontSize: 12.sp)),
          ],
          SizedBox(height: 18.h),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  padding: EdgeInsets.symmetric(vertical: 14.h)),
              onPressed: _sending ? null : _send,
              child: _sending
                  ? SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: const CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text('Send to support',
                      style: GoogleFonts.inter(
                          fontSize: 14.sp, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ],
    );
  }

  String _formatWhen(String iso) {
    if (iso.isEmpty) return '';
    try {
      return DateFormat('d MMM, h:mm a').format(DateTime.parse(iso).toLocal());
    } catch (_) {
      return '';
    }
  }

  Widget _field(TextEditingController c, String hint, TextInputType type,
      {int maxLines = 1}) {
    return TextField(
      controller: c,
      keyboardType: type,
      maxLines: maxLines,
      style: GoogleFonts.inter(color: Colors.white, fontSize: 14.sp),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            GoogleFonts.inter(color: const Color(0xFF6B7280), fontSize: 13.sp),
        filled: true,
        fillColor: const Color(0xFF2C2C2E),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

/// The thread behind one locked-out request, read back by its capability token.
///
/// Only reachable from a row that HAS a token (the server returned one at
/// create time), so a missing or wrong token never gets this far — and the
/// server still verifies it on every read and reply, constant-time, failing
/// closed. The customer sees the agent's answers here and can follow up
/// without a session, which is the whole point of the capability token.
class _PreAuthThreadView extends StatefulWidget {
  const _PreAuthThreadView({required this.ticket, required this.onBack});

  final Map<String, dynamic> ticket;
  final VoidCallback onBack;

  @override
  State<_PreAuthThreadView> createState() => _PreAuthThreadViewState();
}

class _PreAuthThreadViewState extends State<_PreAuthThreadView> {
  static const _accent = Color.fromARGB(255, 78, 3, 208);

  final TextEditingController _reply = TextEditingController();

  List<({String senderType, String body, DateTime at})> _messages = const [];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  String get _ref => (widget.ticket['ticket_number'] ?? '').toString();
  String get _token => (widget.ticket['token'] ?? '').toString();
  String get _subject =>
      (widget.ticket['subject'] ?? 'Support request').toString();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final store = serviceLocator<SecureStorageService>();
      final msgs =
          await SupportApi(store).getPreAuthThread(ticket: _ref, token: _token);
      if (!mounted) return;
      setState(() => _messages = msgs);
    } catch (_) {
      if (!mounted) return;
      // Opaque on purpose: the server answers the same 404 to a bad token as to
      // a missing ticket, so there is nothing more specific to say here.
      setState(() =>
          _error = 'We could not open this conversation just now. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendReply() async {
    final text = _reply.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final store = serviceLocator<SecureStorageService>();
      await SupportApi(store)
          .replyPreAuthTicket(ticket: _ref, token: _token, message: text);
      if (!mounted) return;
      _reply.clear();
      await _load();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error =
          'We could not send that just now. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: widget.onBack,
              child: Padding(
                padding: EdgeInsets.only(right: 10.w),
                child: Icon(Icons.arrow_back_rounded,
                    size: 20.sp, color: Colors.white70),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700)),
                  if (_ref.isNotEmpty)
                    Text(_ref,
                        style: GoogleFonts.inter(
                            color: const Color(0xFF9CA3AF), fontSize: 11.sp)),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        Flexible(child: _body()),
        if (_error != null) ...[
          SizedBox(height: 8.h),
          Text(_error!,
              style: GoogleFonts.inter(
                  color: const Color(0xFFEF4444), fontSize: 12.sp)),
        ],
        SizedBox(height: 10.h),
        _replyBar(),
      ],
    );
  }

  Widget _body() {
    if (_loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 32.h),
        child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2, color: _accent)),
      );
    }
    if (_messages.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Text(
          'No replies yet. We will respond here and by email. You can add more '
          'detail below any time.',
          style: GoogleFonts.inter(
              color: const Color(0xFF9CA3AF), fontSize: 12.5.sp, height: 1.45),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: _messages.length,
      itemBuilder: (_, i) => _bubble(_messages[i]),
    );
  }

  Widget _bubble(({String senderType, String body, DateTime at}) m) {
    // The customer's own messages sit right and tinted; the agent's sit left.
    final mine = m.senderType == 'user';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 9.h),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        decoration: BoxDecoration(
          color: mine ? _accent : const Color(0xFF2C2C2E),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment:
              mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(m.body,
                style: GoogleFonts.inter(
                    color: Colors.white, fontSize: 13.sp, height: 1.4)),
            SizedBox(height: 4.h),
            Text(DateFormat('d MMM, h:mm a').format(m.at),
                style:
                    GoogleFonts.inter(color: Colors.white54, fontSize: 9.5.sp)),
          ],
        ),
      ),
    );
  }

  Widget _replyBar() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: _reply,
            minLines: 1,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            style: GoogleFonts.inter(color: Colors.white, fontSize: 14.sp),
            decoration: InputDecoration(
              hintText: 'Add a reply',
              hintStyle: GoogleFonts.inter(
                  color: const Color(0xFF6B7280), fontSize: 13.sp),
              filled: true,
              fillColor: const Color(0xFF2C2C2E),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        SizedBox(
          height: 46.h,
          width: 46.h,
          child: FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: _accent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r))),
            onPressed: _sending ? null : _sendReply,
            child: _sending
                ? SizedBox(
                    width: 16.w,
                    height: 16.w,
                    child: const CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Icon(Icons.send_rounded, size: 18.sp),
          ),
        ),
      ],
    );
  }
}
