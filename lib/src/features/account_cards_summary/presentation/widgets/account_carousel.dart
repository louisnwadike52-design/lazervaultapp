import 'dart:async';
import 'package:lazervault/core/utils/currency_utils.dart';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/services/panic_balance_service.dart';
import 'package:lazervault/core/services/account_manager.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/src/features/account_cards_summary/domain/entities/account_summary_entity.dart';
import 'package:lazervault/src/features/account_cards_summary/cubit/account_cards_summary_cubit.dart';
import 'package:lazervault/src/features/account_cards_summary/cubit/balance_websocket_cubit.dart';
import 'package:lazervault/src/features/account_cards_summary/services/balance_websocket_service.dart';
import 'package:flutter/services.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_state.dart';
import 'package:lazervault/src/features/account_cards_summary/presentation/widgets/animated_balance_counter.dart';
import 'package:lazervault/src/features/family_account/presentation/cubit/family_account_cubit.dart';
import 'package:lazervault/src/features/family_account/presentation/cubit/family_account_state.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';
import 'package:lazervault/src/features/fcy_account/data/fcy_capabilities.dart';
import 'package:lazervault/core/config/locale_gating.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';
part 'account_carousel_widgets.dart';

class AccountCarousel extends StatefulWidget {
  final List<AccountSummaryEntity> accountSummaries;
  final OnShowDetailsCallback onShowDetails; // Callback to show bottom sheet
  /// Compact (Showcase/advert) layout — trims the card + indicator gap a little
  /// so the adverts carousel below stays above the fold. The card content sits
  /// between two Spacers, so the shorter height only tightens the slack; no
  /// distortion or overflow of the label/balance/action rows.
  final bool compact;

  const AccountCarousel({
    super.key,
    required this.accountSummaries,
    required this.onShowDetails,
    this.compact = false,
  });

  @override
  State<AccountCarousel> createState() => _AccountCarouselState();
}

class _AccountCarouselState extends State<AccountCarousel> {
  int _currentIndex = 0;
  final AccountManager _accountManager = serviceLocator<AccountManager>();
  // Panic Balance — when its decoy is active, the DISPLAYED balance is replaced
  // with the decoy amount. Real values (_getAvailableBalance) are untouched.
  final PanicBalanceService _panic = serviceLocator<PanicBalanceService>();

  // Panic toggle plays a SNAPPY roll (both directions) — distinct from the slow
  // 3s dashboard/credit reveal AND from the instant snap used on login. It is
  // armed ONLY by the user gesture (_onPanicChanged), so a login-time decoy
  // load or a real credit/debit is unaffected. Disarmed once the roll finishes.
  static const Duration _kPanicRollDuration = Duration(milliseconds: 900);
  bool _panicRolling = false;
  Timer? _panicRollTimer;

  /// Account ids whose balance the user has hidden on this device.
  ///
  /// Held in memory and mirrored to prefs so a toggle is instant. Reading the
  /// store on every rebuild would put a synchronous preference lookup inside
  /// the build of an animating card.
  Set<String> _hiddenBalances = <String>{};
  String _balanceUid = '';

  // Store cubit reference early to avoid context.read() in delayed callbacks
  // (accessing context after Element is defunct causes crashes)
  late final AccountCardsSummaryCubit _cubit;

  // Track real-time balance updates per account
  final Map<String, double> _realtimeBalances = {};

  // Pending balance updates to apply when dashboard becomes visible (from→to for two-phase animation)
  final Map<String, ({double from, double to})> _pendingBalanceUpdates = {};

  // Track which accounts are currently animating a balance update (for "Updating..." indicator)
  final Set<String> _animatingAccounts = {};

  // Last WebSocket event this carousel already animated. Used to de-dupe
  // so a single money-in event animates exactly once even though the
  // BlocListener can be invoked again on unrelated rebuilds. Replaces the
  // old shared BalanceWebSocketCubit.clearLastUpdate() consumption, which
  // raced with the dashboard listener and could swallow the event before
  // the carousel ever saw it.
  BalanceUpdateEvent? _lastAnimatedEvent;

  // Per-account trend period — controls the rolling window the
  // dashboard percentage chip is computed against (day / week / month /
  // year). Stored client-side because the API returns the trend itself
  // already; this state just tells the UI which window the user
  // picked, so subsequent fetches request the matching window.
  // Defaults to month (matches the existing API default).
  final Map<String, _TrendPeriod> _trendPeriodByAccount = {};

  // Whether we're currently resolving a family account ID for setup navigation
  bool _isResolvingFamilyId = false;

  /// Drives the slider when the active account is changed by something OTHER
  /// than a swipe. `initialPage` only applies to the slider's FIRST build, so
  /// without a controller there is no way to move it afterwards.
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  /// The active account id this carousel has already followed.
  ///
  /// accountIdStream is a BehaviorSubject with no `distinct()` — the auto
  /// selector re-asserts the same id on every refresh — so without this the
  /// carousel would re-animate to the card it is already showing.
  String? _followedAccountId;

  StreamSubscription<String?>? _activeAccountSub;
  // Helper to convert currency code to symbol
  /// Delegates to the shared resolver.
  ///
  /// This was a local switch whose DEFAULT was a dollar sign, so any currency
  /// string it did not match EXACTLY — a lowercase code, a display name like
  /// 'Nigerian Naira', an empty value — rendered a naira amount as DOLLARS.
  /// CurrencyUtils normalises first and falls back to the CODE, so an
  /// unrecognised currency is labelled, never mislabelled as another one.
  String _getCurrencySymbol(String currency) =>
      CurrencyUtils.getSymbol(currency);

  /// Format balance with comma separators and 2 decimal places
  /// Returns a clearing time estimate string for pending deposits.
  /// Uses the backend-provided [clearingEstimate] when available,
  /// otherwise falls back to a generic "Clearing in progress" message.
  String _getClearingTimeEstimate(AccountSummaryEntity account) {
    if (account.clearingEstimate != null &&
        account.clearingEstimate!.isNotEmpty) {
      return account.clearingEstimate!;
    }
    return 'Clearing in progress';
  }

  /// Render an account number as masked display: keep the last 4 digits
  /// visible, replace everything else with a single bullet run (no
  /// 4-4-4 card-PIN spacing — this is an account number, not a card).
  /// Falls back to the raw value if it's already ≤4 chars.
  String _maskAccountNumber(String raw) {
    // Not-yet-provisioned VA: show an asterisk placeholder that occupies the
    // account-number space (never blank, never '?').
    if (raw.isEmpty) return '**** **** **';
    if (raw.length <= 4) return raw;
    final hiddenCount = raw.length - 4;
    final visibleTail = raw.substring(raw.length - 4);
    return '${'•' * hiddenCount}$visibleTail';
  }

  String _formatBalance(double amount) {
    final isNegative = amount < 0;
    final parts = amount.abs().toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts[1];
    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buffer.write(',');
      buffer.write(intPart[i]);
    }
    return '${isNegative ? '-' : ''}${buffer.toString()}.$decPart';
  }

  @override
  void initState() {
    super.initState();
    // Capture cubit reference now while context is guaranteed valid.
    // This avoids context.read() in Future.delayed callbacks where the
    // Element may already be defunct.
    _cubit = context.read<AccountCardsSummaryCubit>();
    // Initialize carousel to show the active account if one is selected
    _initializeCarouselPosition();
    // Set the first account as active if none is selected
    _initializeActiveAccount();
    // Check if the cubit has pending WebSocket animations to play
    // (e.g., when dashboard is rebuilt via Get.offAllNamed after a transfer)
    _checkForPendingAnimation();
    // Re-render when the panic decoy is toggled (shake / long-press) or edited.
    _panic.addListener(_onPanicChanged);
    // FOLLOW AN ACTIVE ACCOUNT CHOSEN ELSEWHERE.
    //
    // _initializeCarouselPosition runs once, in initState, so the slider only
    // ever honoured the selection that existed when the dashboard was built.
    // Switching region re-selects the active account (the cards cubit picks the
    // wallet in the new currency) and the carousel stayed on the card it was
    // on — a Personal Naira card on screen while the services grid, the
    // transaction list and every account-scoped fetch had moved to another
    // wallet entirely. That divergence is the "switching currency and back
    // messes things up" report.
    _followedAccountId = _accountManager.activeAccountId;
    _activeAccountSub = _accountManager.accountIdStream.listen(_followActive);
  }

  /// Move to the card for [id] when the active account was set from outside.
  void _followActive(String? id) {
    if (!mounted || id == null || id.isEmpty) return;
    if (id == _followedAccountId) return;
    final index = widget.accountSummaries
        .indexWhere((a) => a.spendingAccountId == id || a.id == id);
    // An id that is not in the list is NOT followed — and deliberately not
    // corrected to card 0 either. Mid-refresh the summaries and the selection
    // can disagree for a frame; snapping the carousel on that would move the
    // user's card for no reason they can see.
    if (index < 0 || index == _currentIndex) {
      _followedAccountId = id;
      return;
    }
    _followedAccountId = id;
    setState(() => _currentIndex = index);
    _carouselController.animateToPage(index);
    // The slider's own onPageChanged fires from the animation and would set the
    // active account again (same id — harmless), but the flags are mirrored
    // here too so they are right even if the animation is cut short.
    final active = widget.accountSummaries[index];
    _accountManager.setActiveAccountFrozen(active.isFrozen);
    _accountManager.setActiveFamilyContext(
      isFamily: active.isFamilyAccount,
      fundMode: active.fundDistributionMode,
    );
  }

  void _onPanicChanged() {
    if (!mounted) return;
    // Arm the snappy roll so the balance ANIMATES on BOTH main→panic and
    // panic→main (a plain toggle used to snap straight into the decoy). Disarm
    // shortly after the roll completes so the next real credit/debit falls back
    // to the normal 3s reveal.
    setState(() => _panicRolling = true);
    _panicRollTimer?.cancel();
    _panicRollTimer = Timer(
      _kPanicRollDuration + const Duration(milliseconds: 150),
      () {
        if (mounted) setState(() => _panicRolling = false);
      },
    );
  }

  @override
  void dispose() {
    _panicRollTimer?.cancel();
    _activeAccountSub?.cancel();
    _panic.removeListener(_onPanicChanged);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // SYNCHRONOUS, and deliberately not a post-frame callback.
    //
    // main() awaits FeatureFlags.init() before the first frame, so the prefs
    // are already in memory and this is a map lookup. Loading after the first
    // paint instead meant a card the user had hidden rendered its REAL balance
    // for a frame before blanking — a visible flash of the exact number they
    // asked us not to show, on every single launch.
    _syncHiddenBalancesForCurrentUser();
  }

  /// Re-reads the hidden set when the signed-in user changes.
  ///
  /// Cheap and idempotent: it early-returns unless the uid actually moved.
  /// Without it a user switch would keep the previous person's hidden cards on
  /// screen and, worse, write this user's toggles under the old uid's key.
  void _syncHiddenBalancesForCurrentUser() {
    final auth = context.read<AuthenticationCubit>().state;
    final uid = switch (auth) {
      AuthenticationSuccess s => s.profile.user.id,
      AuthenticationAuthenticated s => s.profile.user.id,
      _ => '',
    };
    if (uid == _balanceUid) return;
    _balanceUid = uid;
    _hiddenBalances =
        uid.isEmpty ? <String>{} : FeatureFlags.hiddenBalanceAccounts(uid);
  }

  bool _isHidden(String accountId) => _hiddenBalances.contains(accountId);

  /// The balance as the card should show it: masked when hidden, otherwise the
  /// live (or decoy) counter.
  ///
  /// Shared by all three card variants — standard, group/family and business —
  /// because a toggle that only blanked one of them would be trivially
  /// defeated by swiping to the next card. The existing panic-decoy comments
  /// in this file make the same point about not letting any wallet leak the
  /// real balance.
  Widget _balanceOrMask(
    AccountSummaryEntity account,
    String currencySymbol,
    double fontSize,
  ) {
    if (_isHidden(account.id)) {
      // Keeps the currency symbol and the type scale so the card holds its
      // shape; a shorter, lighter placeholder made the row jump on toggle.
      return Text(
        '$currencySymbol ••••••',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
        ),
      );
    }
    return CompactAnimatedBalance(
      key: ValueKey<String>('acct-balance-${account.id}'),
      identity: account.id,
      balance: _displayBalance(account),
      currencySymbol: currencySymbol,
      fontSize: fontSize,
      color: Colors.white,
      // A real balance change rolls for two seconds, starting at once, from
      // whatever the card is showing to the latest confirmed value.
      duration:
          _panicRolling ? _kPanicRollDuration : const Duration(seconds: 2),
      startDelay: Duration.zero,
      enableSound: _panic.soundEnabled,
      enableVibration: _panic.vibrationEnabled,
      // Panic decoy shows instantly (no roll/countdown).
      animate: _panicRolling || !_panic.isCamouflageOn,
    );
  }

  /// The "Family pool" line under the headline, on allocation-mode accounts.
  ///
  /// Shown ONLY when the member has their own allocation, because only then is
  /// the headline something other than the pool. It is deliberately quiet: the
  /// member's spendable figure is the one that matters to them, and the pool is
  /// context, not a second balance they can spend.
  ///
  /// Hidden while balances are masked or panic camouflage is on — a second
  /// real figure beside a hidden one defeats both.
  Widget _familyPoolLine(AccountSummaryEntity account, String currencySymbol) {
    if (!account.isFamilyAccount) return const SizedBox.shrink();
    if (account.fundDistributionMode == 'shared_pool') {
      return const SizedBox.shrink();
    }
    final allocated = account.memberAllocatedBalance;
    if (allocated == null) return const SizedBox.shrink();
    if (_isHidden(account.id) || _panic.isCamouflageOn) {
      return const SizedBox.shrink();
    }
    final pool = account.familyTotalBalance ?? 0;
    if (pool <= 0) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: 2.h),
      child: Text(
        'Your allocation · Family pool $currencySymbol${_formatBalance(pool)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.65),
          fontSize: 10.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// Hides or reveals one account's balance and remembers the choice.
  ///
  /// Optimistic: the card flips immediately and the preference write follows.
  /// A failed write costs the user the setting on next launch, which is far
  /// cheaper than a toggle that visibly lags behind the tap.
  Future<void> _toggleBalanceVisibility(String accountId) async {
    if (_balanceUid.isEmpty) return;
    setState(() {
      if (_hiddenBalances.contains(accountId)) {
        _hiddenBalances = {..._hiddenBalances}..remove(accountId);
      } else {
        _hiddenBalances = {..._hiddenBalances}..add(accountId);
      }
    });
    HapticFeedback.selectionClick();
    await FeatureFlags.toggleBalanceHidden(_balanceUid, accountId);
  }

  /// Balance to DISPLAY: the decoy amount when the panic camouflage is on, else
  /// the real available balance. Display-only — never used for transactions.
  double _displayBalance(AccountSummaryEntity account) {
    if (_panic.isCamouflageOn) return _panic.decoyAmount;
    return _getAvailableBalance(account);
  }

  @override
  void didUpdateWidget(AccountCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Clamp _currentIndex when item count shrinks (e.g., an account is removed).
    if (_currentIndex >= _totalItemCount && _totalItemCount > 0) {
      _currentIndex = _totalItemCount - 1;
    }
    // Summaries refreshed (e.g. a freeze/unfreeze from the details sheet) — keep
    // the global active-frozen flag current so service tiles gate correctly.
    //
    // Re-check the active account FIRST. A selection made while this carousel
    // had no row to match it against (the auto-select that fires with the
    // cached rows, before the fetch lands) would otherwise never be followed,
    // and _syncActiveFrozenFlag would then publish the VISIBLE card's flags
    // over it — mirroring the wrong account's freeze/family state.
    if (!identical(oldWidget.accountSummaries, widget.accountSummaries)) {
      final active = _accountManager.activeAccountId;
      if (active != null && active.isNotEmpty) {
        final index = widget.accountSummaries
            .indexWhere((a) => a.spendingAccountId == active || a.id == active);
        if (index >= 0 && index != _currentIndex) {
          _followedAccountId = active;
          _currentIndex = index;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _carouselController.animateToPage(index);
          });
        }
      }
    }
    _syncActiveFrozenFlag();
  }

  /// Reads cubit tracking maps for unconsumed WebSocket updates and plays
  /// a two-phase animation: show old balance → animate to new balance.
  void _checkForPendingAnimation() {
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      final animations = _cubit.getPendingAnimations();
      if (animations.isEmpty) return;

      // Phase 1: Set _realtimeBalances to "from" values (shows old balance)
      setState(() {
        for (final entry in animations.entries) {
          _realtimeBalances[entry.key] = entry.value.from;
        }
      });

      // Phase 2: After a short delay, set "to" values (triggers CompactAnimatedBalance animation)
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() {
          for (final entry in animations.entries) {
            _realtimeBalances[entry.key] = entry.value.to;
            _animatingAccounts.add(entry.key);
          }
        });

        // After animation completes (~3s duration), consume the update so entities reflect reality
        Future.delayed(const Duration(seconds: 3), () {
          if (!mounted) return;
          setState(() {
            _animatingAccounts.removeAll(animations.keys);
          });
          _cubit.markBalanceUpdateConsumed();
        });
      });
    });
  }

  /// Initialize carousel position to show the currently active account
  void _initializeCarouselPosition() {
    if (_accountManager.hasActiveAccount &&
        widget.accountSummaries.isNotEmpty) {
      final activeId = _accountManager.activeAccountId;
      final index = widget.accountSummaries.indexWhere(
          (a) => a.id == activeId || a.spendingAccountId == activeId);
      if (index >= 0) {
        _currentIndex = index;
      }
    }
  }

  Future<void> _initializeActiveAccount() async {
    if (!_accountManager.hasActiveAccount &&
        widget.accountSummaries.isNotEmpty) {
      // Set the first account as active by default (spending id so a family
      // card resolves to its real-money virtual account).
      _accountManager
          .setActiveAccount(widget.accountSummaries.first.spendingAccountId);
    }
    _syncActiveFrozenFlag();
  }

  /// Mirror the CURRENTLY-VISIBLE (active) account's freeze state onto the
  /// global AccountManager flag so money-moving service tiles can pre-empt a
  /// frozen account anywhere (grid + "View all" sheet). Called on init, on
  /// swipe, and when summaries refresh (so a freeze/unfreeze reflects live).
  void _syncActiveFrozenFlag() {
    if (widget.accountSummaries.isEmpty) {
      _accountManager.setActiveAccountFrozen(false);
      _accountManager.setActiveFamilyContext(isFamily: false);
      return;
    }
    // Mirror the flags of the ACTIVE account, resolving it the same way every
    // other reader does (spending id, then row id), and only fall back to the
    // visible card when the selection cannot be resolved at all. Keying this
    // off _currentIndex alone published the visible card's freeze/family state
    // whenever the two had diverged — which is precisely the state these flags
    // exist to describe correctly.
    var idx = -1;
    final activeId = _accountManager.activeAccountId;
    if (activeId != null && activeId.isNotEmpty) {
      idx = widget.accountSummaries.indexWhere(
          (a) => a.spendingAccountId == activeId || a.id == activeId);
    }
    if (idx < 0) {
      idx = _currentIndex >= 0 && _currentIndex < widget.accountSummaries.length
          ? _currentIndex
          : 0;
    }
    final active = widget.accountSummaries[idx];
    _accountManager.setActiveAccountFrozen(active.isFrozen);
    // Same mirror, for the same reason: a refusal dialog opened from a screen
    // without the summaries cubit still has to know whether it is explaining a
    // family allowance or an ordinary wallet.
    _accountManager.setActiveFamilyContext(
      isFamily: active.isFamilyAccount,
      fundMode: active.fundDistributionMode,
    );
  }

  /// Called when user swipes the carousel - automatically sets active account
  void _onPageChanged(int index, CarouselPageChangedReason reason) {
    setState(() {
      _currentIndex = index;
    });

    // Skip setting active account when on the "+" add card (last index).
    // Use spendingAccountId so a family card activates its real-money virtual
    // account (the pool) — that's the source the payments path debits + limits.
    if (widget.accountSummaries.isNotEmpty &&
        index < widget.accountSummaries.length) {
      final active = widget.accountSummaries[index];
      _followedAccountId = active.spendingAccountId;
      _accountManager.setActiveAccount(active.spendingAccountId);
      // Keep the global frozen flag aligned with the newly-active account.
      _accountManager.setActiveAccountFrozen(active.isFrozen);
      _accountManager.setActiveFamilyContext(
        isFamily: active.isFamilyAccount,
        fundMode: active.fundDistributionMode,
      );
    }
  }

  int get _totalItemCount => widget.accountSummaries.length;

  @override
  Widget build(BuildContext context) {
    // Apply any buffered balance updates now that we're building (visible)
    if (_pendingBalanceUpdates.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _applyPendingUpdates();
      });
    }

    if (widget.accountSummaries.isEmpty) {
      return SizedBox(
        height: 228.h,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color.fromARGB(255, 78, 3, 208).withValues(alpha: 0.6),
                const Color(0xFF4834D4).withValues(alpha: 0.6),
              ],
            ),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white.withValues(alpha: 0.7),
                size: 36.sp,
              ),
              SizedBox(height: 12.h),
              Text(
                'No accounts found',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Pull down to refresh or check your connection.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Wrap with BlocListener to handle real-time balance updates.
    //
    // listenWhen ensures we react to every DISTINCT money event exactly
    // once: only when lastUpdate is non-null AND differs from the previous
    // state's lastUpdate. _handleBalanceUpdate additionally guards against
    // re-processing the same event instance (_lastAnimatedEvent) so the
    // card animates reliably on EVERY credit and never double-animates.
    return BlocListener<BalanceWebSocketCubit, BalanceWebSocketState>(
      listenWhen: (previous, current) =>
          current.lastUpdate != null &&
          current.lastUpdate != previous.lastUpdate,
      listener: (context, state) {
        if (state.lastUpdate != null) {
          _handleBalanceUpdate(state.lastUpdate!);
        }
      },
      child: Column(
        children: [
          CarouselSlider.builder(
            carouselController: _carouselController,
            itemCount: _totalItemCount,
            options: CarouselOptions(
              // Slightly trimmed so the Referral Bonus gift icon + label
              // peeks above the fold (without exposing the body copy
              // below it). With the balance still wrapped between two
              // Spacers, the amount stays vertically centered in the
              // shorter card — no top-heavy lean. Showcase (advert) mode
              // trims a touch more to make room for the adverts carousel.
              height: widget.compact ? 170.h : 190.h,
              viewportFraction: 0.95, // Wider cards
              enlargeCenterPage: true,
              initialPage: _currentIndex, // Start at active account position
              onPageChanged:
                  _onPageChanged, // Automatically sets active account on swipe
            ),
            itemBuilder: (context, index, realIndex) {
              final account = widget.accountSummaries[index];
              // Keyed to the ACCOUNT: if the list is ever re-ordered, the card
              // (and its animated balance) moves with its account instead of
              // the widget at this index being handed a different account's
              // figure to roll from.
              return KeyedSubtree(
                key: ValueKey<String>('acct-card-${account.id}'),
                child: _buildAccountCard(context, account),
              );
            },
          ),
          // Page dots only when there is more than one page.
          //
          // Outside NGN the dashboard shows the personal account alone, so the
          // row rendered a single permanently-active dot: a control that cannot
          // be used, indicating a position that cannot change, taking vertical
          // space above the fold. The gap goes with it.
          //
          // Keyed on the COUNT rather than the locale because that is the
          // actual condition — any single-account state (a new user, a filtered
          // view) has the same non-choice — and it cannot drift out of step
          // with the locale rules the way a second copy of them would.
          if (_totalItemCount > 1) ...[
            SizedBox(height: widget.compact ? 12.h : 20.h),
            _buildCarouselIndicators(_totalItemCount),
          ],
        ],
      ),
    );
  }

  /// Handle real-time balance updates from WebSocket
  void _handleBalanceUpdate(BalanceUpdateEvent event) {
    final accountId = event.accountId;
    final newBalance = event.newBalance;

    if (!mounted) return;

    // De-dupe: never animate the same event instance twice (the listener
    // can fire again on unrelated rebuilds). This replaces the old shared
    // clearLastUpdate() and makes each money-in event animate exactly once.
    if (identical(_lastAnimatedEvent, event)) return;
    _lastAnimatedEvent = event;

    // Lifecycle/non-balance events (insurance renewals, TagPay & similar
    // notification events, etc.) carry NO account balance snapshot —
    // BalanceUpdateEvent defaults new_balance/available_balance to 0 for those
    // (see its fromJson). Applying such an event would overwrite the card's real
    // balance with 0, and the panic shake-reveal would then show ₦0 even though
    // the balance is intact (the reported bug: after TagPay → dashboard → shake).
    // Skip anything that isn't a real snapshot.
    if (accountId.isEmpty) return;
    if (newBalance <= 0 && event.availableBalance <= 0) return;

    // Check if dashboard is the current visible route
    final isVisible = ModalRoute.of(context)?.isCurrent ?? false;

    if (isVisible) {
      // Dashboard is visible — apply balance update immediately (triggers animation)
      setState(() {
        _realtimeBalances[accountId] = newBalance;
        _animatingAccounts.add(accountId);
      });

      // After animation completes (~3s), consume so entities reflect the new balance
      Future.delayed(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() {
          _animatingAccounts.remove(accountId);
        });
        _cubit.markBalanceUpdateConsumed();
      });
    } else {
      // Dashboard is not visible — buffer with from→to for two-phase animation on return.
      // "from" is the currently displayed balance (use putIfAbsent to keep earliest value).
      final currentDisplayed = _realtimeBalances[accountId] ??
          widget.accountSummaries
              .where((a) => a.id == accountId)
              .firstOrNull
              ?.balance;
      if (currentDisplayed != null) {
        _pendingBalanceUpdates.putIfAbsent(
            accountId, () => (from: currentDisplayed, to: newBalance));
        // Always update "to" in case multiple events arrive while away
        _pendingBalanceUpdates[accountId] =
            (from: _pendingBalanceUpdates[accountId]!.from, to: newBalance);
      }
      debugPrint(
          'AccountCarousel: Buffered balance update for account $accountId (dashboard not visible)');
    }

    debugPrint(
        'AccountCarousel: Real-time balance update for account $accountId: $newBalance (${event.eventType})');
  }

  /// Apply any pending balance updates when dashboard becomes visible.
  /// Uses two-phase animation: show old balance first, then animate to new balance.
  void _applyPendingUpdates() {
    if (_pendingBalanceUpdates.isEmpty || !mounted) return;

    final updates =
        Map<String, ({double from, double to})>.from(_pendingBalanceUpdates);
    _pendingBalanceUpdates.clear();

    // Phase 1: Set to "from" values (shows old balance)
    setState(() {
      for (final entry in updates.entries) {
        _realtimeBalances[entry.key] = entry.value.from;
      }
    });

    // Phase 2: After short delay, set "to" values (triggers animation)
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        for (final entry in updates.entries) {
          _realtimeBalances[entry.key] = entry.value.to;
          _animatingAccounts.add(entry.key);
        }
      });

      // After animation completes, consume so entities reflect reality
      Future.delayed(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() {
          _animatingAccounts.removeAll(updates.keys);
        });
        _cubit.markBalanceUpdateConsumed();
      });

      debugPrint(
          'AccountCarousel: Applied pending balance updates (two-phase animation)');
    });
  }

  /// Get the current balance for an account (real-time if available, otherwise from entity)
  double _getAccountBalance(AccountSummaryEntity account) {
    // Check if we have a real-time balance update for this account
    if (_realtimeBalances.containsKey(account.id)) {
      return _realtimeBalances[account.id]!;
    }
    // Fall back to the balance from the account entity
    return account.balance;
  }

  /// Returns the available balance for display on the dashboard.
  /// Available balance = balance - reserved - clearing holds.
  /// When real-time updates arrive, they update total balance; if no holds,
  /// available == total (the common case).
  double _getAvailableBalance(AccountSummaryEntity account) {
    if (_realtimeBalances.containsKey(account.id)) {
      // Real-time update: if account has holds, subtract pending from new balance
      final realtimeTotal = _realtimeBalances[account.id]!;
      if (account.hasPendingBalance) {
        return (realtimeTotal - account.reservedBalance)
            .clamp(0.0, realtimeTotal);
      }
      return realtimeTotal;
    }
    return account.availableBalance > 0
        ? account.availableBalance
        : account.balance;
  }

  /// Resolves the family account ID for a legacy NUBAN (familyAccountId == null),
  /// then navigates to setup. Auto-creates a family_accounts record if needed.
  Future<void> _resolveFamilyIdAndNavigate(AccountSummaryEntity account) async {
    setState(() => _isResolvingFamilyId = true);
    try {
      // Single canonical resolver (shared with the services "Setup Now" card) so
      // both setup entry points resolve-or-create the SAME family_accounts record
      // and land on the SAME activation-setup screen — no divergent flows.
      final familyCubit = serviceLocator<FamilyAccountCubit>();
      final familyId = await familyCubit.resolveOrCreatePendingFamilyId(
        currency: account.currency,
      );
      if (familyId != null) {
        Get.toNamed(AppRoutes.familyActivationSetup,
            arguments: {'familyId': familyId});
      } else {
        final s = familyCubit.state;
        Get.snackbar(
          'Error',
          s is FamilyAccountError
              ? s.message
              : 'Failed to set up your Family & Friends account. Please try again.',
          backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load family account. Please try again.',
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.9),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      if (mounted) {
        setState(() => _isResolvingFamilyId = false);
      }
    }
  }

  Widget _buildAccountCard(BuildContext context, AccountSummaryEntity account) {
    // Check if this is a family account
    if (account.accountTypeEnum == VirtualAccountType.family) {
      return _buildFamilyAccountCard(context, account);
    }

    // Check if this is a business account
    if (account.accountTypeEnum == VirtualAccountType.business) {
      return _buildBusinessAccountCard(context, account);
    }

    // Standard account card
    final bool isUp = account.isUp;
    // Use real-time balance if available
    final currentBalance = _getAccountBalance(account);

    final availableBalance = _getAvailableBalance(account);

    final cardArguments = {
      'id': account.id,
      'accountType': account.accountType,
      'currency': account.currency,
      'balance': currentBalance,
      'availableBalance': availableBalance,
      'reservedBalance': account.reservedBalance,
      // The UNSPENT onboarding grant. Carried into every money-out flow this
      // map feeds (Deposit, Withdraw, the send sheets) so they can LABEL the
      // non-withdrawable part of the balance before the user picks an amount,
      // instead of the server refusing them after they have chosen a recipient
      // and typed a figure. 0 for everyone without a grant.
      'restrictedBalance': account.restrictedBalance,
      // Real NUBAN ONLY. When no real Flutterwave NUBAN is provisioned yet
      // (backend sends an empty account_number → accountNumber == null), pass an
      // EMPTY string — NEVER the masked last4 masquerading as a copyable deposit
      // number. The Deposit screen renders a "being set up / complete
      // verification" state for empty, matching the bank/holder empty handling
      // below. (Prior bug: the masked '•••• ????' string was passed here and
      // shown as if it were a real account number.)
      'accountNumber': account.accountNumber ??
          '', // Full NUBAN for deposits (empty until provisioned)
      'accountNumberMasked': '•••• ${account.accountNumberLast4}',
      // Real provider values ONLY. When the backend hasn't populated the
      // partner bank / NUBAN holder name yet (account still being set up),
      // pass an EMPTY string so the Deposit / details screens render a handled
      // empty state — never a mock ("Wema Bank" / "Lazervault Account") and
      // never the account TYPE masquerading as the holder name.
      'bankName': account.bankName ?? '', // Partner bank name (real or empty)
      'accountName':
          account.accountName ?? '', // the user's LABEL for this wallet
      // The NUBAN holder name, projected from the rail currently issuing the
      // number. Carried separately from accountName because that column is
      // dual-purpose — it is also the wallet's label, and on accounts minted
      // before a rail switch it still holds the previous provider's holder
      // name. This map feeds the Deposit and Withdraw screens, which show the
      // name a payer verifies against at their bank; the details-sheet map
      // below already passed it, so the two were disagreeing about the same
      // account.
      'holderName': account.virtualAccountHolderName ?? '',
      'trend':
          '${account.trendPercentage > 0 ? '+' : ''}${account.trendPercentage.toStringAsFixed(1)}%',
      'isUp': isUp,
    };

    // Wrap with StreamBuilder to reactively show active account indicator
    return StreamBuilder<String?>(
      stream: _accountManager.accountIdStream,
      initialData: _accountManager.activeAccountId,
      builder: (context, snapshot) {
        final currencySymbol = _getCurrencySymbol(account.currency);
        // A non-NGN wallet has no NUBAN, so the account-details sheet behind the
        // "Details" chip has nothing to show — hide the chip for foreign cards.
        final bool isNgn = account.currency.trim().toUpperCase() == 'NGN';
        // A frozen account is rendered ICED-OVER: a cold blue gradient + a frost
        // overlay (icicles + frosted sides), and its money actions are paused.
        final bool frozen = account.isFrozen;

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: frozen
                  ? const [Color(0xFF2B5876), Color(0xFF4E7A9B)]
                  : const [Color.fromARGB(255, 78, 3, 208), Color(0xFF4834D4)],
            ),
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: (frozen
                        ? const Color(0xFF2B5876)
                        : const Color.fromARGB(255, 78, 3, 208))
                    .withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: Stack(
              children: [
                // Background decorative circles
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 120.w,
                    height: 120.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                Positioned(
                  right: 40,
                  bottom: -40,
                  child: Container(
                    width: 80.w,
                    height: 80.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                // Frost treatment for a frozen account (icicles + frosted sides).
                if (frozen) const _FrozenFrostOverlay(),
                // Main content
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    // Just the type ("Personal", "Business") —
                                    // the " Account" suffix said nothing on a
                                    // card that is self-evidently an account,
                                    // while costing the width that pushed
                                    // longer types into an ellipsis and shifted
                                    // the row's alignment.
                                    //
                                    // accountType is nullable upstream (defaults
                                    // to ""), and dropping the suffix turned that
                                    // from a harmless " Account" into a BLANK
                                    // label — so the generic word is the fallback
                                    // for exactly the case where we don't know
                                    // the type.
                                    account.accountType.trim().isEmpty
                                        ? 'Account'
                                        : account.accountType,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                // (Frozen badge moved to the right end of the
                                // balance amount below.)
                              ],
                            ),
                          ),
                          // Trend chip — tap to open the period picker so
                          // the user can choose whether the percentage
                          // tracks against the last day, week or month.
                          GestureDetector(
                            onTap: () => _openTrendPeriodPicker(account),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: isUp
                                    ? Colors.green.withValues(alpha: 0.2)
                                    : Colors.red.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    cardArguments['trend'] as String,
                                    style: TextStyle(
                                      color: isUp
                                          ? Colors.green[300]
                                          : Colors.red[300],
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Icon(
                                    Icons.expand_more,
                                    color: isUp
                                        ? Colors.green[300]
                                        : Colors.red[300],
                                    size: 12.sp,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Details opens the NUBAN/account-details sheet, which
                          // only makes sense for the NGN wallet — a foreign
                          // wallet has no number to show, so hide it for non-NGN.
                          if (isNgn) ...[
                            SizedBox(width: 8.w),
                            // "Details" chip — replaces the bare info-icon
                            // circle. Same tap target (28dp+ height) but
                            // self-labelled so the affordance is obvious.
                            GestureDetector(
                              onTap: () => widget.onShowDetails(cardArguments),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Colors.white,
                                      size: 14.sp,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      'Details',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      // Balance sits in the optical center of the card.
                      // Spacer above + the existing Spacer between balance
                      // and the bottom row pushes the amount to roughly
                      // 40% from the top — feels visually centered while
                      // leaving room for the bottom "account no + buttons"
                      // strip and the top "label + chips" row.
                      const Spacer(),
                      // Animated balance counter — shows AVAILABLE balance on dashboard
                      // Long-press the balance to toggle the panic decoy (one of the
                      // two triggers; shake is the other). No-op until configured.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Expanded, NOT Flexible + Spacer: those both default
                          // to flex 1, so they would split the row down the
                          // middle and ellipsize a wide balance at half width.
                          // Expanded on the left group takes whatever the
                          // button does not, which pins the eye to the right
                          // AND lets the amount use the full remaining width.
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onLongPress: _panic.longPressTriggerEnabled
                                        ? () => _panic.toggle()
                                        : null,
                                    child: _balanceOrMask(
                                        account, currencySymbol, 28),
                                  ),
                                ),
                                // Frozen badge — at the right end of the balance amount.
                                // Mirrors the accounts-service block (no outgoing
                                // transfers/payments) so the state is visible on the card.
                                if (account.isFrozen) ...[
                                  SizedBox(width: 10.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8.w, vertical: 3.h),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(20.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.ac_unit,
                                            color: Colors.white, size: 11.sp),
                                        SizedBox(width: 3.w),
                                        Text(
                                          'Frozen',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // Pinned to the card's right edge. The balance is an
                          // ANIMATED counter whose width changes as it rolls,
                          // so an icon sitting directly beside the number would
                          // slide about while it counts. Here it stays put and
                          // lines up with the Details chip above it and the
                          // action buttons below.
                          _BalanceVisibilityButton(
                            hidden: _isHidden(account.id),
                            onTap: () => _toggleBalanceVisibility(account.id),
                          ),
                        ],
                      ),
                      // Stale balance indicator — shown while WebSocket update is animating
                      if (_animatingAccounts.contains(account.id))
                        Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Row(
                            children: [
                              // Tiny inline indicator — the WebSocket
                              // "Updating…" microspinner sits next to
                              // 10sp body text, so the loader is sized
                              // to read as a subtle dot rather than a
                              // dominant visual element on the card.
                              LazerVaultLoader(size: 4),
                              SizedBox(width: 4.w),
                              Text(
                                'Updating...',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      // Pending balance is intentionally NOT surfaced on
                      // the dashboard card anymore — held/clearing funds
                      // show up in the Pending tab inside the account
                      // details bottom sheet (opened via the "Details"
                      // chip at the top-right). Keeps the card compact
                      // for the common case where pending is zero.
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Masked account number — only the last 4 digits
                          // are visible on the dashboard. Full NUBAN is
                          // still in cardArguments['accountNumber'] for
                          // the Deposit / Withdraw flows where the
                          // unmasked value is required.
                          //
                          // A FOREIGN wallet with no number yet shows the
                          // activation CTA here instead. That space otherwise
                          // renders '**** **** **' — a placeholder for a number
                          // that will never arrive on its own, since the
                          // provider needs a one-time KYC pack first. Nothing
                          // on the dashboard said so, and the only way in was a
                          // text link inside the account-actions sheet, which
                          // is why not one user has ever started it.
                          _buildNumberOrActivateCta(account, cardArguments),
                          SizedBox(width: 16.w),
                          Row(
                            children: [
                              // Withheld where the rail does not exist. There
                              // is no per-customer virtual account outside
                              // Naira, so there is no number to deposit INTO
                              // and nothing to withdraw — and every method on
                              // the deposit sheet (card, Apple Pay, bank
                              // transfer) is integrated for NGN only. The
                              // button led to a screen with no working route
                              // off it. Admin-tunable via LocaleGating.
                              if (LocaleGating.moneyActionAllowed('deposit'))
                                _buildActionButton(
                                  "Deposit",
                                  Icons.add_rounded,
                                  dimmed: frozen,
                                  onTap: frozen
                                      ? _showFrozenActionBlocked
                                      : () {
                                          Get.toNamed(AppRoutes.depositFunds,
                                              arguments: {
                                                'selectedCard': cardArguments
                                              });
                                        },
                                ),
                              if (LocaleGating.moneyActionAllowed('deposit') &&
                                  LocaleGating.moneyActionAllowed('withdraw'))
                                SizedBox(width: 12.w),
                              if (LocaleGating.moneyActionAllowed('withdraw'))
                                _buildActionButton(
                                  "Withdraw",
                                  Icons.remove_rounded,
                                  dimmed: frozen,
                                  onTap: frozen
                                      ? _showFrozenActionBlocked
                                      : () => Get.toNamed(
                                              AppRoutes.withdrawFunds,
                                              arguments: {
                                                'selectedCard': cardArguments
                                              }),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// A frozen account blocks EVERY money op server-side (deposit/withdraw/
  /// transfer). Surface that on the card: the money actions become a single
  /// "unfreeze first" nudge that points the user at Details (the only way to
  /// unfreeze), instead of walking them into a flow the backend will reject.
  void _showFrozenActionBlocked() {
    Get.snackbar(
      'Account frozen',
      'Unfreeze this account from Details before you can deposit, withdraw or use other services.',
      backgroundColor: const Color(0xFF1E3A5F).withValues(alpha: 0.95),
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: EdgeInsets.all(12.w),
      icon: const Icon(Icons.ac_unit_rounded, color: Colors.white),
      duration: const Duration(seconds: 4),
    );
  }

  /// The account-number slot on a card — or, for a foreign wallet that has no
  /// number yet, the thing that will get it one.
  ///
  /// Three states, and the distinction between the last two is the provider's,
  /// not ours (see FcyCapabilities):
  ///
  ///   * a real number        → masked, as always;
  ///   * no number, ACTIVATABLE → "Activate deposits", tappable, straight into
  ///     the one-time KYC pack the provider requires;
  ///   * no number, GATED     → "Deposits open soon", stated plainly rather
  ///     than offering a form whose submission can only be queued.
  ///
  /// NGN wallets are untouched: they are provisioned at signup and a missing
  /// number there means provisioning is still running, not that the user has
  /// something to do.
  Widget _buildNumberOrActivateCta(
    AccountSummaryEntity account,
    Map<String, dynamic> cardArguments,
  ) {
    final number = (cardArguments['accountNumber'] as String?) ?? '';
    final currency = account.currency.trim().toUpperCase();
    // The decision lives in FcyCapabilities, not here: this widget has streams,
    // a service locator and three cubits behind it, none of which bears on which
    // of four things to show — and none of which a test should have to stand up.
    final slot = FcyCapabilities.instance
        .numberSlotFor(currency: currency, accountNumber: number);

    if (slot == FcyNumberSlot.number) {
      return Text(
        _maskAccountNumber(number),
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 14.sp,
          // No letter-spacing — this is an account number, not a card PIN, so
          // we want the bullets to read as one tight run.
        ),
      );
    }

    if (slot == FcyNumberSlot.gated) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded,
              size: 14.sp, color: Colors.white.withValues(alpha: 0.6)),
          SizedBox(width: 5.w),
          Text(
            'Deposits open soon',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    if (slot == FcyNumberSlot.convertOnly) {
      // No rail issues this currency at all — it can still be funded by
      // conversion, and there is nothing for the user to do about that.
      return Text(
        'Convert to fund',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.6),
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.fcyActivation,
            arguments: {'currency': currency}),
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          key: const Key('activate_foreign_deposits_cta'),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
          decoration: BoxDecoration(
            // Deliberately brighter than the Deposit/Withdraw pills beside it.
            // This is the one action on the card that unlocks the others, and a
            // wallet that cannot receive money is the card's most important
            // fact.
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_user_outlined,
                  size: 14.sp, color: Colors.white),
              SizedBox(width: 5.w),
              Text(
                'Activate deposits',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon,
      {required VoidCallback onTap, bool dimmed = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Opacity(
          opacity: dimmed ? 0.55 : 1.0,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  // When dimmed (frozen), the leading glyph becomes a small
                  // snowflake so the "paused" state reads even without color.
                  dimmed ? Icons.ac_unit_rounded : icon,
                  color: Colors.white,
                  size: 16.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCarouselIndicators(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: _currentIndex == index ? 24.w : 8.w,
          height: 8.h,
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            color: _currentIndex == index
                ? Colors.white
                : Colors.white.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
      ),
    );
  }

  Widget _buildFamilyAccountCard(
      BuildContext context, AccountSummaryEntity account) {
    final currencySymbol = _getCurrencySymbol(account.currency);
    // Believe familyStatus when the server sent one.
    //
    // This used to be `isFamilyPendingSetup || !isFamilyAccount`, and the second
    // clause is what put "Pending setup" on accounts that had just been created.
    // A family-typed virtual account surfaces in the REGULAR accounts list
    // before the family-entity mapping catches up, and in that window
    // isFamilyAccount is false while familyStatus already says "active" — so a
    // finished account advertised itself as needing setup, and tapping it went
    // to the activation flow for an account that was already activated.
    //
    // A missing family mapping is only evidence of an un-set-up account when
    // there is no status AND no family id to go with it.
    final String familyStatusRaw =
        (account.familyStatus ?? '').trim().toLowerCase();
    final isPendingSetup = familyStatusRaw.isNotEmpty
        ? familyStatusRaw == 'pending_setup'
        : (!account.isFamilyAccount &&
            (account.familyAccountId ?? '').trim().isEmpty);
    // Frozen family/pool account → iced-over theme (the freeze rides familyStatus).
    final bool frozen = account.isFrozen;

    return StreamBuilder<String?>(
      stream: _accountManager.accountIdStream,
      initialData: _accountManager.activeAccountId,
      builder: (context, snapshot) {
        // The WHOLE card is tappable → family details (active) or the setup flow
        // (pending). Inner buttons ("Get Started" / "Details") still win the tap
        // via the gesture arena, so this only fires when tapping elsewhere on the
        // card. opaque so transparent regions of the card are hittable too.
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (isPendingSetup) {
              if (account.familyAccountId == null) {
                _resolveFamilyIdAndNavigate(account);
              } else {
                final familyId = account.familyAccountId ?? account.id;
                Get.toNamed(AppRoutes.familyActivationSetup,
                    arguments: {'familyId': familyId});
              }
            } else {
              final familyId = account.familyAccountId ?? account.id;
              Get.toNamed(AppRoutes.familyDetails,
                  arguments: {'familyId': familyId});
            }
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: frozen
                    ? const [Color(0xFF2B5876), Color(0xFF4E7A9B)]
                    // Was navy-on-navy (0xFF1A1A3E → 0xFF2D2B6B): two dark tones
                    // with no lift between them, so the card read as a grey slab
                    // next to the business card's violet-700 → violet-950.
                    //
                    // Indigo rather than violet keeps it the same BRIGHTNESS as
                    // the business card without becoming a copy of it — the two
                    // still have to be tellable apart at a glance in the
                    // carousel.
                    : const [
                        Color(0xFF4F46E5), // indigo-600
                        Color(0xFF1E1B4B), // indigo-950
                      ],
              ),
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: (frozen
                          ? const Color(0xFF2B5876)
                          : const Color(0xFF4F46E5))
                      .withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: Stack(
                children: [
                  // Background decorative circles
                  Positioned(
                    right: -30,
                    top: -30,
                    child: Container(
                      width: 120.w,
                      height: 120.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -20,
                    bottom: -40,
                    child: Container(
                      width: 100.w,
                      height: 100.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.04),
                      ),
                    ),
                  ),
                  // Frost treatment for a frozen family/pool account.
                  if (frozen) const _FrozenFrostOverlay(),
                  // Main content
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // This label Row carries a Flexible, so it MUST be given a bounded
                            // width. As a plain child of a spaceBetween Row it was handed
                            // unbounded constraints instead, and a flex child under an
                            // unbounded main axis is the one combination RenderFlex refuses.
                            // It threw on every layout of this card, so a user whose carousel
                            // held a family account got a red dashboard and a cascade of
                            // 'RenderBox was not laid out' from every ancestor above it.
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.family_restroom,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                  SizedBox(width: 6.w),
                                  Flexible(
                                    child: Text(
                                      // The STORED account name leads (every
                                      // family account is named — user request
                                      // 2026-09-07); the generic category label
                                      // is only the legacy-unnamed fallback.
                                      (account.accountLabel
                                                  ?.trim()
                                                  .isNotEmpty ??
                                              false)
                                          ? account.accountLabel!.trim()
                                          : 'Family & Friends',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isPendingSetup)
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7C6BF0)
                                      .withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  '${account.memberCount ?? 0} members',
                                  style: TextStyle(
                                    color: const Color(0xFFB8ABFF),
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              )
                            else
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7C6BF0)
                                      .withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  'NEW',
                                  style: TextStyle(
                                    color: const Color(0xFFB8ABFF),
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        if (isPendingSetup) ...[
                          Text(
                            'Share & Manage',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Money Together',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ] else ...[
                          // Group/family balance — shows the decoy when panic
                          // camouflage is on (long-press toggles), matching the
                          // standard card so no wallet leaks the real balance.
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onLongPress: _panic.longPressTriggerEnabled
                                      ? () => _panic.toggle()
                                      : null,
                                  child: _balanceOrMask(
                                      account, currencySymbol, 26),
                                ),
                              ),
                              _BalanceVisibilityButton(
                                hidden: _isHidden(account.id),
                                onTap: () =>
                                    _toggleBalanceVisibility(account.id),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          if (_animatingAccounts.contains(account.id))
                            Row(
                              children: [
                                // Tiny inline indicator — the WebSocket
                                // "Updating…" microspinner sits next to
                                // 10sp body text, so the loader is sized
                                // to read as a subtle dot rather than a
                                // dominant visual element on the card.
                                LazerVaultLoader(size: 4),
                                SizedBox(width: 4.w),
                                Text(
                                  'Updating...',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(
                              // Category subtitle — the stored name now leads
                              // in the card title above.
                              'Family & Friends',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                        // CLOSED, in the user's words. "archived" is our
                        // storage word. The card only appears at all while the
                        // creator has asked to see closed accounts, so the
                        // badge is what tells them WHICH of the cards in front
                        // of them is the one that is no longer live.
                        if (familyStatusRaw == 'archived') ...[
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.w, vertical: 3.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35)),
                            ),
                            child: Text(
                              'CLOSED',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (account.isFamilyProcessing)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 14.w, vertical: 8.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 12.w,
                                  height: 12.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  'Setting up your account…',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (isPendingSetup)
                          GestureDetector(
                            onTap: _isResolvingFamilyId
                                ? null
                                : () {
                                    if (account.familyAccountId == null) {
                                      _resolveFamilyIdAndNavigate(account);
                                    } else {
                                      final familyId =
                                          account.familyAccountId ?? account.id;
                                      Get.toNamed(
                                          AppRoutes.familyActivationSetup,
                                          arguments: {'familyId': familyId});
                                    }
                                  },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16.w, vertical: 8.h),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _isResolvingFamilyId
                                        ? 'Loading...'
                                        : 'Get Started',
                                    style: TextStyle(
                                      color: const Color(0xFF1A1A3E),
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (!_isResolvingFamilyId) ...[
                                    SizedBox(width: 4.w),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      color: const Color(0xFF1A1A3E),
                                      size: 16.sp,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '•••• ${account.accountNumberLast4}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 12.sp,
                                ),
                              ),
                              _buildActionButton(
                                "Details",
                                Icons.arrow_forward_rounded,
                                onTap: () {
                                  final familyId =
                                      account.familyAccountId ?? account.id;
                                  Get.toNamed(AppRoutes.familyDetails,
                                      arguments: {'familyId': familyId});
                                },
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBusinessAccountCard(
      BuildContext context, AccountSummaryEntity account) {
    final currencySymbol = _getCurrencySymbol(account.currency);

    // selectedCard payload for the Deposit / Withdraw flows so they target the
    // BUSINESS account (mirrors the personal card's cardArguments). The full
    // NUBAN is required for deposits.
    final businessCard = {
      'id': account.id,
      'accountType': account.accountType,
      'currency': account.currency,
      'balance': _getAccountBalance(account),
      'availableBalance': _getAvailableBalance(account),
      'reservedBalance': account.reservedBalance,
      // Same reason as the personal card above: the money-out flows need the
      // grant to label it. A business wallet can carry one too.
      'restrictedBalance': account.restrictedBalance,
      'accountNumber':
          account.accountNumber ?? '•••• ${account.accountNumberLast4}',
      'accountNumberMasked': '•••• ${account.accountNumberLast4}',
      // Real provider values ONLY — empty (handled) state when not yet set up,
      // never a mock ("Wema Bank" / "Lazervault Business").
      'bankName': account.bankName ?? '',
      'accountName': account.accountName ?? '',
      'holderName': account.virtualAccountHolderName ?? '',
    };

    return StreamBuilder<String?>(
      stream: _accountManager.accountIdStream,
      initialData: _accountManager.activeAccountId,
      builder: (context, snapshot) {
        // Frozen business account: iced-over cold gradient + frost overlay, money
        // actions paused (Manage stays open so the owner can unfreeze).
        final bool frozen = account.isFrozen;
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            // Business identity uses a violet/purple gradient (like the referral
            // bonus card) — on-brand, distinct from the personal card, not blue
            // and not orange. Frozen swaps it for the cold ice palette.
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: frozen
                  ? const [Color(0xFF2B5876), Color(0xFF4E7A9B)]
                  : const [
                      Color(0xFF6D28D9), // violet-700
                      Color(0xFF3B0764), // violet-950 (near-black)
                    ],
            ),
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color:
                    (frozen ? const Color(0xFF2B5876) : const Color(0xFF6D28D9))
                        .withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: Stack(
              children: [
                // Background decorative circles
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 120.w,
                    height: 120.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                Positioned(
                  left: -20,
                  bottom: -40,
                  child: Container(
                    width: 100.w,
                    height: 100.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.04),
                    ),
                  ),
                ),
                // Frost treatment for a frozen business account.
                if (frozen) const _FrozenFrostOverlay(),
                // Main content
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Identity — top-left; ellipsised so it never overflows.
                          Icon(Icons.business_center,
                              color: Colors.white.withValues(alpha: 0.9),
                              size: 18.sp),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              'Business',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          // PRO badge + Manage CTA — top-right.
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              'PRO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          _buildActionButton(
                            "Manage",
                            Icons.dashboard_customize_rounded,
                            onTap: () => Get.toNamed(
                              AppRoutes.businessDashboard,
                              arguments: account,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      // Animated balance counter for business accounts — shows
                      // the decoy when panic camouflage is on (long-press toggles).
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onLongPress: () => _panic.toggle(),
                              child:
                                  _balanceOrMask(account, currencySymbol, 26),
                            ),
                          ),
                          _BalanceVisibilityButton(
                            hidden: _isHidden(account.id),
                            onTap: () => _toggleBalanceVisibility(account.id),
                          ),
                        ],
                      ),
                      // On an ALLOCATION-mode family account the headline is
                      // the member's own remaining allocation, so the family
                      // pool needs saying too — otherwise a member sees a
                      // number with no idea whether the household has more.
                      // In shared_pool the headline already IS the pool, so
                      // repeating it would be noise.
                      _familyPoolLine(account, currencySymbol),
                      SizedBox(height: 2.h),
                      if (_animatingAccounts.contains(account.id))
                        Row(
                          children: [
                            // Tiny inline indicator — the WebSocket
                            // "Updating…" microspinner sits next to
                            // 10sp body text, so the loader is sized
                            // to read as a subtle dot rather than a
                            // dominant visual element on the card.
                            LazerVaultLoader(size: 4),
                            SizedBox(width: 4.w),
                            Text(
                              'Updating...',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          'Business Balance',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            '•••• ${account.accountNumberLast4}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12.sp,
                            ),
                          ),
                          const Spacer(),
                          // Deposit / Withdraw target the BUSINESS account (like
                          // the personal card). Manage moved to the top-left.
                          // Same rail gate as the personal card.
                          if (LocaleGating.moneyActionAllowed('deposit'))
                            _buildActionButton(
                              "Deposit",
                              Icons.add_rounded,
                              dimmed: frozen,
                              onTap: frozen
                                  ? _showFrozenActionBlocked
                                  : () => Get.toNamed(AppRoutes.depositFunds,
                                          arguments: {
                                            'selectedCard': businessCard
                                          }),
                            ),
                          if (LocaleGating.moneyActionAllowed('deposit') &&
                              LocaleGating.moneyActionAllowed('withdraw'))
                            SizedBox(width: 8.w),
                          if (LocaleGating.moneyActionAllowed('withdraw'))
                            _buildActionButton(
                              "Withdraw",
                              Icons.remove_rounded,
                              dimmed: frozen,
                              onTap: frozen
                                  ? _showFrozenActionBlocked
                                  : () => Get.toNamed(AppRoutes.withdrawFunds,
                                          arguments: {
                                            'selectedCard': businessCard
                                          }),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Trend-period picker ──────────────────────────────────────────────
  //
  // Opened by tapping the % chip at the top-right of any account card.
  // Lets the user pick the rolling window the percentage is calculated
  // against. Selection is persisted per-account in `_trendPeriodByAccount`
  // and triggers a fresh fetch of the trend so the new window's number
  // shows up immediately. The bottom sheet is dark + brand-purple to
  // match the rest of the app shell.
  void _openTrendPeriodPicker(AccountSummaryEntity account) {
    // Source of truth is the cubit's persisted period, so reopening the sheet
    // always reflects the currently-active selection.
    final current = _TrendPeriod.fromApi(_cubit.trendPeriod);
    showAppBottomSheet<_TrendPeriod>(
      context: context,
      // Match the dashboard account-card gradient so the sheet reads as
      // a natural extension of the chip the user tapped, not a generic
      // dark sheet (the previous #1F1F1F felt detached from the card).
      backgroundColor: const Color(0xFF3D2F8B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      Icon(Icons.trending_up, color: Colors.white, size: 18.sp),
                      SizedBox(width: 10.w),
                      Text(
                        'Track change over…',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 6.h),
                for (final option in _TrendPeriod.values)
                  ListTile(
                    onTap: () => Navigator.of(sheetContext).pop(option),
                    leading: Icon(
                      option == current
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: option == current
                          ? const Color(0xFF8B7BFF)
                          : Colors.white.withValues(alpha: 0.5),
                      size: 20.sp,
                    ),
                    title: Text(
                      option.label,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: option == current
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      option.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 11.5.sp,
                      ),
                    ),
                  ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        );
      },
    ).then((picked) {
      if (picked == null || !mounted) return;
      setState(() {
        _trendPeriodByAccount[account.id] = picked;
      });
      // Refresh trends against the newly-chosen window. The period is passed to
      // the backend (GetUserAccounts.period) and persisted in the cubit so it
      // applies to every card and survives reopening the sheet.
      final authState = context.read<AuthenticationCubit>().state;
      if (authState is AuthenticatedState) {
        final userId = authState.profile.user.id;
        final accessToken = authState.profile.session.accessToken;
        _cubit.fetchAccountSummaries(
          userId: userId,
          accessToken: accessToken,
          period: picked.api,
        );
      }
    });
  }
}

/// The show/hide control for one card's balance.
///
/// Deliberately quiet: no filled chip like "Details" or the trend pill. Those
/// two already compete at the top of the card, and a third solid shape beside
/// the balance is what would make it feel cluttered. This reads as an icon
/// only, at the same 0.15 white the other chips use but applied to a circle
/// small enough to sit under the amount's cap height.
///
/// The 36dp box is the TAP TARGET; the glyph inside is 16sp. Sizing the box to
/// the glyph would have made it a 16dp target, which fails a thumb.
class _BalanceVisibilityButton extends StatelessWidget {
  const _BalanceVisibilityButton({required this.hidden, required this.onTap});

  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: hidden ? 'Show balance' : 'Hide balance',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 36.w,
          height: 36.w,
          child: Center(
            child: Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                // Cross-fades rather than swapping, so the toggle reads as one
                // control changing state instead of two icons flickering.
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    hidden
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    key: ValueKey<bool>(hidden),
                    color: Colors.white,
                    size: 16.sp,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
