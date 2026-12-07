part of 'deposit_routing_screen.dart';

/// The `*` instruction — the answer for every asset without one of its own.
class _DefaultRow extends StatelessWidget {
  const _DefaultRow({required this.state});
  final DepositRoutingState state;

  @override
  Widget build(BuildContext context) {
    return _RoutingCard(
      title: 'Every coin',
      // The scope is repeated ON the card, not left to the notice above it:
      // the notice can be scrolled past, and this is the control that decides
      // what happens to a coin the customer has not thought about.
      subtitle: [
        _describe(state.defaultPref),
        if (state.scopeSentence.isNotEmpty) state.scopeSentence,
      ].join(' '),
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
        // AN INERT OVERRIDE IS SAID TO BE INERT.
        //
        // The server stores a per-coin answer for ANY symbol, deliberately: a
        // customer may set one up before the operator enables that coin, and
        // refusing it would lose the instruction. But a stored instruction
        // that the policy currently excludes does nothing, and rendering it
        // like a working one tells the customer their coin will be sold when
        // it will not be. Pre-configuration is legitimate; pretending it is
        // live is not.
        subtitle: [
          _describe(pref),
          if (pref.mode != 'hold' && !state.routableAssetsCover(pref.currency))
            '${pref.currency.toUpperCase()} is not set up for automatic '
                'selling at the moment, so it stays as crypto until that '
                'changes.',
        ].join(' '),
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
            help: 'Naira lands here, ready to spend, with no transfer fee',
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

  // authenticatedProfile, NOT `is AuthenticatedState`: a RESTORED session
  // emits AuthenticationAuthenticated, so this fetch never fired on a normal
  // cold start — and the destination sheet then told a customer who has a
  // linked bank that they have none, right after they tapped "Send to bank".
  final profile =
      authenticatedProfile(context.read<AuthenticationCubit>().state);
  if (profile != null) {
    openBanking.fetchLinkedAccounts(
      userId: profile.user.id,
      accessToken: profile.session.accessToken,
    );
  }

  final choice = await DepositDestinationSheet.show(
    context,
    openBanking: openBanking,
    verification: verification,
    allowTypedAccount: state.allowsTypedAccount,
    // So an account added once is PICKED next time rather than retyped, which
    // is what the sheet was reported for: it listed linked banks and offered
    // only "add another", with no sign of what had already been added.
    knownTyped: typedDestinationsOf(state),
    selected: selectedDestinationOf(state),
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
                    if (_soldRate(r) != null) ...[
                      SizedBox(height: 4.h),
                      Text(_soldRate(r)!,
                          style:
                              GoogleFonts.inter(fontSize: 11.sp, color: _sub)),
                    ],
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

/// The price this deposit actually sold at, as naira per coin, or null when
/// nothing was sold (below_minimum / skipped_policy / sell_failed / in flight).
///
/// Derived from what the sale REALLY delivered — proceeds / amount — not a
/// market quote, so the receipt shows the rate the customer actually got.
String? _soldRate(DepositRouting r) {
  final proceeds = r.proceedsMinor.toInt();
  if (proceeds <= 0) return null;
  final amount = double.tryParse(r.depositAmount.trim());
  if (amount == null || amount <= 0) return null;
  final nairaPerCoin = (proceeds / 100.0) / amount;
  if (!nairaPerCoin.isFinite || nairaPerCoin <= 0) return null;
  return 'Rate ${_naira((nairaPerCoin * 100).round())} / ${r.currency.toUpperCase()}';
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

  // THE SECTION RENDERS EVEN WITH NOTHING IN IT, because it carries the only
  // way to add one. It used to return early when there were no overrides and
  // no focused coin — so a customer who opened this screen from Crypto Tools
  // (rather than from a coin's deposit sheet) had no way to say "keep my BTC
  // but sell my USDT" at all. The primary surface was a dead end for the
  // feature's whole point.

  if (focused.isNotEmpty && hasFocused) {
    prefs.sort((a, b) {
      if (a.currency == focused) return -1;
      if (b.currency == focused) return 1;
      return a.currency.compareTo(b.currency);
    });
  }

  // NOTHING TO DIFFERENTIATE, NOTHING TO SHOW.
  //
  // Per-coin exists to say "keep my BTC but sell my USDT". When the policy
  // enumerates FEWER THAN TWO sellable coins there is no such sentence to
  // write — the one coin is already answered by the default above — so the
  // section was pure confusion on a screen a customer visits once. Reported
  // as "what's this per coin doing there?".
  //
  // A non-enumerable policy ('all' / 'stablecoins') keeps it: the server knows
  // of more coins than the app can list, and an override is the only way to
  // single one out.
  final enumerable = state.policy?.assetMode == 'selected';
  if (enumerable &&
      state.routableAssets.length < 2 &&
      prefs.isEmpty &&
      !(focused.isNotEmpty && !hasFocused)) {
    return const [];
  }

  return [
    _SectionLabel('Per coin'),
    SizedBox(height: 4.h),
    // WHY A PERSON WOULD WANT THIS, before the control that does it. The
    // section used to be a bare label over a purple link, which told a
    // customer what it was called and nothing about what it was for.
    Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        'Optional. Everything follows the answer above unless you give one '
        'coin its own. For example, sell USDT to your bank but keep USDC as '
        'crypto.',
        style: GoogleFonts.inter(fontSize: 11.sp, height: 1.45, color: _sub),
      ),
    ),
    // A coin with no override of its own, shown so it CAN be given one. It
    // follows the default until then, which is what the row says.
    if (focused.isNotEmpty && !hasFocused) _NewAssetRow(currency: focused),
    ...prefs.map((p) => _AssetRow(pref: p)),
    _AddCoinOverride(alreadySet: prefs.map((p) => p.currency).toSet()),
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
        subtitle: 'Follows your default: '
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

/// The way to give one coin its own answer, from this screen.
///
/// WHY IT IS HERE AND NOT ONLY ON THE DEPOSIT SHEET. Setting a rule beside a
/// coin's deposit address is the natural moment, and that path works — but it
/// is not the only moment. A customer who has decided "sell my USDT, keep my
/// BTC" opens this screen to do it, and before this there was nothing to tap:
/// the per-coin section only ever listed overrides that already existed.
class _AddCoinOverride extends StatelessWidget {
  const _AddCoinOverride({required this.alreadySet});
  final Set<String> alreadySet;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DepositRoutingCubit>().state;
    // Only coins the operator's policy will actually sell. Offering one it
    // excludes would let the customer set a rule that silently does nothing —
    // and they would have no way to tell the difference.
    final choices = state.routableAssets
        .where((c) => !alreadySet.contains(c))
        .toList()
      ..sort();

    // When the policy is not an enumerable list ('all' or 'stablecoins') the
    // app cannot name the coins — only the server knows which qualify. Point
    // at the path that always works rather than inventing a list.
    if (choices.isEmpty) {
      final why = state.policy?.assetMode == 'selected'
          ? 'Every coin set up for automatic selling already has its own answer.'
          : 'To give one coin a different answer, open that coin and tap '
              '“When it arrives”.';
      return Padding(
        padding: EdgeInsets.only(top: 4.h),
        child: Text(why,
            style:
                GoogleFonts.inter(fontSize: 11.sp, height: 1.4, color: _sub)),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: TextButton(
        onPressed: state.saving ? null : () => _pickCoin(context, choices),
        child: Text('Set one coin differently',
            style: GoogleFonts.inter(fontSize: 12.sp)),
      ),
    );
  }
}

/// Asks which coin, then hands straight to the same three-way card by
/// focusing it — so there is ONE place a per-coin answer is chosen, not two.
Future<void> _pickCoin(BuildContext context, List<String> choices) async {
  final picked = await showAppBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => Container(
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Which coin?',
              style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          SizedBox(height: 4.h),
          Text(
              'Only coins set up for automatic selling are listed. Anything '
              'else always stays as crypto.',
              style:
                  GoogleFonts.inter(fontSize: 11.sp, height: 1.4, color: _sub)),
          SizedBox(height: 14.h),
          ...choices.map((c) => InkWell(
                onTap: () => Navigator.of(sheetCtx).pop(c),
                borderRadius: BorderRadius.circular(10.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 11.h),
                  child: Row(children: [
                    Text(c.toUpperCase(),
                        style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    const Spacer(),
                    Icon(Icons.chevron_right_rounded,
                        size: 20.sp, color: Colors.white38),
                  ]),
                ),
              )),
        ],
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  // Re-enter THIS screen focused on the coin, so the three-way card is the
  // single place a per-coin answer is made. Duplicating the three choices in
  // this sheet would be a second copy of the control that decides where
  // somebody's money goes.
  //
  // Read the cubit BEFORE the push: this screen is what gets covered, so after
  // the await its own BuildContext may be the one being disposed.
  final cubit = context.read<DepositRoutingCubit>();
  await Get.to(() => DepositRoutingScreen(focusCurrency: picked));

  // RELOAD ON RETURN, or the screen underneath still shows the list from
  // before. The customer sets an override on the focused screen, pops back,
  // and the per-coin section they were just looking at does not mention the
  // coin they just set — which reads as the save having failed, on the one
  // control that decides where their money goes. The stacked screen has its
  // own cubit, so nothing tells this one anything changed.
  if (!cubit.isClosed) await cubit.load();
}

/// Every account the customer has already added BY NUMBER, de-duplicated.
///
/// Read from their own stored preferences — the '*' default and any per-asset
/// override — because that is the only place a typed destination is kept. It
/// means an account added once is offered as a tile next time instead of being
/// retyped from memory, which is what the destination sheet was reported for.
///
/// Deliberately NOT the saved-payee book: those are people the customer SENDS
/// money to. This is a standing instruction for money arriving, so putting a
/// friend's account one tap from becoming the permanent destination would be a
/// hazard dressed as a convenience.
List<DepositDestinationChoice> typedDestinationsOf(DepositRoutingState state) {
  final out = <String, DepositDestinationChoice>{};
  for (final pref in [
    if (state.defaultPref != null) state.defaultPref!,
    ...state.assetPrefs,
  ]) {
    if (pref.destinationKind != 'nuban') continue;
    final number = pref.accountNumber.trim();
    if (number.isEmpty || pref.bankCode.trim().isEmpty) continue;
    // Keyed by number, so the same account set for two assets appears once.
    out.putIfAbsent(
      number,
      () => DepositDestinationChoice.typed(
        bankCode: pref.bankCode.trim(),
        accountNumber: number,
        accountName: pref.accountName.trim(),
        displayBank: _bankNameOf(pref),
        displayNumber: maskAccountNumber(number),
      ),
    );
  }
  return out.values.toList(growable: false);
}

/// The destination in force for the DEFAULT instruction, so the sheet can tick
/// it. Null when nothing is set or the mode does not send money to a bank.
DepositDestinationChoice? selectedDestinationOf(DepositRoutingState state) {
  final pref = state.defaultPref;
  if (pref == null || pref.mode != 'bank') return null;
  if (pref.destinationKind == 'linked' &&
      pref.linkedAccountId.trim().isNotEmpty) {
    return DepositDestinationChoice.linked(
      linkedAccountId: pref.linkedAccountId.trim(),
      accountName: pref.accountName.trim(),
      displayBank: _bankNameOf(pref),
      displayNumber: maskAccountNumber(pref.accountNumber.trim()),
    );
  }
  if (pref.destinationKind == 'nuban' && pref.accountNumber.trim().isNotEmpty) {
    return DepositDestinationChoice.typed(
      bankCode: pref.bankCode.trim(),
      accountNumber: pref.accountNumber.trim(),
      accountName: pref.accountName.trim(),
      displayBank: _bankNameOf(pref),
      displayNumber: maskAccountNumber(pref.accountNumber.trim()),
    );
  }
  return null;
}

/// The bank's NAME for a stored destination.
///
/// DepositRoutingPref carries bank_code and no bank name — the server stores
/// the code because that is what the payout rail needs, and adding a display
/// name to the proto is a contract change needing approval (root CLAUDE.md
/// §9). So the name is resolved on this side from the bundled catalogue, using
/// the same helper receipts already use for exactly this reason: 28 of 69
/// production transfers carry a code and no name, and a bare "057" is not a
/// bank a customer can recognise.
///
/// Falls back to the holder's own name rather than echoing the digits, because
/// a code the catalogue cannot name is better shown as nothing than as a
/// number with no meaning to the reader.
String _bankNameOf(DepositRoutingPref pref) {
  final resolved = TransferMetadataKeys.bankNameForCode(pref.bankCode.trim());
  return (resolved ?? '').trim();
}

/// WHAT ACTUALLY HAPPENS WHEN A DEPOSIT ARRIVES, as numbered steps.
///
/// Reported as "the flow step by step … isn't working": the screen explained
/// the POLICY (floors, ceilings, the daily limit) in a block of prose and
/// never once described the journey the money takes. A customer choosing
/// between three options could read every sentence on the page and still not
/// know whether a fee came off, or where the naira ended up.
///
/// So this states the sequence, and it is derived from the instruction
/// currently in force rather than being generic copy — the steps CHANGE with
/// the mode, which is what makes it a preview of the customer's own setting
/// instead of a help article. Selling has a fee step and keeping does not;
/// saying so in the same list is how the trade-off becomes visible at the
/// moment it is being chosen.
class _WhatHappens extends StatelessWidget {
  const _WhatHappens({required this.state});
  final DepositRoutingState state;

  @override
  Widget build(BuildContext context) {
    final mode = state.defaultPref?.mode ?? 'hold';
    final coins = state.routableAssets.isEmpty
        ? 'A coin'
        : state.routableAssets.map((c) => c.toUpperCase()).join(' or ');

    final steps = <String>[];
    switch (mode) {
      case 'wallet':
        steps.addAll([
          '$coins arrives in your crypto wallet.',
          'We sell it straight away at the rate at that moment.',
          'The naira lands in your Lazervault wallet, ready to spend. '
              'There is no transfer fee.',
        ]);
        break;
      case 'bank':
        final dest = selectedDestinationOf(state);
        steps.addAll([
          '$coins arrives in your crypto wallet.',
          'We sell it straight away at the rate at that moment.',
          'The transfer fee comes off the naira, never from your balance.',
          dest == null
              ? 'The rest is transferred to the bank account you choose below.'
              : 'The rest is transferred to ${dest.displayBank.isNotEmpty ? dest.displayBank : 'your bank'} '
                  '${dest.displayNumber}.',
        ]);
        break;
      default:
        steps.addAll([
          '$coins arrives in your crypto wallet.',
          'It stays there as crypto. Nothing is sold and nothing is sent.',
          'You can still sell or withdraw it yourself whenever you want.',
        ]);
    }

    // THE HONEST FOOTNOTE. Every mode above can end early, and a customer who
    // is only told the happy path will read a legitimate outcome as a fault.
    final caveat = mode == 'hold'
        ? null
        : 'If a deposit falls outside the limits below, or the sale or '
            'transfer cannot complete, the money stays with you, as crypto or '
            'as naira in your Lazervault wallet, and we tell you why.';

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What happens when a deposit arrives',
              style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          SizedBox(height: 10.h),
          for (var i = 0; i < steps.length; i++) ...[
            _step(i + 1, steps[i], isLast: i == steps.length - 1),
          ],
          if (caveat != null) ...[
            SizedBox(height: 10.h),
            Text(caveat,
                style: GoogleFonts.inter(
                    fontSize: 11.sp, height: 1.45, color: _sub)),
          ],
        ],
      ),
    );
  }

  Widget _step(int n, String text, {required bool isLast}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20.w,
            height: 20.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Text('$n',
                style: GoogleFonts.inter(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(text,
                style: GoogleFonts.inter(
                    fontSize: 12.sp, height: 1.45, color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
