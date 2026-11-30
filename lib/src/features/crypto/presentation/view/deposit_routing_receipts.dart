part of 'deposit_routing_screen.dart';

/// The `*` instruction — the answer for every asset without one of its own.
class _DefaultRow extends StatelessWidget {
  const _DefaultRow({required this.state});
  final DepositRoutingState state;

  @override
  Widget build(BuildContext context) {
    return _RoutingCard(
      title: 'All coins',
      subtitle: _describe(state.defaultPref),
      saving: state.saving,
      mode: state.defaultPref?.mode ?? 'hold',
      onKeep: () => context
          .read<DepositRoutingCubit>()
          .holdInWallet(DepositRoutingCubit.globalCurrency),
      onKeepInLazervault: () =>
          _sellToLazervaultWallet(context, DepositRoutingCubit.globalCurrency),
      onSendToBank: () => _chooseAndSave(
        context,
        state,
        DepositRoutingCubit.globalCurrency,
      ),
    );
  }
}

/// A per-asset override.
class _AssetRow extends StatelessWidget {
  const _AssetRow({required this.pref});
  final DepositRoutingPref pref;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DepositRoutingCubit>().state;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: _RoutingCard(
        title: pref.currency.toUpperCase(),
        subtitle: _describe(pref),
        saving: state.saving,
        mode: pref.mode,
        onKeep: () =>
            context.read<DepositRoutingCubit>().holdInWallet(pref.currency),
        onKeepInLazervault: () =>
            _sellToLazervaultWallet(context, pref.currency),
        onSendToBank: () => _chooseAndSave(context, state, pref.currency),
        onFollowDefault: () => context
            .read<DepositRoutingCubit>()
            .clearAssetOverride(pref.currency),
      ),
    );
  }
}

/// One instruction, with the two answers side by side.
class _RoutingCard extends StatelessWidget {
  const _RoutingCard({
    required this.title,
    required this.subtitle,
    required this.saving,
    required this.mode,
    required this.onKeep,
    required this.onKeepInLazervault,
    required this.onSendToBank,
    this.onFollowDefault,
  });

  final String title;
  final String subtitle;
  final bool saving;
  final VoidCallback onKeepInLazervault;

  /// 'hold' | 'wallet' | 'bank', or EMPTY when this row has made no choice of
  /// its own and is inheriting the default.
  ///
  /// A string rather than a bool because there are now three answers, and
  /// empty is a real fourth state: a coin following a 'bank' default must not
  /// highlight "Keep as crypto", which is the opposite of what happens to the
  /// money.
  final String mode;
  final VoidCallback onKeep;
  final VoidCallback onSendToBank;
  final VoidCallback? onFollowDefault;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
              if (onFollowDefault != null)
                TextButton(
                  onPressed: saving ? null : onFollowDefault,
                  child: Text('Follow default',
                      style: GoogleFonts.inter(fontSize: 11.sp)),
                ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(subtitle,
              style:
                  GoogleFonts.inter(fontSize: 12.sp, height: 1.4, color: _sub)),
          SizedBox(height: 12.h),
          // THREE ANSWERS, in the order the money travels: leave the coin
          // alone, sell it and stop here, sell it and send it out. Stacked
          // rather than in one row because three labels of this length do not
          // fit side by side at 400px, and a truncated money choice is worse
          // than a taller card.
          _choice(
            label: 'Keep as crypto',
            help: 'Stays in your crypto wallet',
            selected: mode == 'hold',
            onTap: saving ? null : onKeep,
          ),
          SizedBox(height: 8.h),
          _choice(
            label: 'Sell to my Lazervault wallet',
            help: 'Naira lands here, ready to spend — no transfer fee',
            selected: mode == 'wallet',
            onTap: saving ? null : onKeepInLazervault,
          ),
          SizedBox(height: 8.h),
          _choice(
            label: mode == 'bank' ? 'Change bank' : 'Sell to my bank',
            help: 'Naira is transferred out; the transfer fee comes off it',
            selected: mode == 'bank',
            onTap: saving ? null : onSendToBank,
          ),
        ],
      ),
    );
  }

  Widget _choice({
    required String label,
    required String help,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: selected ? _accent : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 16.sp,
              color: onTap == null
                  ? _sub
                  : (selected ? Colors.white : Colors.white54),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: onTap == null ? _sub : Colors.white)),
                  SizedBox(height: 1.h),
                  // THE FEE DIFFERENCE IS SAID ON THE CONTROL, not buried in a
                  // receipt afterwards. It is the only thing separating the
                  // two selling options, and a customer choosing between them
                  // cannot otherwise know one costs money.
                  Text(help,
                      style: GoogleFonts.inter(
                          fontSize: 10.sp,
                          height: 1.3,
                          color: selected ? Colors.white70 : _sub)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Says what an instruction currently does, in the customer's terms.
String _describe(DepositRoutingPref? pref) {
  if (pref == null || pref.mode == 'hold') {
    return 'Deposits stay in your crypto wallet.';
  }
  if (pref.mode == 'wallet') {
    return 'Sold on arrival; the naira lands in your Lazervault wallet, '
        'ready to spend. No transfer fee.';
  }
  if (pref.mode != 'bank') {
    // An unrecognised mode: say nothing about where the money goes rather
    // than guessing. A wrong claim here is a claim about their money.
    return 'Deposits stay in your crypto wallet.';
  }
  final where = pref.accountName.trim().isNotEmpty
      ? pref.accountName.trim()
      : 'your bank';
  final tail = pref.accountNumber.trim().isNotEmpty
      ? ' · ${maskAccountNumber(pref.accountNumber)}'
      : '';
  return 'Sold on arrival, naira sent to $where$tail. '
      'The transfer fee comes out of the proceeds.';
}

/// Sells an arriving deposit into the customer's own Lazervault wallet.
///
/// NO DESTINATION SHEET — there is no destination. Just the PIN, because this
/// still sells their crypto with nobody present. The confirmation names the
/// difference from the bank option, since that is the only thing separating
/// them and it costs money.
Future<void> _sellToLazervaultWallet(
    BuildContext context, String currency) async {
  final cubit = context.read<DepositRoutingCubit>();
  final pin = await showTransactionPinModal(
    context,
    title: 'Sell deposits into your wallet',
    message: 'When this arrives we will sell it and put the naira in your '
        'Lazervault wallet, ready to spend or withdraw. No transfer fee. '
        'We will not ask for your PIN again when a deposit arrives.',
  );
  if (pin == null || pin.trim().isEmpty) return;
  // The screen may be gone after the sheet; see the note in _chooseAndSave.
  if (cubit.isClosed) return;
  await cubit.routeToLazervaultWallet(currency: currency, transactionPin: pin);
}

/// Picks a destination, takes the PIN, and saves.
///
/// THE PIN IS COLLECTED HERE AND NOWHERE LATER. There is nobody present when a
/// deposit arrives, so this is the authorisation every subsequent payout rests
/// on — which is also why the destination is fixed now and never carried on
/// the message that triggers a payout.
Future<void> _chooseAndSave(
  BuildContext context,
  DepositRoutingState state,
  String currency,
) async {
  final cubit = context.read<DepositRoutingCubit>();
  final openBanking = serviceLocator<OpenBankingCubit>();
  // From the WIDGET TREE, not the service locator: AccountVerificationCubit is
  // provided by main.dart's MultiBlocProvider and was never registered in the
  // locator, so serviceLocator<AccountVerificationCubit>() throws at runtime —
  // and it would throw here, after the customer tapped "Send to bank", which
  // is the worst place to find out. Read before the first await, so an unmount
  // mid-flow cannot invalidate the context we need.
  final verification = context.read<AccountVerificationCubit>();

  final auth = context.read<AuthenticationCubit>().state;
  if (auth is AuthenticationSuccess) {
    openBanking.fetchLinkedAccounts(
      userId: auth.profile.user.id,
      accessToken: auth.profile.session.accessToken,
    );
  }

  final choice = await DepositDestinationSheet.show(
    context,
    openBanking: openBanking,
    verification: verification,
    allowTypedAccount: state.allowsTypedAccount,
  );
  if (choice == null || !context.mounted) return;

  final pin = await showTransactionPinModal(
    context,
    title: 'Confirm this destination',
    message: 'Deposits will be sold and the naira sent to '
        '${choice.displayBank} ${choice.displayNumber}. '
        'We will not ask for your PIN again when a deposit arrives.',
  );
  // An abandoned PIN sheet saves NOTHING. The destination is not stored
  // half-authorised — the server's CHECK constraint refuses a bank
  // instruction without an authorisation anyway, and storing one would be a
  // payout the customer never approved.
  if (pin == null || pin.trim().isEmpty) return;

  // AND THE SCREEN MAY BE GONE. The destination sheet and the PIN sheet are
  // two awaits; a customer can leave in either, and `cubit` was captured
  // before them. Emitting on a closed cubit throws StateError, which on this
  // path would surface as a crash AFTER they had entered their PIN — and
  // before the write, so they would not know whether it saved.
  //
  // isClosed, not context.mounted: the cubit's own lifetime is what makes the
  // emit legal, and a BlocProvider can dispose it while a context is still
  // technically mounted.
  if (cubit.isClosed) return;

  if (choice.isLinked) {
    await cubit.routeToLinkedAccount(
      currency: currency,
      linkedAccountId: choice.linkedAccountId!,
      accountName: choice.accountName,
      transactionPin: pin,
    );
  } else {
    await cubit.routeToTypedAccount(
      currency: currency,
      bankCode: choice.bankCode!,
      accountNumber: choice.accountNumber!,
      accountName: choice.accountName,
      transactionPin: pin,
    );
  }
}

/// The receipts. Empty is the normal state until a deposit actually arrives.
class _DepositRoutingReceipts extends StatelessWidget {
  const _DepositRoutingReceipts({required this.routings});
  final List<DepositRouting> routings;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DepositRoutingCubit>().state;
    if (routings.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel('Recent deposits'),
        SizedBox(height: 8.h),
        ...routings.map((r) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${r.depositAmount} ${r.currency.toUpperCase()}',
                      style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                    SizedBox(height: 4.h),
                    Text(_outcome(r),
                        style: GoogleFonts.inter(
                            fontSize: 12.sp, height: 1.45, color: _sub)),
                  ],
                ),
              ),
            )),
        // A LIST THAT STOPS WITHOUT SAYING SO IS A BUG REPORT WAITING. This
        // one showed the newest twenty and nothing else — the same shape as
        // the transaction history that stopped at a date and was reported as
        // missing transactions.
        if (state.moreReceipts)
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: state.loadingMoreReceipts
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : TextButton(
                    onPressed: () =>
                        context.read<DepositRoutingCubit>().showMoreReceipts(),
                    child: Text('Show earlier deposits',
                        style: GoogleFonts.inter(fontSize: 12.sp)),
                  ),
          ),
      ],
    );
  }
}

/// One plain sentence per outcome.
///
/// The two that read like failures and are NOT get said in full, because the
/// money is the customer's and is already in their wallet: a vague "failed"
/// here would have them chasing a refund that must never run.
String _outcome(DepositRouting r) {
  // The server's own reason wins whenever it set one — it is written for the
  // customer and knows things this screen does not (which cap, which bank).
  final reason = r.reason.trim();
  switch (r.status) {
    case 'paid_out':
      return 'Sold for ${_naira(r.proceedsMinor.toInt())}. '
          '${_naira(r.feeMinor.toInt())} transfer fee. '
          '${_naira(r.payoutMinor.toInt())} sent to '
          '${r.accountName.isNotEmpty ? r.accountName : 'your bank'}.';
    case 'proceeds_in_wallet':
      // THE SAME STATUS, TWO MEANINGS. For a wallet routing this is exactly
      // what was asked for; for a bank routing it is the fallback. Reporting
      // the first with the second's wording reads as a failure on a feature
      // that worked.
      if (r.mode == 'wallet') {
        return 'Sold for ${_naira(r.proceedsMinor.toInt())}, now in your '
            'Lazervault wallet.';
      }
      return 'Sold for ${_naira(r.proceedsMinor.toInt())}. The transfer to '
          'your bank did not go through, so the money is in your Lazervault '
          'wallet.';
    case 'payout_failed':
      return 'Sold for ${_naira(r.proceedsMinor.toInt())}. The bank transfer '
          'was not completed, so the money is in your Lazervault wallet.'
          '${reason.isEmpty ? '' : ' $reason'}';
    case 'below_minimum':
      return reason.isNotEmpty
          ? reason
          : 'Too small for the exchange to sell, so it stayed in your crypto '
              'wallet.';
    case 'skipped_policy':
      return reason.isNotEmpty ? reason : 'Left in your crypto wallet.';
    case 'sell_failed':
      return 'We could not sell this one, so it is still in your crypto '
          'wallet.${reason.isEmpty ? '' : ' $reason'}';
    case 'selling':
    case 'paying_out':
    case 'pending':
      return 'In progress.';
    default:
      return reason.isNotEmpty ? reason : 'In progress.';
  }
}

/// The per-coin section: existing overrides, plus a row for the coin the
/// customer came here to set if it has none yet.
///
/// The focused coin is placed FIRST, because it is the reason the screen was
/// opened — a customer who tapped "when USDT arrives" on a deposit address
/// should not have to find USDT in a list.
List<Widget> _perCoinSection(DepositRoutingState state, String? focus) {
  final focused = (focus ?? '').trim().toLowerCase();
  final prefs = state.assetPrefs.toList();
  final hasFocused =
      focused.isNotEmpty && prefs.any((p) => p.currency == focused);

  if (prefs.isEmpty && focused.isEmpty) return const [];

  if (focused.isNotEmpty && hasFocused) {
    prefs.sort((a, b) {
      if (a.currency == focused) return -1;
      if (b.currency == focused) return 1;
      return a.currency.compareTo(b.currency);
    });
  }

  return [
    _SectionLabel('Per coin'),
    SizedBox(height: 8.h),
    // A coin with no override of its own, shown so it CAN be given one. It
    // follows the default until then, which is what the row says.
    if (focused.isNotEmpty && !hasFocused) _NewAssetRow(currency: focused),
    ...prefs.map((p) => _AssetRow(pref: p)),
    SizedBox(height: 20.h),
  ];
}

/// A coin that currently follows the `*` default.
class _NewAssetRow extends StatelessWidget {
  const _NewAssetRow({required this.currency});
  final String currency;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DepositRoutingCubit>().state;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: _RoutingCard(
        title: currency.toUpperCase(),
        subtitle: 'Follows your default — '
            '${state.defaultIsBank ? 'sold and sent to your bank.' : 'stays in your crypto wallet.'}',
        saving: state.saving,
        // NO choice selected: this coin has made none of its own. Highlighting
        // one would misreport an inherited answer as a decision the customer
        // made for this coin — and with three options it would be wrong two
        // times out of three.
        mode: '',
        onKeep: () =>
            context.read<DepositRoutingCubit>().holdInWallet(currency),
        onKeepInLazervault: () => _sellToLazervaultWallet(context, currency),
        onSendToBank: () => _chooseAndSave(context, state, currency),
      ),
    );
  }
}
