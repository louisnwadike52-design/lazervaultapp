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
      busy: state.savingFor(DepositRoutingCubit.globalCurrency),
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

/// One coin's own routing card.
///
/// Shows the answer IN FORCE for the coin: its own override when it has one,
/// otherwise the every-coin default it inherits (with the inherited option
/// selected and a note that it is following the default). So a coin's current
/// behaviour is never left blank — the reported "clicking does nothing" was in
/// part a card that showed no selection at all and gave no saving feedback.
class _PerCoinRow extends StatelessWidget {
  const _PerCoinRow({required this.currency});
  final String currency;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DepositRoutingCubit>().state;
    final cur = currency.toLowerCase();

    DepositRoutingPref? override;
    for (final p in state.assetPrefs) {
      if (p.currency.toLowerCase() == cur) {
        override = p;
        break;
      }
    }
    final hasOverride = override != null;
    final effectiveMode =
        override?.mode ?? (state.defaultPref?.mode ?? 'hold');

    // AN INERT OVERRIDE IS SAID TO BE INERT: the server stores a per-coin
    // answer for any symbol (so it can be set before the operator enables that
    // coin), but a coin the policy currently excludes does nothing — rendering
    // it like a live one would claim a sale that will not happen.
    final inert = effectiveMode != 'hold' && !state.routableAssetsCover(cur);

    final subtitle = hasOverride
        ? [
            _describe(override),
            if (inert)
              '${currency.toUpperCase()} is not set up for automatic selling '
                  'at the moment, so it stays as crypto until that changes.',
          ].join(' ')
        : 'Follows your every-coin answer: ${_defaultShort(state)}';

    final cubit = context.read<DepositRoutingCubit>();
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: _RoutingCard(
        title: currency.toUpperCase(),
        subtitle: subtitle,
        saving: state.saving,
        busy: state.savingFor(cur),
        mode: effectiveMode,
        inherited: !hasOverride,
        onKeep: () => cubit.holdInWallet(cur),
        onKeepInLazervault: () => _sellToLazervaultWallet(context, cur),
        onSendToBank: () => _chooseAndSave(context, state, cur),
        // Only a coin with its OWN answer can be sent back to the default.
        onFollowDefault:
            hasOverride ? () => cubit.clearAssetOverride(cur) : null,
      ),
    );
  }
}

/// A short phrase for where the every-coin default currently sends a deposit,
/// for the "follows your every-coin answer: …" line on an inheriting card.
String _defaultShort(DepositRoutingState state) {
  switch (state.defaultPref?.mode) {
    case 'wallet':
      return 'sold into your Lazervault wallet.';
    case 'bank':
      return 'sold and sent to your bank.';
    default:
      return 'kept in your crypto wallet.';
  }
}

/// One instruction, with the two answers side by side.
class _RoutingCard extends StatelessWidget {
  const _RoutingCard({
    required this.title,
    required this.subtitle,
    required this.saving,
    required this.busy,
    required this.mode,
    required this.onKeep,
    required this.onKeepInLazervault,
    required this.onSendToBank,
    this.inherited = false,
    this.onFollowDefault,
  });

  final String title;
  final String subtitle;

  /// A write is in flight ANYWHERE on the screen — every card's options are
  /// disabled so a second write cannot race the first (the cubit refuses it
  /// too, but a dead-looking tap is worse than a disabled one).
  final bool saving;

  /// THIS card is the one being written — show the spinner here, so the
  /// customer sees which choice is saving instead of a still screen.
  final bool busy;

  /// This card has no answer of its own and is showing the one it inherits from
  /// the every-coin default. The selected option is the inherited one, so a tap
  /// that matches it still writes an explicit override (makes it this coin's own).
  final bool inherited;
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
              // The loader lives on the saving card itself, so the customer can
              // see the choice they tapped is being written.
              if (busy)
                SizedBox(
                  width: 15.sp,
                  height: 15.sp,
                  child: const CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white70),
                )
              else if (onFollowDefault != null)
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
    // Pre-select THIS coin's destination (its own, or the default it inherits),
    // not always the default's.
    selected: selectedDestinationOf(state, currency),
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
                    Text(depositRoutingOutcome(r),
                        style: GoogleFonts.inter(
                            fontSize: 12.sp, height: 1.45, color: _sub)),
                    if (depositRoutingRate(r) != null) ...[
                      SizedBox(height: 4.h),
                      Text(depositRoutingRate(r)!,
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

/// The per-coin section: one card per coin, each showing the answer in force
/// for it (its own override, or the inherited every-coin default). The focused
/// coin — the one whose deposit sheet sent the customer here — is placed FIRST.
///
/// There is no "set one coin differently" link any more: every coin the policy
/// will sell is already listed as its own card, so a coin is set in place, one
/// tap, rather than through a picker that duplicated the three-way control.
List<Widget> _perCoinSection(DepositRoutingState state, String? focus) {
  final focused = (focus ?? '').trim().toLowerCase();
  final enumerable = state.policy?.assetMode == 'selected';

  // Which coins get a card: the operator's sellable coins when the policy
  // names them, every coin that already has an override, and the coin the
  // customer arrived to set. A non-enumerable policy ('all'/'stablecoins')
  // names no finite list, so there it is the overrides plus the focused coin
  // only — a brand-new coin is given its answer from its own deposit sheet.
  final coins = <String>{};
  if (enumerable) coins.addAll(state.routableAssets);
  coins.addAll(state.assetPrefs.map((p) => p.currency.toLowerCase()));
  if (focused.isNotEmpty) coins.add(focused);

  final ordered = coins.where((c) => c.isNotEmpty).toList()
    ..sort((a, b) {
      if (a == focused) return -1;
      if (b == focused) return 1;
      return a.compareTo(b);
    });

  // Nothing to single out: the policy names no sellable coin and none is set.
  // The every-coin default below already answers the only case there is.
  if (ordered.isEmpty) return const [];

  return [
    _SectionLabel('Per coin'),
    SizedBox(height: 4.h),
    Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        'Each coin follows your every-coin answer below unless you set it '
        'here. For example, sell USDT to your bank but keep USDC as crypto.',
        style: GoogleFonts.inter(fontSize: 11.sp, height: 1.45, color: _sub),
      ),
    ),
    ...ordered.map((c) => _PerCoinRow(currency: c)),
    SizedBox(height: 20.h),
  ];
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

/// The bank destination the sheet should tick when editing [currency].
///
/// Editing a specific coin pre-selects that coin's OWN bank destination when it
/// has one, otherwise the every-coin default it currently inherits — so the
/// sheet opens on the account actually in force for this coin, not always the
/// default's. Null when the resolved instruction is not a bank payout.
DepositDestinationChoice? selectedDestinationOf(DepositRoutingState state,
    [String currency = DepositRoutingCubit.globalCurrency]) {
  final pref = _ownBankPrefFor(state, currency) ??
      (state.defaultPref?.mode == 'bank' ? state.defaultPref : null);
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

/// A coin's OWN bank override (never the inherited default). Null for the '*'
/// row, which has no "own", and for a coin with no bank override of its own.
DepositRoutingPref? _ownBankPrefFor(DepositRoutingState state, String currency) {
  final cur = currency.trim().toLowerCase();
  if (cur.isEmpty || cur == DepositRoutingCubit.globalCurrency) return null;
  for (final p in state.assetPrefs) {
    if (p.currency.toLowerCase() == cur && p.mode == 'bank') return p;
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
