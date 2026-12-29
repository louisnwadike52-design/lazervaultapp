import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/src/core/grpc/crypto_grpc_client.dart';
import 'package:lazervault/src/generated/crypto.pb.dart' as cpb;

import '../view/deposit_routing_gate.dart';
import '../view/deposit_routing_screen.dart';
import 'deposit_destination_choice.dart' show maskAccountNumber;

/// "When USDT arrives → Keep in wallet / Send to GTBank ••••1234".
///
/// Sits on the deposit sheet because this is the moment the customer is
/// thinking about an incoming deposit, and the sheet already owns a per-asset
/// choice control (the network selector).
///
/// ITS OWN LIBRARY, not a part of the deposit sheet, because the sheet is not
/// the only place a customer is shown a deposit address: the wallet detail
/// screen (CryptoWalletDetailScreen) prints one with a QR code beside it. That
/// surface had no statement at all about where an arriving deposit goes, so a
/// customer with a bank instruction set could scan a code and send coin that
/// was about to be sold, with nothing on the screen saying so.
///
/// It depends on no private identifier from either host, which is what makes
/// promoting it from a part to a library a zero-behaviour-change move.
class AssetDepositRoutingRow extends StatefulWidget {
  const AssetDepositRoutingRow({super.key, required this.symbol});

  /// The asset being deposited, in any case. Lowercased before it is sent.
  final String symbol;

  @override
  State<AssetDepositRoutingRow> createState() => _AssetDepositRoutingRowState();
}

class _AssetDepositRoutingRowState extends State<AssetDepositRoutingRow> {
  String? _answer;
  bool _resolved = false;

  String get _currency => widget.symbol.trim().toLowerCase();

  bool _gated = false;

  @override
  void initState() {
    super.initState();
    // THE GATE IS CHECKED BEFORE THE RPC, not only in build().
    //
    // This widget sits on the deposit sheet, which every customer opens to see
    // a deposit address — including every customer the feature is hidden from.
    // Resolving unconditionally spent a GetDepositRouting round trip on each of
    // them to render nothing: on a feature that ships dark, that is one wasted
    // call per deposit-sheet open across the whole platform.
    //
    // In a post-frame callback rather than initState's body, because
    // context.read is not safe there, and not in build(), which must stay free
    // of side effects.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!cryptoDepositRoutingVisible(context)) {
        setState(() => _gated = true);
        return;
      }
      _resolve();
    });
  }

  /// Reads the stored answer for this coin — its own instruction if it has
  /// one, otherwise the `*` default.
  ///
  /// A FAILURE IS SILENT AND LEAVES THE ROW WITHOUT A CLAIM. The row sits
  /// directly beside a deposit address, so showing a stale or guessed
  /// destination is the one genuinely harmful outcome: a customer would send
  /// coin believing the naira lands in a bank account we are not actually
  /// going to pay. No answer reads as "Choose", which is honest.
  Future<void> _resolve() async {
    try {
      final res = await serviceLocator<CryptoGrpcClient>().getDepositRouting();
      if (!mounted) return;
      if (!res.policy.routingAvailable) {
        // Not available for this customer: the row has nothing to offer, and
        // the build below hides it entirely.
        setState(() => _resolved = true);
        return;
      }
      final own = res.assetPrefs
          .where((p) => p.currency == _currency)
          .cast<cpb.DepositRoutingPref?>()
          .firstWhere((_) => true, orElse: () => null);
      final effective = own ?? (res.hasDefaultPref() ? res.defaultPref : null);
      setState(() {
        _resolved = true;
        // SWITCHED ON THE MODE, not on "is it bank". Written as `!= 'bank'`
        // this said "Keep in wallet" for a WALLET instruction — telling the
        // customer their coin would be kept when it was about to be sold,
        // directly beside the address they were about to send it to. A wrong
        // claim here is a claim about their money, which is why this widget
        // stays silent rather than guessing when it cannot resolve an answer.
        switch (effective?.mode) {
          case 'bank':
            final tail = effective!.accountNumber.trim().isNotEmpty
                ? ' ${maskAccountNumber(effective.accountNumber)}'
                : '';
            _answer = 'Sold → your bank$tail';
          case 'wallet':
            _answer = 'Sold → your Lazervault wallet';
          case 'hold':
          case null:
            _answer = 'Kept as crypto';
          default:
            // A mode this build does not know: say NOTHING rather than pick
            // one of three answers. The row renders "Choose", which is honest,
            // and tapping through shows the real state from the server.
            _answer = null;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _resolved = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gated, or the read has not settled. Absent either way rather than a
    // placeholder that could be read as the answer — this row sits beside a
    // deposit address, and a wrong answer there is the one genuinely harmful
    // outcome.
    if (_gated || !_resolved) return const SizedBox.shrink();

    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: () async {
        await Get.to(() => DepositRoutingScreen(focusCurrency: _currency));
        // Re-read on return: the customer may have just changed it, and a row
        // still showing the previous destination next to a deposit address is
        // the misstatement this widget most needs to avoid.
        if (mounted) _resolve();
      },
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0A),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(children: [
          Icon(Icons.call_split_rounded, color: Colors.teal, size: 16.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'When ${widget.symbol.toUpperCase()} arrives',
                  style: GoogleFonts.inter(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 11.sp),
                ),
                SizedBox(height: 2.h),
                Text(
                  _answer ?? 'Choose',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          // A NAMED action, not a bare chevron. The row reads as a status
          // ("When USDT arrives → Kept as crypto"), so without a verb a
          // customer cannot tell it is the control that CHANGES where the coin
          // goes. "Change" (or "Set" when nothing is chosen yet) says so.
          Text(
            _answer == null ? 'Set' : 'Change',
            style: GoogleFonts.inter(
                color: const Color(0xFF8B5CF6),
                fontSize: 12.sp,
                fontWeight: FontWeight.w600),
          ),
          Icon(Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: 0.4), size: 20.sp),
        ]),
      ),
    );
  }
}
