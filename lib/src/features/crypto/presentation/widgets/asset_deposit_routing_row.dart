part of 'asset_wallet_sheet.dart';

/// "When USDT arrives → Keep in wallet / Send to GTBank ••••1234".
///
/// Sits on the deposit sheet because this is the moment the customer is
/// thinking about an incoming deposit, and the sheet already owns a per-asset
/// choice control (the network selector).
///
/// A top-level widget in a part file rather than another method on the sheet's
/// State: asset_wallet_sheet.dart is already 1,200+ lines. The part shares the
/// library's imports and private scope, so the compiled program is identical.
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

  @override
  void initState() {
    super.initState();
    _resolve();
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
        if (effective == null || effective.mode != 'bank') {
          _answer = 'Keep in wallet';
        } else {
          final tail = effective.accountNumber.trim().isNotEmpty
              ? ' ${maskAccountNumber(effective.accountNumber)}'
              : '';
          _answer = 'Send to your bank$tail';
        }
      });
    } catch (_) {
      if (mounted) setState(() => _resolved = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthenticationCubit>().state;
    final email =
        auth is AuthenticationSuccess ? auth.profile.user.email : null;
    final userId = auth is AuthenticationSuccess ? auth.profile.user.id : null;
    if (!FeatureFlags.cryptoDepositRoutingAvailable(
        email: email, userId: userId)) {
      return const SizedBox.shrink();
    }
    // Absent until the read settles, rather than a placeholder that could be
    // read as the answer.
    if (!_resolved) return const SizedBox.shrink();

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
          Icon(Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: 0.4), size: 20.sp),
        ]),
      ),
    );
  }
}
