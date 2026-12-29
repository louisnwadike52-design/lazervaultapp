import 'package:lazervault/src/features/p2p_chat/presentation/cubit/p2p_conversations_state.dart';
import 'package:lazervault/src/features/p2p_chat/presentation/cubit/p2p_conversations_cubit.dart';
import 'package:lazervault/core/utils/logger.dart';
import 'dart:async';
import 'package:lazervault/core/services/vendor_access_refresher.dart';
import 'package:lazervault/core/services/vendor_access.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:lazervault/src/features/widgets/dashboard/dashboard_refresh_signal.dart';
import 'package:flutter/services.dart';
import 'package:lazervault/core/services/service_order_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/config/locale_gating.dart';
import 'package:lazervault/core/services/locale_manager.dart';
import 'package:lazervault/core/services/dashboard_state_manager.dart';
import 'package:lazervault/core/services/account_manager.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/src/core/config/app_environment.dart';
import 'package:lazervault/core/services/service_usage_service.dart';
import 'package:lazervault/core/types/services.dart';
import 'package:lazervault/src/features/account_cards_summary/cubit/account_cards_summary_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/account_cards_summary/cubit/account_cards_summary_state.dart';
import 'package:lazervault/src/features/account_cards_summary/domain/entities/account_summary_entity.dart';
import 'package:lazervault/src/features/widgets/app_service_builder.dart';
import 'package:lazervault/src/features/widgets/all_services_bottom_sheet.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/src/features/family_account/presentation/cubit/family_account_cubit.dart';
import 'package:lazervault/src/features/family_account/presentation/cubit/family_account_state.dart';
import 'package:get/get.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';

// Quick Services carousel - 3 rows with reduced indicator spacing
// Context-aware: switches between personal and business services based on active account
import 'service_tile_scale_in.dart';
import 'quick_services_more_tile.dart';
import 'quick_services_ordering.dart';
import 'quick_services_policy.dart';
import 'quick_services_paging.dart';
import 'package:lazervault/core/config/dashboard_widgets.dart';

class AppServicesBuilder extends StatefulWidget {
  /// When true the quick-service tiles render slightly shorter (the showcase
  /// dashboard layout uses this to make room for the adverts carousel below).
  final bool compact;
  const AppServicesBuilder({super.key, this.compact = false});

  /// Tile aspect ratio — higher = shorter tiles. Kept in ONE place so the
  /// carousel height (computed from it) and the grid delegate never drift.
  double get tileAspectRatio => compact ? 0.95 : 0.85;

  /// Every platform service across all account types (deduped) — the corpus the
  /// dashboard swipe-down search filters over. Public forwarder to the State's
  /// static list (same library).
  static List<AppService> getAllServices() =>
      _AppServicesBuilderState.getAllServices();

  /// Whether the ACTIVE account offers a given service. Public forwarder to
  /// the State's implementation (same library), matching getAllServices above.
  ///
  /// The dashboard's discovery sections use this so they can never disagree
  /// with the quick-service grid about what an account can do.
  static bool activeAccountSupports(AppServiceName name) =>
      _AppServicesBuilderState.activeAccountSupports(name);

  /// True only when the active account is the PERSONAL wallet, and only once
  /// that has actually been resolved.
  ///
  /// Distinct from `activeAccountSupports` on purpose. That one answers "does
  /// this account offer the service", and when the account type is not yet
  /// known it resolves against null — which falls to the personal service list
  /// by default. For the quick-grid that default is harmless (the grid rebuilds
  /// the moment the type arrives). For a dashboard SECTION it is not: the lower
  /// sections build before the grid has resolved anything, so a communal rail
  /// would flash onto a business or savings account for a frame or more.
  ///
  /// An unresolved account therefore answers FALSE here. Hiding a section for a
  /// frame and then showing it is correct; showing it on the wrong account and
  /// then taking it away is not.
  static bool activeAccountIsPersonal() =>
      _AppServicesBuilderState.activeAccountIsPersonal();

  /// The curated service list for one account TYPE, before any locale or
  /// feature-flag hiding. Public forwarder, matching the two above.
  ///
  /// Exists so the per-type lists are assertable on their own: which flows a
  /// savings pot or a family pool offers is a product rule about what the
  /// backend will accept for that wallet, and a rule worth a test is worth
  /// being reachable from one.
  static List<AppService> servicesForAccountType(VirtualAccountType? type) =>
      _AppServicesBuilderState.servicesForAccountTypePublic(type);

  @override
  State<AppServicesBuilder> createState() => _AppServicesBuilderState();
}

class _AppServicesBuilderState extends State<AppServicesBuilder> {
  /// Tiles whose entrance animation has already run.
  ///
  /// Lives on the State so it dies with the grid: the tiles animate on the
  /// dashboard's first appearance after login and stay still for every
  /// rebuild after that (balance refresh, account switch, reorder drag, every
  /// cubit emission behind the grid). See [ServiceTileScaleIn].
  final Set<String> _introPlayed = <String>{};

  late int _currentIndex;
  final DashboardStateManager _stateManager =
      serviceLocator<DashboardStateManager>();
  final AccountManager _accountManager = serviceLocator<AccountManager>();
  StreamSubscription<String>? _currencySubscription;
  StreamSubscription<String?>? _accountSubscription;
  VirtualAccountType? _activeAccountType;
  bool _isFamilyPendingSetup = false;
  bool _isFamilyProcessing = false;
  String? _activeFamilyAccountId;
  bool _isResolvingFamilyId = false;

  // ── Drag-to-arrange ────────────────────────────────────────────────────────
  // Long-press a tile to pick it up, drop it where you want it. Dropping saves
  // the arrangement and turns adaptive ordering OFF — see ServiceOrderService:
  // an order the user set by hand must not be re-sorted by a later usage tally.
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  /// Global index (across pages) of the tile currently being dragged.
  int? _draggingIndex;

  /// Page count of the last build — needed by the edge auto-advance, which runs
  /// from a drag callback rather than inside build().
  int _pageCount = 1;

  /// Debounces edge auto-advance so a slow drag near the edge doesn't flip
  /// through every page at once.
  DateTime _lastEdgeFlip = DateTime.fromMillisecondsSinceEpoch(0);

  /// The admin's ordering and locking policy for this build.
  ///
  /// Cached per build rather than read per tile. Backed by SharedPreferences,
  /// which the background settings poll has already written — so by the time
  /// a finger lands on a tile the answer is in memory and the gesture path
  /// never blocks.
  /// Invalidated whenever a fresh admin snapshot lands, so a policy change
  /// reaches the running session instead of waiting for a restart — the
  /// cache is a per-build optimisation, not a session-long copy.
  QuickServicePolicy get _servicePolicy {
    final rev = FeatureFlags.revision.value;
    if (_policyCache == null || _policyRevision != rev) {
      _policyCache = QuickServicePolicy.current();
      _policyRevision = rev;
    }
    return _policyCache!;
  }

  QuickServicePolicy? _policyCache;
  int _policyRevision = -1;

  /// Only the PERSONAL grid is arrangeable — the other account types carry a
  /// hand-picked order that isn't the user's to rearrange.
  bool get _reorderEnabled =>
      identical(_rawServicesForActiveAccount(), _personalServices);

  static const int _itemsPerRow = 4;
  static const int _maxRows = 3;
  static const int _itemsPerPage = _itemsPerRow * _maxRows; // 12 items per page

  // Personal services (existing 19 services)
  static const List<AppService> _personalServices = [
    AppService(
        serviceName: AppServiceName.sendFunds,
        serviceImg: AppServiceImg.sendFunds),
    AppService(
        serviceName: AppServiceName.batchTransfer,
        serviceImg: AppServiceImg.batchTransfer),
    AppService(
        serviceName: AppServiceName.tagPay, serviceImg: AppServiceImg.tagPay),
    // Split Bills used to be reachable only from inside the Move Money hub,
    // which buried a service people use constantly. It sits beside Tag Pay
    // because they're the same idea — asking other people for money.
    AppService(
        serviceName: AppServiceName.splitBills,
        serviceImg: AppServiceImg.splitBills),
    AppService(
        serviceName: AppServiceName.escrow, serviceImg: AppServiceImg.escrow),
    AppService(
        serviceName: AppServiceName.invoice, serviceImg: AppServiceImg.invoice),
    AppService(
        serviceName: AppServiceName.payBills,
        serviceImg: AppServiceImg.payBills),
    AppService(
        serviceName: AppServiceName.invest, serviceImg: AppServiceImg.invest),
    AppService(
        serviceName: AppServiceName.exchange,
        serviceImg: AppServiceImg.exchange),
    AppService(
        serviceName: AppServiceName.crypto, serviceImg: AppServiceImg.crypto),
    AppService(serviceName: AppServiceName.rmb, serviceImg: AppServiceImg.rmb),
    AppService(
        serviceName: AppServiceName.giftCards,
        serviceImg: AppServiceImg.giftCards),
    AppService(
        serviceName: AppServiceName.aiScanToPay,
        serviceImg: AppServiceImg.aiScanToPay),
    AppService(
        serviceName: AppServiceName.qrPay, serviceImg: AppServiceImg.qrPay),
    AppService(
        serviceName: AppServiceName.contactlessPay,
        serviceImg: AppServiceImg.contactlessPay),
    AppService(
        serviceName: AppServiceName.groupAccount,
        serviceImg: AppServiceImg.groupAccount),
    AppService(
        serviceName: AppServiceName.insurance,
        serviceImg: AppServiceImg.insurance),
    AppService(
        serviceName: AppServiceName.airtime, serviceImg: AppServiceImg.airtime),
    // Data sits beside airtime because they are the same errand. Both are
    // ranked 1 and 2 in revenuePriority so they LEAD the grid rather than
    // landing wherever this list happens to put them.
    AppService(
        serviceName: AppServiceName.data, serviceImg: AppServiceImg.data),
    AppService(
        serviceName: AppServiceName.autoSave,
        serviceImg: AppServiceImg.autoSave),
    AppService(
        serviceName: AppServiceName.crowdfund,
        serviceImg: AppServiceImg.crowdfund),
    AppService(
        serviceName: AppServiceName.uplift, serviceImg: AppServiceImg.uplift),
    AppService(
        serviceName: AppServiceName.lockFunds,
        serviceImg: AppServiceImg.lockFunds),
    AppService(
        serviceName: AppServiceName.whatsappIntegration,
        serviceImg: AppServiceImg.whatsappIntegration),
    AppService(
        serviceName: AppServiceName.phoneBanking,
        serviceImg: AppServiceImg.phoneBanking),
    AppService(
        serviceName: AppServiceName.idPay, serviceImg: AppServiceImg.idPay),
    AppService(
        serviceName: AppServiceName.bulkSms, serviceImg: AppServiceImg.bulkSms),
    // VENDOR CAMPAIGNS IS NOT A QUICK SERVICE ANY MORE — it lives in the
    // Lifestyle tab, beside Lazerspray (lifestyle_screen.dart `_entries`).
    //
    // It was listed here and hidden for all but enrolled vendors, which put a
    // scanner only a handful of users can open inside a grid whose premise is
    // that every tile is for everyone. The enum member, the route map and the
    // dispatcher case all REMAIN, so deep links stay gated and the service
    // keeps its identity in transaction history; only the dashboard tile has
    // moved. The hide rule in _effectiveHiddenServices also remains, so a
    // non-vendor cannot reach it through the All-Services search either.
    // Event ticketing — open to every user: anyone can buy a ticket, and
    // anyone can publish an event. Unlike vendorCampaigns above there is no
    // enrolment gate, so the quick_service_ticketing switch is the only thing
    // that hides it.
    AppService(
        serviceName: AppServiceName.ticketing,
        serviceImg: AppServiceImg.ticketing),
  ];

  // Business services (shown when Business card is active).
  // NOTE: the "Dashboard" tile was removed — it duplicated services already on
  // this grid. The Business card's CTA now opens the account-details sheet.
  static const List<AppService> _businessServices = [
    AppService(
        serviceName: AppServiceName.businessAnalytics,
        serviceImg: AppServiceImg.businessAnalytics),
    // Sell — the revenue engine (record a sale → credits the business balance,
    // decrements stock, optionally links a customer + issues an invoice). Also
    // reachable from the business dashboard quick actions; surfaced here so the
    // core money-in action is one tap from the Business card.
    AppService(
        serviceName: AppServiceName.sales, serviceImg: AppServiceImg.sales),
    AppService(
        serviceName: AppServiceName.payroll, serviceImg: AppServiceImg.payroll),
    AppService(
        serviceName: AppServiceName.invoice, serviceImg: AppServiceImg.invoice),
    AppService(
        serviceName: AppServiceName.customers,
        serviceImg: AppServiceImg.customers),
    AppService(
        serviceName: AppServiceName.expenses,
        serviceImg: AppServiceImg.expenses),
    AppService(
        serviceName: AppServiceName.inventory,
        serviceImg: AppServiceImg.inventory),
    AppService(serviceName: AppServiceName.tax, serviceImg: AppServiceImg.tax),
    AppService(
        serviceName: AppServiceName.batchTransfer,
        serviceImg: AppServiceImg.batchTransfer),
    AppService(
        serviceName: AppServiceName.sendFunds,
        serviceImg: AppServiceImg.sendFunds),
    // Crypto on the Business card. Holdings are the user's one pooled balance
    // (the same coins shown on every account); what makes this per-account is
    // the FIAT leg — a buy debits, a sell credits, and a send fee or auto-buy
    // shortfall is funded from, the Business wallet (the active account). A
    // business account is a normally-owned account, so accounts-service accepts
    // the fiat debit with no special gate (unlike family/savings).
    AppService(
        serviceName: AppServiceName.crypto, serviceImg: AppServiceImg.crypto),
  ];

  // Savings account services — money OUT of a savings pot, and nothing else.
  //
  // Send funds, batch transfer and the bills hub. All three debit the savings
  // wallet directly and every one of them carries the active account id as the
  // funding source, so what the grid offers is exactly what the backend will
  // accept for this wallet.
  //
  // Deliberately narrow. The list used to carry auto-save, lock funds,
  // insurance, exchange, crowdfund and airtime, which put a savings pot at the
  // head of flows it is the wrong instrument for: auto-save and lock funds
  // SAVE INTO a pot rather than out of one (offering them on the pot itself
  // invites saving from savings), and exchange, crowdfund and insurance are
  // wealth flows that belong to a personal wallet. Airtime is reachable through
  // the bills hub, so listing it separately only spent a tile.
  static const List<AppService> _savingsServices = [
    AppService(
        serviceName: AppServiceName.sendFunds,
        serviceImg: AppServiceImg.sendFunds),
    AppService(
        serviceName: AppServiceName.batchTransfer,
        serviceImg: AppServiceImg.batchTransfer),
    AppService(
        serviceName: AppServiceName.payBills,
        serviceImg: AppServiceImg.payBills),
  ];

  // Investment account services (7 services — 1 page)
  static const List<AppService> _investmentServices = [
    AppService(
        serviceName: AppServiceName.invest, serviceImg: AppServiceImg.invest),
    AppService(
        serviceName: AppServiceName.stocks, serviceImg: AppServiceImg.stocks),
    AppService(
        serviceName: AppServiceName.crypto, serviceImg: AppServiceImg.crypto),
    AppService(serviceName: AppServiceName.rmb, serviceImg: AppServiceImg.rmb),
    AppService(
        serviceName: AppServiceName.exchange,
        serviceImg: AppServiceImg.exchange),
    AppService(
        serviceName: AppServiceName.sendFunds,
        serviceImg: AppServiceImg.sendFunds),
    AppService(
        serviceName: AppServiceName.autoSave,
        serviceImg: AppServiceImg.autoSave),
    AppService(
        serviceName: AppServiceName.lockFunds,
        serviceImg: AppServiceImg.lockFunds),
  ];

  // Multi-currency wallet services — USD/GBP/EUR (8 services — 1 page)
  static const List<AppService> _multiCurrencyServices = [
    AppService(
        serviceName: AppServiceName.sendFunds,
        serviceImg: AppServiceImg.sendFunds),
    AppService(
        serviceName: AppServiceName.exchange,
        serviceImg: AppServiceImg.exchange),
    AppService(
        serviceName: AppServiceName.batchTransfer,
        serviceImg: AppServiceImg.batchTransfer),
    AppService(
        serviceName: AppServiceName.payBills,
        serviceImg: AppServiceImg.payBills),
    AppService(
        serviceName: AppServiceName.invoice, serviceImg: AppServiceImg.invoice),
    AppService(
        serviceName: AppServiceName.qrPay, serviceImg: AppServiceImg.qrPay),
    AppService(
        serviceName: AppServiceName.giftCards,
        serviceImg: AppServiceImg.giftCards),
    AppService(
        serviceName: AppServiceName.tagPay, serviceImg: AppServiceImg.tagPay),
  ];

  // Family account services — a household-spending pool. Only surfaces the
  // flows that are ALSO permitted server-side for a family virtual account:
  //   - Transfers (Send funds, TagPay) via core-payments' family-gated spend path
  //     (AuthorizeFamilySpend → RecordFamilySpend enforces per-member limits).
  //   - Household bills (Utilities hub → utility-payments-service), which now route
  //     through the same family reserve→capture gate.
  // Wealth/speculative flows (crypto, investments, exchange, gift cards, loans,
  // auto-save, insurance) stay OFF here AND are rejected server-side by
  // accounts-service's family spend gate — so hiding them isn't just cosmetic.
  static const List<AppService> _familyServices = [
    AppService(
        serviceName: AppServiceName.sendFunds,
        serviceImg: AppServiceImg.sendFunds),
    AppService(
        serviceName: AppServiceName.tagPay, serviceImg: AppServiceImg.tagPay),
    AppService(
        serviceName: AppServiceName.payBills,
        serviceImg: AppServiceImg.payBills),
  ];

  // Service entries to HIDE from rendering. The list constants above
  // still carry the entry so routes/handlers + analytics keep resolving,
  // but the user-facing grid skips them. Add a name here to hide it from
  // both Quick Services AND the All Services bottom sheet (which reads
  // the same source list via getAllServices()).
  static const Set<AppServiceName> _hiddenServices = {
    AppServiceName.invest,
    // AIRTIME IS NO LONGER HIDDEN (operator request, 2026-10-30).
    //
    // It was withheld here as "duplicate surface area" because the Utilities
    // hub already carries it. That reasoning is sound for surface area and
    // wrong for THIS service: airtime and data are the two things a Nigerian
    // user opens the app for most often, and making the most frequent errand
    // the one that costs an extra tap to find is a worse trade than showing it
    // twice. Both entry points now exist and both reach the same screen —
    // deliberately, not by oversight.
    // Consolidated into the "WhatsApp/Phone Banking" tile (2026-09-07): the
    // Banking Channels hub manages BOTH channels and links out to the
    // WhatsApp account-linking flow. Route + deep links stay registered.
    AppServiceName.whatsappIntegration,
  };

  /// Hidden set for the CURRENT environment. Stocks (DriveWealth US equities) is
  /// not yet cleared for production, so it's hidden on prod builds only — most
  /// visibly on the Investment-account swipe grid — while staying available in
  /// dev/staging for testing. The route/handler stays registered so deep links
  /// and analytics keep resolving.
  static Set<AppServiceName> get _effectiveHiddenServices {
    final hidden = <AppServiceName>{..._hiddenServices};
    if (currentAppEnvironment.isProduction) {
      hidden.add(AppServiceName.stocks);
    }
    // Insurance is admin-gated and hidden by DEFAULT — see
    // FeatureFlags.insuranceVisible. The screens and routes stay compiled in;
    // only the entry points are withheld, so an admin can restore it from the
    // dashboard without a release. Reading the flag here (rather than editing
    // the service lists) keeps every account type and the All-Services search
    // consistent by construction.
    if (!FeatureFlags.insuranceVisible) {
      hidden.add(AppServiceName.insurance);
    }
    // Bulk SMS is admin-gated and hidden by DEFAULT (product decision
    // 2026-09-07) — same mechanics as Insurance: routes/handlers stay
    // compiled in, only the entry points are withheld.
    if (!FeatureFlags.bulkSmsVisible) {
      hidden.add(AppServiceName.bulkSms);
    }
    // CRYPTO ON iOS. Apple restricts crypto, so crypto is HIDDEN on iOS by
    // default — the tile is withheld from every account grid and the
    // All-Services search. It returns when an operator turns
    // feature_cryptoios_available on, or the signed-in user is on the crypto
    // iOS whitelist (so a whitelisted user sees it on iOS regardless). Android
    // and any non-iOS target are unaffected. Routes stay compiled in; only the
    // entry points are withheld, matching Insurance/Bulk SMS above.
    if (!FeatureFlags.cryptoVisibleOnPlatform()) {
      hidden.add(AppServiceName.crypto);
    }
    // VENDOR CAMPAIGNS IS HIDDEN UNLESS THIS USER IS AN ENROLLED VENDOR.
    //
    // Not an admin switch and not an account type — a per-user ROLE, which
    // nothing else in this file expresses. VendorAccess holds the answer the
    // server gave for THIS session, cached in SharedPreferences so it can be
    // read synchronously here; it answers false when unknown, so a failed or
    // not-yet-made call hides the tile rather than offering a scanner that
    // every attempt would be refused by.
    //
    // The quick_service_vendorCampaigns_* switches still apply below, so the
    // feature can be withdrawn from everyone without a release even while
    // vendors are enrolled.
    if (!VendorAccess.isActiveVendor) {
      hidden.add(AppServiceName.vendorCampaigns);
    }
    // Card acceptance is admin-gated and hidden by DEFAULT. Same mechanics as
    // Insurance and Bulk SMS — and doubly warranted here, because the backend
    // ALSO refuses a charge in a market with no certified rail. The toggle
    // controls the entry point; the server controls whether money can move.
    if (!FeatureFlags.cardAcceptanceVisible) {
      hidden.add(AppServiceName.cardAcceptance);
    }
    // WhatsApp/Phone Banking. Admin-gated and hidden by DEFAULT, same
    // mechanics as the three above. The tile opened the Banking Channels hub
    // unconditionally, and these channels are a per-market arrangement (a
    // WhatsApp Business number, a telephony rail for the user's locale), so
    // the entry point was in front of people who could not finish the
    // registration behind it. Routes and deep links stay registered.
    if (!FeatureFlags.phoneBankingVisible) {
      hidden.add(AppServiceName.phoneBanking);
    }
    // RMB cross-border transfers. Hidden by DEFAULT, same chokepoint as the
    // tiles above so the grid, the All-Services search and the reorderable
    // personal grid all agree — a tile hidden in one place and reachable in
    // another is worse than one that is simply not there.
    if (!FeatureFlags.rmbTransferVisible) {
      hidden.add(AppServiceName.rmb);
    }
    // Group Funds. Admin-gated but visible by DEFAULT — unlike the three
    // above, this is a live feature and the switch exists to WITHDRAW it, not
    // to stage a rollout.
    //
    // Same chokepoint for the same reason: the grid, the All-Services search
    // corpus and every per-account-type list are filtered by construction, so
    // turning it off cannot leave a reachable entry point behind in one of
    // them. (Disabling only one CONTRIBUTION TYPE leaves the service visible
    // and is handled in the create flow, not here.)
    //
    // A whitelisted email OVERRIDES the hide, exactly as it does for the
    // quick-service gates below. Without this the whitelist was server-only:
    // the financial-gateway already lets a whitelisted user's
    // GroupAccountService calls through, but the app hid the tile from
    // everyone the switch was off for — including them — so "off for everyone
    // except these emails" was not actually expressible.
    if (!FeatureFlags.groupFundsAvailableFor(FeatureFlags.currentUserEmail())) {
      hidden.add(AppServiceName.groupAccount);
    }
    // Outside NGN, hide every service the region cannot actually complete.
    //
    // This is an allow-list rather than a deny-list on purpose: a service
    // added later is unavailable in a new region until someone deliberately
    // says otherwise, which is the safe direction. A deny-list would expose
    // each new service everywhere by default and only fail when a user in
    // another region tapped into a flow with no rail behind it.
    //
    // Doing it HERE rather than by editing the per-account service lists keeps
    // the grid and the swipe-down search corpus consistent by construction —
    // the same reason the insurance and bulk-SMS gates live here.
    // Per-account-type admin gating.
    //
    // An admin can withhold any quick service from specific account types
    // without a release — "no Lazerspray on a business wallet", say. Done
    // HERE, at the same chokepoint as the insurance/bulk-SMS/locale gates, so
    // the grid and the swipe-down search corpus cannot disagree: a service
    // hidden from the grid must not remain findable by search, or the gate is
    // decorative.
    //
    // Keyed off the account type the grid is CURRENTLY rendering
    // (_lastResolvedAccountType), not the dashboard's notion of active, so
    // switching wallets re-evaluates. An unset gate hides nothing.
    final activeTypeToken =
        (_AppServicesBuilderState._lastResolvedAccountType ??
                VirtualAccountType.personal)
            .name
            .toLowerCase();
    // A whitelisted email OVERRIDES the hide. That is the whole point: ship a
    // service to a few testers while it stays invisible to everyone else.
    //
    // It overrides EVERY switch above as well, the staged-rollout flags
    // included — a tester on the list sees Insurance even while it is off for
    // the world, which is what the list is for. The locale gate below is the
    // one thing it cannot override, and correctly so: there the rail genuinely
    // does not exist in the user's region, so showing the tile would hand them
    // a flow that cannot complete.
    final email = FeatureFlags.currentUserEmail();
    for (final s in getAllServicesUnfiltered()) {
      final key = s.serviceName.name;
      if (FeatureFlags.whitelisted('quick_service_$key', email)) {
        hidden.remove(s.serviceName);
        continue;
      }
      // The per-service WITHDRAWAL switch, for all 39 services.
      //
      // Distinct from `_available`, which leaves the tile on the grid and
      // explains itself on tap (see FeatureFlags.quickServiceVisible). This
      // one removes it from the grid, from the swipe-down search corpus and
      // from every per-account-type list — done here, at the one chokepoint,
      // so those three cannot disagree. A tile hidden in one place and
      // reachable in another is worse than one that is simply not there.
      if (!FeatureFlags.quickServiceVisible(key)) {
        hidden.add(s.serviceName);
        continue;
      }
      if (FeatureFlags.quickServiceHiddenFor(key).contains(activeTypeToken)) {
        hidden.add(s.serviceName);
      }
    }
    if (LocaleGating.restricted) {
      final allowed = FeatureFlags.localeNonNgnServiceNames;
      for (final s in getAllServicesUnfiltered()) {
        if (!allowed.contains(s.serviceName.name.toLowerCase())) {
          hidden.add(s.serviceName);
        }
      }
    }
    return hidden;
  }

  /// Every declared service, with NO visibility filtering applied.
  ///
  /// Separate from [getAllServices] because that one filters by
  /// [_effectiveHiddenServices], and the locale gate inside that getter needs
  /// the full corpus to decide what to hide. Calling the filtered version from
  /// there would recurse.
  static List<AppService> getAllServicesUnfiltered() {
    final seen = <AppServiceName>{};
    final out = <AppService>[];
    for (final s in [
      ..._personalServices,
      ..._businessServices,
      ..._savingsServices,
      ..._investmentServices,
      ..._multiCurrencyServices,
      ..._familyServices,
    ]) {
      if (seen.add(s.serviceName)) out.add(s);
    }
    return out;
  }

  /// Every service across all account types, deduped by name — the corpus the
  /// dashboard swipe-down search filters over so the user can find ANY platform
  /// service (not just the current account's quick tiles).
  /// Whether the ACTIVE account offers a given service.
  ///
  /// The dashboard's discovery sections (Trending crowdfunds, Public groups,
  /// Portfolio, Exchange rates) are not universal: a crowdfund or a public
  /// group belongs to a personal wallet, not to a business or savings pot, and
  /// showing them there offers an action the account cannot take. Rather than
  /// hand-maintain a second per-account mapping for the sections, they ask the
  /// SAME per-account-type service lists the quick-service grid is built from,
  /// so the two can never disagree and a service added to a list is offered in
  /// both places at once.
  ///
  /// Honours the hidden-service gates too (admin flags, locale), so a section
  /// disappears wherever its own service does.
  static bool activeAccountSupports(AppServiceName name) {
    final raw = _servicesForAccountType(_lastResolvedAccountType);
    if (!raw.any((s) => s.serviceName == name)) return false;
    return !_effectiveHiddenServices.contains(name);
  }

  /// See [AppServicesBuilder.activeAccountIsPersonal].
  ///
  /// `main` counts with `personal`: the two share one service list and are the
  /// same wallet to a customer. NULL does NOT — an unresolved account is not
  /// yet known to be personal, and the switch above would otherwise default it
  /// into the personal list.
  static bool activeAccountIsPersonal() =>
      _lastResolvedAccountType == VirtualAccountType.personal ||
      _lastResolvedAccountType == VirtualAccountType.main;

  /// The account type the grid most recently resolved.
  ///
  /// Static because the dashboard's sections are built outside this widget and
  /// must not each re-resolve the active account — that would mean several
  /// independent lookups disagreeing mid-switch.
  static VirtualAccountType? _lastResolvedAccountType;

  /// Public entry point for [AppServicesBuilder.servicesForAccountType].
  static List<AppService> servicesForAccountTypePublic(VirtualAccountType? t) =>
      _servicesForAccountType(t);

  static List<AppService> _servicesForAccountType(VirtualAccountType? t) {
    return switch (t) {
      VirtualAccountType.business => _businessServices,
      VirtualAccountType.savings => _savingsServices,
      VirtualAccountType.investment => _investmentServices,
      VirtualAccountType.usd ||
      VirtualAccountType.gbp ||
      VirtualAccountType.eur =>
        _multiCurrencyServices,
      VirtualAccountType.family => _familyServices,
      _ => _personalServices,
    };
  }

  static List<AppService> getAllServices() {
    final seen = <AppServiceName>{};
    final out = <AppService>[];
    for (final s in [
      ..._personalServices,
      ..._businessServices,
      ..._savingsServices,
      ..._investmentServices,
      ..._multiCurrencyServices,
      ..._familyServices,
    ]) {
      // Keep the search corpus consistent with the grid: a service hidden from
      // the tiles must not be reachable by searching for it either, or the
      // toggle only half-works.
      if (_effectiveHiddenServices.contains(s.serviceName)) {
        continue;
      }
      if (currentAppEnvironment.isProduction &&
          s.serviceName == AppServiceName.stocks) {
        continue;
      }
      if (seen.add(s.serviceName)) out.add(s);
    }
    return out;
  }

  /// The per-account-type source list, BEFORE hiding/ordering. Pulled out so
  /// the reorder gate can ask "is this the personal grid?" without duplicating
  /// the switch (a second copy would drift and silently enable dragging on a
  /// curated list).
  // ── Drag-to-arrange implementation ─────────────────────────────────────────

  /// One draggable + droppable tile.
  ///
  /// Carries its GLOBAL index (page * itemsPerPage + slot) rather than its slot,
  /// so a drop is meaningful across pages — the whole point of the feature is
  /// moving a service to a different slide, and a per-page index could not
  /// express that.
  Widget _buildReorderableTile(AppService service, int globalIndex) {
    final tile = AppServiceBuilder(appService: service);

    return DragTarget<int>(
      // Never accept a drop onto itself: it is a no-op that would still write a
      // "new" order and disable adaptive ordering for nothing.
      onWillAcceptWithDetails: (d) => d.data != globalIndex,
      onAcceptWithDetails: (d) => _moveService(d.data, globalIndex),
      builder: (context, candidate, rejected) {
        final isTarget = candidate.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            // A drop target has to be visible while the finger covers the tile
            // under it, hence a ring rather than a fill.
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isTarget ? _accentColor : Colors.transparent,
              width: 2,
            ),
          ),
          child: LongPressDraggable<int>(
            data: globalIndex,
            // Long-press (not pan) so the carousel keeps its horizontal swipe —
            // a plain drag would fight the pager on every sideways gesture.
            delay: const Duration(milliseconds: 220),
            onDragStarted: () {
              HapticFeedback.mediumImpact();
              setState(() => _draggingIndex = globalIndex);
            },
            onDragEnd: (_) => setState(() => _draggingIndex = null),
            onDraggableCanceled: (_, __) =>
                setState(() => _draggingIndex = null),
            onDragUpdate: _maybeFlipPage,
            feedback: Material(
              color: Colors.transparent,
              child: Opacity(
                opacity: 0.9,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width / _itemsPerRow,
                  child: tile,
                ),
              ),
            ),
            // The vacated slot stays laid out (just faded) so the grid does not
            // reflow under the finger mid-drag.
            childWhenDragging: Opacity(opacity: 0.25, child: tile),
            child: tile,
          ),
        );
      },
    );
  }

  /// Auto-advance the carousel when a drag hovers near either edge.
  ///
  /// This is what makes the arrangement work ACROSS slides: without it a tile
  /// could only ever be dropped on the page it started from, and a user would
  /// have to guess that the feature is page-local. Debounced so holding near an
  /// edge steps one page at a time instead of racing to the end.
  void _maybeFlipPage(DragUpdateDetails details) {
    if (_pageCount <= 1) return;
    final width = MediaQuery.of(context).size.width;
    const edge = 56.0; // generous enough to hit with a fingertip
    final x = details.globalPosition.dx;
    final goLeft = x < edge;
    final goRight = x > width - edge;
    if (!goLeft && !goRight) return;
    if (DateTime.now().difference(_lastEdgeFlip) <
        const Duration(milliseconds: 700)) {
      return;
    }
    final next = goLeft ? _currentIndex - 1 : _currentIndex + 1;
    if (next < 0 || next >= _pageCount) return;
    _lastEdgeFlip = DateTime.now();
    HapticFeedback.selectionClick();
    _carouselController.animateToPage(next);
  }

  /// Apply a move and persist it.
  ///
  /// Works on the FULL ordered list (not the page) so a cross-page move lands
  /// exactly where it was dropped.
  Future<void> _moveService(int from, int to) async {
    final services = _activeServices;
    if (from < 0 || from >= services.length) return;
    if (to < 0 || to >= services.length) return;
    final reordered = [...services];
    final moved = reordered.removeAt(from);
    reordered.insert(to, moved);
    HapticFeedback.lightImpact();
    // saveOrder bumps dashboardLayoutRevision (and turns adaptive off), which
    // is what re-renders the grid — no local setState of the list needed.
    await serviceLocator<ServiceOrderService>()
        .saveOrder(reordered.map((s) => s.serviceName).toList());
    if (!mounted) return;
    if (FeatureFlags.adaptiveQuickServices) return; // defensive; already off
  }

  List<AppService> _rawServicesForActiveAccount() {
    _lastResolvedAccountType = _activeAccountType;
    return _servicesForAccountType(_activeAccountType);
  }

  List<AppService> get _activeServices {
    final raw = _rawServicesForActiveAccount();
    final hidden = _effectiveHiddenServices;
    var filtered = raw.where((s) => !hidden.contains(s.serviceName)).toList();
    // BASIC MODE SHOWS THE MONEY SERVICES AND STOPS.
    //
    // The operator's set, not a compiled one: transfers, bills, gift cards,
    // tap-to-pay, contactless and P2P crypto by default, editable from the
    // console. Everything else is still reachable from "View all" — this
    // narrows the GRID, it does not withdraw a service, so nothing a user
    // could already do stops working.
    //
    // Guarded on the result being non-empty. A console list naming only
    // services this account type does not offer would otherwise leave a
    // business or savings user staring at an empty grid, and an empty grid
    // is indistinguishable from a broken one.
    if (DashboardWidgets.isBasic) {
      final basic = filtered
          .where((s) => DashboardWidgets.showsService(s.serviceName.name))
          .toList();
      if (basic.isNotEmpty) filtered = basic;
    }
    // Only the crowded personal grid is re-ordered; the curated per-type lists
    // (business/savings/investment/multi-currency/family) keep their hand-picked
    // order. `_getServicePages` inherits whatever order we return here.
    if (!identical(raw, _personalServices)) return filtered;
    return _orderPersonalServices(filtered);
  }

  /// Order the personal quick-services grid: Send Funds is ALWAYS first; then
  /// revenue-bearing services lead (by [revenuePriority]). When the user has
  /// turned on adaptive quick services, their most-used services float ahead
  /// (usage count desc) so a frequently-used service lands on the first slide,
  /// with [revenuePriority] as the (unique) tiebreak. Default OFF → pure
  /// revenue-priority order.
  List<AppService> _orderPersonalServices(List<AppService> services) {
    // THE ADMIN'S ORDER OUTRANKS EVERYTHING BELOW, and is applied last so it
    // cannot be undone by anything here. See quick_services_policy.dart for
    // why a low default rank was not enough: revenuePriority already put
    // airtime and data first and kept losing to a saved drag and to adaptive
    // ordering, both per-user state an operator could neither see nor undo.
    final policy = QuickServicePolicy.current();

    // Enforced: the admin order is the WHOLE answer. Skip user arrangement
    // and adaptive entirely rather than computing an order and overwriting
    // it, so the enforced path cannot accidentally inherit either.
    if (policy.enforcedForAll) {
      final ordered = [...services]..sort((a, b) => a
          .serviceName.revenuePriority
          .compareTo(b.serviceName.revenuePriority));
      return applyAdminOrder(ordered, policy, nameOf: (s) => s.serviceName);
    }

    return applyAdminOrder(
      _orderPersonalServicesForUser(services, policy),
      policy,
      nameOf: (s) => s.serviceName,
    );
  }

  /// The user-controlled half of the ordering: their arrangement, then
  /// adaptive, then revenue priority. Only reached when the admin has not
  /// enforced a global order.
  List<AppService> _orderPersonalServicesForUser(
      List<AppService> services, QuickServicePolicy policy) {
    // A HAND-PLACED order outranks everything below it. Usage ordering is a
    // guess the app makes; this is an instruction the user gave by dragging a
    // tile, so it wins — including over the Send Funds pin, because a user who
    // deliberately moved Send Funds meant it.
    //
    // A service with NO hand-placed rank slots in where the DEFAULT order says
    // it belongs among the arranged ones — it is NOT appended to the end.
    //
    // Appending is what the code used to do, and it was a trap. The saved
    // arrangement is a snapshot of the services that existed on the day the
    // user dragged something; every service added or re-keyed afterwards had
    // no rank, so it went to the very end — which, on a paginated grid, is the
    // last page. Airtime and data are ranked 1 and 2 precisely because they
    // are the errands people open the app for several times a week, and they
    // were landing in the final two cells of the second carousel, below
    // everything. One drag years ago permanently hid every service shipped
    // since, and nothing on screen said why.
    //
    // The insertion point is "immediately before the first arranged service
    // that the default order puts AFTER this one". A hand rank still wins
    // outright wherever the user set one, and the moment they drag the new
    // service themselves it gets a rank and this path stops applying to it.
    final ranks = serviceLocator<ServiceOrderService>().ranks();
    if (ranks.isNotEmpty) {
      return orderByUserArrangement<AppService>(
        services,
        ranks: ranks,
        nameOf: (s) => s.serviceName,
      );
    }

    // BOTH have to agree. The user opts in, and the admin may switch
    // adaptive off for everyone — an operator who has set an order should
    // not have usage counts quietly reshuffling it underneath them.
    final adaptive =
        FeatureFlags.adaptiveQuickServices && policy.adaptiveEffective;
    final usage = adaptive
        ? serviceLocator<ServiceUsageService>().counts()
        : const <AppServiceName, int>{};
    final ordered = [...services];
    ordered.sort((a, b) {
      // 1) Send Funds pinned to the very front.
      final aSend = a.serviceName == AppServiceName.sendFunds;
      final bSend = b.serviceName == AppServiceName.sendFunds;
      if (aSend != bSend) return aSend ? -1 : 1;
      // 2) Adaptive: most-used first (only when the toggle is on).
      if (adaptive) {
        final au = usage[a.serviceName] ?? 0;
        final bu = usage[b.serviceName] ?? 0;
        if (au != bu) return bu.compareTo(au);
      }
      // 3) Revenue priority (unique per service → deterministic order).
      return a.serviceName.revenuePriority
          .compareTo(b.serviceName.revenuePriority);
    });
    return ordered;
  }

  /// Default-account header — replaces the generic "Quick Services" with
  /// a personalised "Hi {firstname} 👋" greeting. The wave emoji is
  /// concatenated here (rather than as a separate widget) so the chip
  /// row layout doesn't change. Falls back to "Hi there 👋" when the
  /// auth cubit doesn't have a profile yet so the carousel never shows
  /// an empty header.
  String _personalGreeting() {
    try {
      final profile = context.read<AuthenticationCubit>().currentProfile;
      final first = profile?.user.firstName.trim() ?? '';
      if (first.isEmpty) return 'Hi there 👋';
      return 'Hi $first 👋';
    } catch (_) {
      return 'Hi there 👋';
    }
  }

  /// Whether the header is the customer's NAME rather than an account-type
  /// title. Only the name opens the drawer: "Business Services" is a label for
  /// the grid below it, and making that open a navigation panel would be a
  /// mystery tap.
  bool get _headerIsPersonal => switch (_activeAccountType) {
        VirtualAccountType.business ||
        VirtualAccountType.savings ||
        VirtualAccountType.investment ||
        VirtualAccountType.usd ||
        VirtualAccountType.gbp ||
        VirtualAccountType.eur =>
          false,
        _ => true,
      };

  String get _headerTitle => switch (_activeAccountType) {
        VirtualAccountType.business => "Business Services",
        VirtualAccountType.savings => "Savings Services",
        VirtualAccountType.investment => "Investment Services",
        VirtualAccountType.usd ||
        VirtualAccountType.gbp ||
        VirtualAccountType.eur =>
          "Wallet Services",
        VirtualAccountType.family => "Family Services",
        _ => _personalGreeting(),
      };

  Color get _accentColor => switch (_activeAccountType) {
        VirtualAccountType.business => const Color(0xFF3B82F6),
        VirtualAccountType.savings => const Color(0xFF10B981),
        VirtualAccountType.investment => const Color(0xFFF59E0B),
        VirtualAccountType.usd ||
        VirtualAccountType.gbp ||
        VirtualAccountType.eur =>
          const Color(0xFF14B8A6),
        VirtualAccountType.family => const Color(0xFF2D2B6B),
        _ => const Color.fromARGB(255, 78, 3, 208),
      };

  @override
  void initState() {
    super.initState();
    // Ask the server whether this user is an enrolled vendor. Fire and
    // forget: the Vendor Campaigns tile stays hidden until the answer lands,
    // which is the safe direction, and no user waits on a network call for a
    // tile almost none of them have.
    VendorAccessRefresher.refreshInBackground();
    // SEED THE UNREAD COUNT so the badge is right on a cold start.
    //
    // The conversations cubit was only ever loaded by Send Funds → Select
    // Recipient, so a customer who never opened that screen saw no badge
    // here no matter how many messages were waiting. Fire and forget on the
    // shared singleton: nothing on this card waits for it, and the
    // BlocBuilder repaints when the answer lands.
    serviceLocator<P2PConversationsCubit>().loadConversations();
    // REPLAY THE STAGGER ON AN EXPLICIT REFRESH.
    //
    // _introPlayed makes the tiles animate once and then hold still through
    // every rebuild behind the grid — a balance tick, an account switch, a
    // reorder drag. That is right for incidental rebuilds and wrong for the
    // one gesture that means "show me this again": the user's own pull-to-
    // refresh. Clearing the set lets the sweep run a second time.
    //
    // Only the MANUAL signal fires here. Silent refreshes (login, app-resume,
    // scroll-into-view, WebSocket) deliberately do not, so the grid does not
    // twitch on its own while someone is reading it.
    DashboardRefreshSignal.instance.listenable.addListener(_replayIntro);
    _currentIndex = _stateManager.servicesCarouselIndex;
    _checkActiveAccountType();
    _accountSubscription = _accountManager.accountIdStream.listen((_) {
      _checkActiveAccountType();
    });
    // Re-resolve the grid when the region changes.
    //
    // Which services exist now depends on the active currency (see
    // LocaleGating), and switching region does NOT change the active account
    // id — so without this the user switches to a USD region and keeps looking
    // at the full Naira grid until something else happens to rebuild it.
    try {
      _currencySubscription =
          serviceLocator<LocaleManager>().currencyStream.listen((_) {
        if (!mounted) return;
        // RE-RESOLVE THE ACCOUNT TYPE, not just the locale gates.
        //
        // A region switch re-selects the active account (the cards cubit picks
        // the wallet in the new currency), and _activeAccountType is a cached
        // field only _checkActiveAccountType writes. A plain setState therefore
        // re-filtered the grid for the new currency while still building it
        // from the PREVIOUS account's service list — the "Family Services"
        // header over a personal card. The id-stream listener covers the case
        // where the selection moves; this covers the case where it does not,
        // and is idempotent when both fire.
        _checkActiveAccountType();
        setState(() {});
      });
    } catch (_) {
      // Locale service unavailable (early startup, widget test): the grid
      // simply does not react to a region change, which is the pre-existing
      // behaviour and never worth failing a dashboard build over.
    }
    // Adaptive ordering: load THIS user's local tally (also re-loads after a
    // user switch) and re-sort the grid once it's ready, then merge the
    // server's cross-device counts. Best-effort; never blocks the dashboard.
    if (FeatureFlags.adaptiveQuickServices) {
      final usage = serviceLocator<ServiceUsageService>();
      usage.ensureLoaded().then((_) {
        if (mounted) FeatureFlags.dashboardLayoutRevision.value++;
      });
      usage.syncFromBackend();
    }
    // A hand-placed arrangement is loaded UNCONDITIONALLY — unlike the adaptive
    // tally it is not behind a toggle, and it outranks the default order, so
    // the grid must know about it on the very first build after a fresh install
    // or a user switch. The backend seed only fills in when nothing local
    // exists (see ServiceOrderService.syncFromBackend).
    final order = serviceLocator<ServiceOrderService>();
    order.ensureLoaded().then((_) {
      if (mounted) FeatureFlags.dashboardLayoutRevision.value++;
    });
    order.syncFromBackend();
  }

  @override
  void dispose() {
    DashboardRefreshSignal.instance.listenable.removeListener(_replayIntro);
    _accountSubscription?.cancel();
    _currencySubscription?.cancel();
    super.dispose();
  }

  /// Let the entrance animation run again after a manual refresh.
  void _replayIntro() {
    if (!mounted || _introPlayed.isEmpty) return;
    setState(_introPlayed.clear);
  }

  /// Currency of the active family wallet, used when the canonical resolver has
  /// to CREATE the family_accounts record. Falls back to NGN (the currency of
  /// the auto-provisioned family wallet) if the summary isn't available.
  String _activeFamilyCurrency() {
    try {
      final st = context.read<AccountCardsSummaryCubit>().state;
      if (st is AccountCardsSummaryLoaded) {
        final activeId = _accountManager.activeAccountId;
        final acct = st.accountSummaries.firstWhere(
          (a) => a.spendingAccountId == activeId || a.id == activeId,
          orElse: () => st.accountSummaries.first,
        );
        return acct.currency;
      }
    } catch (_) {}
    return 'NGN';
  }

  void _checkActiveAccountType() {
    if (!mounted) return;
    final activeId = _accountManager.activeAccountId;
    if (activeId == null) return;

    // Look up the account type from the AccountCardsSummaryCubit state
    try {
      final cubitState = context.read<AccountCardsSummaryCubit>().state;
      if (cubitState is AccountCardsSummaryLoaded) {
        final summaries = cubitState.accountSummaries;
        if (summaries.isEmpty) return;

        // Match on spendingAccountId first: a Family & Friends card is
        // activated by its shared virtual-account id (spendingAccountId), not
        // its group id. For every other account type spendingAccountId == id,
        // so the id fallback keeps them working.
        var index =
            summaries.indexWhere((a) => a.spendingAccountId == activeId);
        if (index < 0) index = summaries.indexWhere((a) => a.id == activeId);
        if (index < 0) {
          // THE SELECTION IS NOT IN THIS LIST.
          //
          // This used to fall back to `summaries.first` — which does not
          // resolve the active account, it INVENTS one, and the grid then
          // offers the service set of a wallet the user is not on. Mid-switch
          // the two genuinely disagree for a frame (the rows arrive, the
          // selection follows), so the honest answer is to keep whatever was
          // last resolved and let the next event settle it.
          //
          // Only a grid that has never resolved anything takes the first card,
          // because it has to render something and card 0 is the one on screen.
          if (_activeAccountType != null) return;
          index = 0;
        }
        final activeAccount = summaries[index];
        final accountType = activeAccount.accountTypeEnum;
        final isFamily = accountType == VirtualAccountType.family;
        final isFamilyPending = isFamily &&
            (activeAccount.isFamilyPendingSetup ||
                !activeAccount.isFamilyAccount);
        // Pool VA still minting its NUBAN → spend tiles must not be offered.
        final isFamilyProcessing = isFamily && activeAccount.isFamilyProcessing;
        final familyId = isFamily ? activeAccount.familyAccountId : null;

        if (accountType != _activeAccountType ||
            isFamilyPending != _isFamilyPendingSetup ||
            isFamilyProcessing != _isFamilyProcessing) {
          // Reset the services carousel to the first page ONLY on a real
          // account-type SWITCH (one known type → a different one). On the
          // INITIAL resolution (_activeAccountType == null — e.g. this widget
          // was rebuilt when returning from a service's landing page such as
          // Joint Funds) we must PRESERVE the persisted carousel index so
          // "back" lands on the slide the user launched the service from,
          // instead of snapping to the first slide.
          final isInitialResolution = _activeAccountType == null;
          setState(() {
            _activeAccountType = accountType;
            _isFamilyPendingSetup = isFamilyPending;
            _isFamilyProcessing = isFamilyProcessing;
            _activeFamilyAccountId = familyId;
            if (!isInitialResolution) {
              _currentIndex =
                  0; // Reset carousel position on account type switch
              _stateManager.setServicesCarouselIndex(0);
            }
          });
        }
      }
    } catch (_) {
      // BlocProvider not available yet, keep current state
    }
  }

  // Split services into pages
  /// Whether the grid carries its fixed [QuickServicesMoreTile].
  ///
  /// Only when there is genuinely another page to go to — a navigation tile
  /// that leads nowhere is worse than none, and with 11 or fewer services
  /// everything is already on screen.
  ///
  /// The threshold is `_itemsPerPage - 1` because the tile CONSUMES a cell on
  /// EVERY page: each page then carries 11 services instead of 12. With
  /// exactly 12 services that creates the second page, which is the intended
  /// trade — one service moved one swipe away, in exchange for the carousel
  /// advertising that it can be swiped at all.
  /// Whether the page-turn control takes a GRID CELL.
  ///
  /// Two conditions, and both are necessary. There must be something to turn
  /// to (showsMoreTile), and the operator must have chosen the in-grid
  /// arrangement — the default puts the control on the indicator row instead,
  /// where it reads as a control rather than a service called "More" and
  /// gives the cell back to an actual errand.
  ///
  /// Admin-switchable with no release: the flag arrives on the settings poll,
  /// so flipping it in the dashboard rearranges the next build of this card.
  bool _showMoreTileFor(List<AppService> services) =>
      FeatureFlags.quickServicesMoreInGrid &&
      showsMoreTile(services.length, _itemsPerPage);

  /// Whether a page-turn control is warranted AT ALL, wherever it is drawn.
  ///
  /// Separate from [_showMoreTileFor] because the bottom-row arrangement must
  /// still appear when the grid cell is suppressed — asking the grid question
  /// for the bottom control is how the control vanishes entirely.
  /// Counted from the PAGES, not from the service total.
  ///
  /// It asked `showsMoreTile` — "are there more than 11 services" — which is
  /// the right question only while the grid is giving up a cell. With the
  /// control on the indicator row a 12-service account fits on one page, and
  /// the old rule still rendered a pill reading "More 0" that turned to a page
  /// which did not exist. A control is warranted exactly when there is
  /// somewhere to go.
  bool _pageTurnWarranted(List<AppService> services) =>
      quickServicePageSizes(services.length, _itemsPerPage,
              reservesCell: _showMoreTileFor(services))
          .length >
      1;

  /// Turn the carousel, forward or back. Shared by the grid cell and the
  /// bottom-row pill so the two can never disagree about what the control
  /// does — the reason this was lifted out of the grid's itemBuilder.
  void _turnPage({required bool back}) {
    // Guarded: _pageCount is recomputed on every build, so a tap racing a
    // rebuild that dropped a page (a service gate flipping, an account
    // switch) must not animate past the end — or, going back, onto a page
    // that no longer exists.
    if (_pageCount <= 1) return;
    if (back) {
      // Jump to page one rather than stepping back one at a time: with three
      // or more pages the control is a way OUT of the deep end, and animating
      // through every intermediate page reads as a glitch.
      _carouselController.animateToPage(
        0,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    _carouselController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  /// Index into [_activeServices] for the tile at [indexOnPage] of [pageIndex].
  ///
  /// NOT `pageIndex * _itemsPerPage + indexOnPage`. When the navigation tile
  /// is shown it takes the last cell of every page, so each page carries one
  /// FEWER service and the stride shrinks to match.
  ///
  /// This is load-bearing: a reorder drag reports positions through here and
  /// [_moveService] uses them to index the real list, so an off-by-one moves
  /// the WRONG service — and then persists that order. It is also the stagger
  /// index for the intro animation, which only has to be monotonic.
  int _serviceIndexAt(int pageIndex, int indexOnPage, bool moreTileShown) =>
      serviceIndexAt(pageIndex, indexOnPage, _itemsPerPage,
          moreTileShown: moreTileShown);

  List<List<AppService>> _getServicePages() {
    final services = _activeServices;
    final pages = <List<AppService>>[];
    var cursor = 0;
    // The grid only gives up a cell when the control is actually DRAWN in it.
    // This used to ask the placement-blind question, so with the control on
    // the indicator row (the default) every page reserved a square nothing
    // occupied — the blank slot beside "Exchange" on a full 4x3 page.
    for (final size in quickServicePageSizes(services.length, _itemsPerPage,
        reservesCell: _showMoreTileFor(services))) {
      pages.add(services.sublist(cursor, cursor + size));
      cursor += size;
    }
    return pages;
  }

  // Calculate carousel height based on grid content
  double _calculateCarouselHeight(BuildContext context) {
    final services = _activeServices;
    final screenWidth = MediaQuery.of(context).size.width;
    final containerHorizontalPadding = 16.w * 2;
    final availableWidth = screenWidth - containerHorizontalPadding;

    const crossAxisSpacing = 8.0;
    const mainAxisSpacing = 8.0;
    final childAspectRatio = widget.tileAspectRatio;

    final itemWidth =
        (availableWidth - (crossAxisSpacing.w * (_itemsPerRow - 1))) /
            _itemsPerRow;
    final itemHeight = itemWidth / childAspectRatio;

    // Calculate actual rows needed (may be less than _maxRows for business services)
    final itemsOnFirstPage =
        services.length > _itemsPerPage ? _itemsPerPage : services.length;
    final actualRows =
        (itemsOnFirstPage / _itemsPerRow).ceil().clamp(1, _maxRows);

    final totalHeight =
        (itemHeight * actualRows) + (mainAxisSpacing.h * (actualRows - 1));
    return totalHeight;
  }

  /// The dashboard's service area in a region the platform does not fully
  /// serve yet: whatever still works, plus one line explaining the rest.
  Widget _buildRegionRestrictedServices() {
    final available = _activeServices;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.public_rounded,
                  size: 16.sp, color: const Color(0xFF8E8E93)),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Limited in ${LocaleGating.currentCurrency}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            available.isEmpty
                ? 'No services are available for ${LocaleGating.currentCurrency} '
                    'accounts yet. Switch to your Naira account to continue.'
                : 'Only the services below work with a '
                    '${LocaleGating.currentCurrency} account for now. Switch to '
                    'your Naira account for everything else.',
            style: TextStyle(
              fontSize: 12.sp,
              height: 1.45,
              color: const Color(0xFF8E8E93),
              fontFamily: 'Inter',
            ),
          ),
          if (available.isNotEmpty) ...[
            SizedBox(height: 16.h),
            Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children: [
                for (final service in available)
                  SizedBox(
                    width: 72.w,
                    child: AppServiceBuilder(appService: service),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show family setup CTA when active account is a pending family account
    if (_activeAccountType == VirtualAccountType.family &&
        _isFamilyPendingSetup) {
      return _buildFamilySetupCTA();
    }

    // Pool VA still provisioning its NUBAN → don't offer spend tiles (the debit is
    // blocked server-side until active). Show a clear "setting up" notice instead.
    if (_activeAccountType == VirtualAccountType.family &&
        _isFamilyProcessing) {
      return _buildFamilyProcessingNotice();
    }

    // Regional restriction: say WHY the grid is short.
    //
    // Without this the user in a non-Naira region just sees a near-empty
    // dashboard and no reason for it, which reads as the app failing to load
    // rather than as a deliberate limit they can act on. Also covers the case
    // where an admin clears the allow-list entirely and NOTHING is available —
    // an empty grid with no words is the worst possible version of that.
    if (LocaleGating.restricted) {
      return _buildRegionRestrictedServices();
    }

    final servicePages = _getServicePages();
    // Captured for the edge auto-advance, which runs from a drag callback and
    // therefore cannot read build-local state.
    _pageCount = servicePages.length;
    final carouselHeight = _calculateCarouselHeight(context);
    final activeServices = _activeServices;

    // THE BOTTOM-ROW PAGE TURN, resolved once for the whole card.
    //
    // Shown when a turn is warranted at all AND the operator has not put the
    // control back in the grid. Its label follows the SAME rule as the grid
    // cell — forward everywhere, Back on the last page — because it is the
    // same control in a different place, and a user who learns one must not
    // have to relearn the other.
    final bottomPageTurn = !FeatureFlags.quickServicesMoreInGrid &&
        _pageTurnWarranted(activeServices);
    final bottomTurnGoesBack =
        quickServiceTileGoesBack(_currentIndex, servicePages.length);
    // How many services are still unseen, which is only meaningful going
    // forward. Counted from the pages actually built, so the promise stays
    // true on a middle page and cannot outlive a gate that just closed.
    final bottomTurnRemaining = bottomTurnGoesBack
        ? null
        : activeServices.length -
            servicePages
                .take(_currentIndex + 1)
                .fold<int>(0, (n, page) => n + page.length);
    final accentColor = _accentColor;

    // Clamp index to valid range in case page count changed
    final maxIndex = servicePages.length - 1;
    if (_currentIndex > maxIndex) {
      _currentIndex = maxIndex.clamp(0, maxIndex);
      _stateManager.setServicesCarouselIndex(_currentIndex);
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // TAPPING YOUR OWN NAME OPENS THE DRAWER.
                  //
                  // "Hi Louis 👋" is the only place on the dashboard that names
                  // the customer, and a name is the affordance people reach for
                  // to get to their own account — the avatar in the top bar
                  // already opens the drawer, but it is a 28px circle in the
                  // corner, and nothing suggested the greeting was related to
                  // it.
                  //
                  // Scaffold.maybeOf, NOT Scaffold.of: this grid is also built
                  // inside the all-services sheet and the showcase layout,
                  // where there may be no Scaffold with a drawer above it.
                  // Scaffold.of THROWS in that case, which would crash the
                  // dashboard's biggest card to serve a convenience tap. A null
                  // scaffold or one with no drawer simply does nothing.
                  GestureDetector(
                    onTap: _headerIsPersonal
                        ? () {
                            final scaffold = Scaffold.maybeOf(context);
                            if (scaffold?.hasDrawer ?? false) {
                              scaffold!.openDrawer();
                            }
                          }
                        : null,
                    // Opaque so the whole text block takes the tap, including
                    // the padding around the glyphs — a tap target the size of
                    // the text's ink only is one most thumbs miss.
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      _headerTitle,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  if (_activeAccountType == VirtualAccountType.business) ...[
                    SizedBox(width: 6.w),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'PRO',
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              // "View all" shows for EVERY account type, business included.
              //
              // It used to be hidden for business with no comment explaining
              // why — and unlike every other decision in this file, there was
              // no reason recorded, which is what gave it away as an
              // oversight rather than a choice. The sheet is handed
              // `activeServices`, which is already the account-type-correct
              // set, so a business user sees their 11 business services and
              // nothing else. Hiding it cost them the searchable list every
              // other account type gets, for no stated benefit.
              GestureDetector(
                onTap: () =>
                    showAllServicesBottomSheet(context, activeServices),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "View All",
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14.sp,
                        color: accentColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // WHY THE TILES WILL NOT MOVE.
          //
          // Only on the personal grid, and only when the admin has actually
          // taken the arrangement away. A long-press that does nothing reads
          // as a broken screen — the user cannot tell "locked" from "not
          // working", and the one who can tell them is us. One quiet line,
          // not a banner: it explains a gesture most users will never try.
          if (_reorderEnabled && _servicePolicy.lockReason != null) ...[
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                children: [
                  Icon(Icons.lock_outline_rounded,
                      size: 13.sp, color: const Color(0xFF9CA3AF)),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      _servicePolicy.lockReason!,
                      style: TextStyle(
                        fontSize: 11.sp,
                        height: 1.3,
                        color: const Color(0xFF9CA3AF),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Services Carousel
          CarouselSlider.builder(
            carouselController: _carouselController,
            itemCount: servicePages.length,
            options: CarouselOptions(
              height: carouselHeight, // Dynamic height based on content
              viewportFraction: 1.0,
              enlargeCenterPage: false,
              enableInfiniteScroll: false,
              initialPage: _currentIndex,
              onPageChanged: (index, reason) {
                setState(() => _currentIndex = index);
                // Persist carousel position for navigation restoration
                _stateManager.setServicesCarouselIndex(index);
              },
            ),
            itemBuilder: (context, pageIndex, realIndex) {
              final servicesOnPage = servicePages[pageIndex];
              // EVERY page ends in the navigation tile, not just page one.
              //
              // Page one alone solved discovery and created its mirror image:
              // a user who tapped "More" landed on page two with nothing
              // offering the way back, so the return trip was the same
              // undiscoverable swipe the tile exists to compensate for. The
              // dots are feedback, not an invitation — they were not enough
              // going out and they are not enough coming back.
              //
              // Reserving a cell on every page also keeps the geometry
              // identical slide to slide, so the grid does not reflow mid-
              // swipe. The last page's tile points BACK, because "More" there
              // would be a control that does nothing.
              final moreTileShown = _showMoreTileFor(activeServices);
              // Resolved ONCE per build rather than per tile: twenty tiles
              // parsing the same CSVs twenty times is work on the frame that
              // renders the dashboard.
              final servicePolicy = _servicePolicy;
              final showMoreHere = moreTileShown;
              final tileGoesBack =
                  quickServiceTileGoesBack(pageIndex, servicePages.length);
              // On the LAST page the tile takes the first cell of the final
              // row rather than trailing the last service. Going forward it
              // reads as "and then more", which belongs where the eye already
              // is; coming back it is the way OUT, and at the start of the
              // last row it reads as a control instead of another service.
              final navIndex = navTileIndexOnPage(
                servicesOnPage.length,
                _itemsPerRow,
                isLastPage: tileGoesBack,
              );

              return GridView.builder(
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _itemsPerRow,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 8.h,
                  childAspectRatio: widget.tileAspectRatio,
                ),
                itemCount: servicesOnPage.length + (showMoreHere ? 1 : 0),
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  // The extra cell, always last — bottom-right of page one.
                  // Deliberately NOT wrapped in _buildReorderableTile: it is
                  // neither a drag source nor a drop target, so it cannot be
                  // moved and nothing can be dropped onto it. Its position is
                  // a property of the grid, not of any service, so it stays
                  // put however the user rearranges everything else.
                  if (showMoreHere && index == navIndex) {
                    // How many services the user has NOT seen yet, which is
                    // only meaningful going forward. Counting from this page's
                    // own offset rather than page one's length, so the promise
                    // stays true on a middle page.
                    final seenThrough = _serviceIndexAt(pageIndex,
                            servicesOnPage.length - 1, moreTileShown) +
                        1;

                    return QuickServicesMoreTile(
                      back: tileGoesBack,
                      label: tileGoesBack ? 'Back' : 'More',
                      remainingCount: tileGoesBack
                          ? null
                          : activeServices.length - seenThrough,
                      onTap: () => _turnPage(back: tileGoesBack),
                    );
                  }
                  // The tile displaces one cell, so every cell after it maps
                  // one service earlier. A reorder drag reports positions
                  // through here, so an off-by-one moves a service the user
                  // never touched — and persists it.
                  final slot = showMoreHere
                      ? serviceSlotForCell(index, navIndex)
                      : index;
                  final service = servicesOnPage[slot];
                  // Stagger across the whole grid, not within the page, so
                  // page two does not restart the sweep from zero. This is
                  // also the index reorder drags report, so it has to account
                  // for the cell the More tile consumed.
                  final staggerIndex =
                      _serviceIndexAt(pageIndex, slot, moreTileShown);
                  // Reorder is only offered on the PERSONAL grid — the other
                  // account types carry a hand-picked order that is not the
                  // user's to rearrange.
                  //
                  // AND only where the admin allows it. A tile the admin has
                  // ordered or locked renders as a plain tile with no drag
                  // affordance: allowing the gesture would write a hand-rank
                  // that outranks the admin order on the very next build, so
                  // the drag would appear to work and then silently undo
                  // itself. The policy is read from SharedPreferences, which
                  // the settings poll filled in the background long before
                  // anyone touched a tile — nothing on this path awaits.
                  if (!_reorderEnabled ||
                      !servicePolicy.isDraggable(service.serviceName)) {
                    return ServiceTileScaleIn(
                      id: service.serviceName.name,
                      index: staggerIndex,
                      played: _introPlayed,
                      child: AppServiceBuilder(appService: service),
                    );
                  }
                  // THE PERSONAL GRID DID NOT ANIMATE AT ALL.
                  //
                  // Reorder is offered only on the PERSONAL account, which is
                  // the dashboard almost everyone opens — and this branch
                  // returned the bare tile, so the intro above ran for every
                  // account type EXCEPT the common one. The grid appeared
                  // fully formed, which is exactly what ServiceTileScaleIn
                  // exists to avoid.
                  //
                  // The original concern was real but narrower than "do not
                  // wrap": a scale animating WHILE a drag is in progress makes
                  // the tile jump away from the finger. So the wrapper is
                  // skipped only while a drag is actually active. Outside a
                  // drag it is safe, because ServiceTileScaleIn is one-shot —
                  // after its 260ms it holds the controller at 1.0, and
                  // ScaleTransition at 1.0 is an identity transform that
                  // cannot move the tile under the finger. A drag also needs
                  // a long-press to start, which cannot complete before the
                  // intro has.
                  if (_draggingIndex != null) {
                    return _buildReorderableTile(service, staggerIndex);
                  }
                  return ServiceTileScaleIn(
                    id: service.serviceName.name,
                    index: staggerIndex,
                    played: _introPlayed,
                    child: _buildReorderableTile(service, staggerIndex),
                  );
                },
              );
            },
          ),

          // Drag hint. The ability to move a tile to ANOTHER slide is invisible
          // otherwise — a user would reasonably assume the arrangement is
          // page-local and never try. Shown only while actually dragging, and
          // only when there IS another page to reach.
          if (_draggingIndex != null && servicePages.length > 1) ...[
            SizedBox(height: 6.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.swipe_outlined,
                    size: 13.sp, color: accentColor.withValues(alpha: 0.75)),
                SizedBox(width: 5.w),
                Text(
                  'Hold near the edge to move it to another page',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: accentColor.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ],

          // Carousel indicators, with the Financial Connections entry pinned
          // to the trailing edge of the same row.
          //
          // NOT A SERVICE TILE. It was briefly added to the grid, which was
          // wrong twice over: it competed for a quick-action slot it does not
          // deserve, and the thing it opens is an existing PAGE, not an
          // errand you run from a tile. It belongs here — a quiet affordance
          // on the edge of the card, present on every page.
          //
          // A Stack rather than a Row so the dots keep their true centre: put
          // the icon in the row and the dots shift left by half its width,
          // which reads as a misalignment on a card that is otherwise
          // symmetrical.
          // Tight to the last row of tiles. The dots and the corner icon are
          // an affordance on the edge of the card, not a section of their
          // own, and the gap made the card read as having a footer.
          SizedBox(
            // 26.h, down from 28.h plus a 3.h gap above — a real tightening
            // against the last row of tiles, but NOT below the icon's own
            // height. At 22.h the glyph itself was taller than its row and
            // clipped, which is the sort of fix that trades one complaint
            // for another.
            height: 26.h,
            child: Stack(
              alignment: Alignment.center,
              // THE BADGE SITS PROUD OF THE ICON'S CORNER, so this Stack must
              // not clip. It defaults to Clip.hardEdge, which silently cut
              // the pill off at the row boundary — visible as a half-drawn
              // dot, or nothing at all on a low count.
              clipBehavior: Clip.none,
              children: [
                if (servicePages.length > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      servicePages.length,
                      (index) => AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        width: _currentIndex == index ? 24.w : 8.w,
                        height: 8.h,
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? accentColor
                              : accentColor.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                  ),
                // THE TWO CONTROLS BRACKET THE DOTS, OR SHARE A CORNER.
                //
                // With the page-turn control on this row (the default) it
                // takes the TRAILING edge — the side the eye leaves on, and
                // the side "View All" already uses for the same kind of
                // "there is more" promise at the top of the card. Financial
                // Connections then moves to the LEADING edge rather than
                // stacking beside it: two controls in one corner read as a
                // toolbar, and the dots lose their frame.
                //
                // With the control back in the grid, this row has only one
                // occupant and Financial Connections keeps the trailing edge
                // it has always had.
                if (bottomPageTurn) ...[
                  Positioned(
                    left: 4.w,
                    child: _buildFinancialConnectionsCta(accentColor),
                  ),
                  Positioned(
                    right: 4.w,
                    child: _buildPageTurnPill(
                      accentColor,
                      back: bottomTurnGoesBack,
                      remaining: bottomTurnRemaining,
                    ),
                  ),
                ] else
                  Positioned(
                    right: 4.w,
                    child: _buildFinancialConnectionsCta(accentColor),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The page-turn control, as a pill on the indicator row.
  ///
  /// STYLED FROM "VIEW ALL", BUT FILLED. The section already has a pill that
  /// says "there is more this way" — the View All at the top right — and
  /// reusing its geometry means a user does not have to learn a second shape
  /// for the same kind of promise. It is FILLED brand rather than the 10%
  /// tint, because View All opens a sheet you come back from while this one
  /// moves the card underneath you: the more consequential control carries
  /// the more prominent weight.
  ///
  /// The arrow follows the direction of travel and the label flips to "Back"
  /// on the last page, matching the grid cell exactly — same words, same
  /// rule, same corner, wherever the operator has put it.
  Widget _buildPageTurnPill(
    Color accentColor, {
    required bool back,
    int? remaining,
  }) {
    final label = back ? 'Back' : 'More';
    // THE COUNT IS NOT PRINTED ON THE PILL.
    //
    // It used to render as "More 11", which reads as a service named "More 11"
    // — the one thing the whole page-turn design is trying not to look like —
    // and it sits beside a page-dot indicator that already says there is
    // another page. A number there answers a question nobody asked while
    // making the control itself less legible.
    //
    // It is KEPT for the screen reader, where the opposite is true: a
    // non-visual user has no page dots, so "Show 11 more services" is the only
    // place the shape of what is hidden can be stated. Hence showCount still
    // exists and still guards against a meaningless "0".
    final showCount = !back && remaining != null && remaining > 0;
    return Semantics(
      button: true,
      label: back
          ? 'Back to the first page of services'
          : showCount
              ? 'Show $remaining more services'
              : 'Show more services',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          _turnPage(back: back);
        },
        // Opaque so the whole pill answers the tap, not just the glyphs.
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (back) ...[
                Icon(Icons.arrow_back_rounded,
                    size: 14.sp, color: Colors.white),
                SizedBox(width: 4.w),
              ],
              Text(
                // Always the bare word — see _buildPageTurnPill's note on why
                // the count is announced but not drawn.
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              if (!back) ...[
                SizedBox(width: 4.w),
                Icon(Icons.arrow_forward_rounded,
                    size: 14.sp, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The Financial Connections entry point.
  ///
  /// Opens the FINANCIAL CONNECTIONS page — the messaging surface, the same
  /// one the dashboard tile and the send-funds sheet open.
  ///
  /// It used to open the linked-banks page instead, which never matched the
  /// glyph beside it (mark_unread_chat_alt — a conversation, not a bank) and
  /// never matched where the other two entry points to this feature go. A
  /// customer tapping a message icon and landing on a list of banks has to
  /// work out for themselves that they took a wrong turn.
  ///
  /// Deliberately an ICON rather than a labelled tile: it is a place you go to
  /// check something, not a service you perform, and giving it a grid slot
  /// pushed a real errand off page one.
  Widget _buildFinancialConnectionsCta(Color accentColor) {
    // UNREAD COUNT, LIVE — the same source and the same arithmetic as the
    // icon on Send Funds → Select Recipient, so the two can never disagree
    // about how many messages are waiting.
    //
    // BlocBuilder on the SHARED singleton cubit, not a local copy: the count
    // has to fall to zero the moment the customer reads a conversation, and a
    // second instance would hold its own stale total. Returning from the
    // list also reloads, because messages can be read there without this
    // widget ever rebuilding.
    return BlocBuilder<P2PConversationsCubit, P2PConversationsState>(
      bloc: serviceLocator<P2PConversationsCubit>(),
      builder: (context, p2pState) {
        final unreadCount = p2pState is P2PConversationsLoaded
            ? p2pState.totalUnread + p2pState.requestCount
            : 0;
        return _financialConnectionsIcon(accentColor, unreadCount);
      },
    );
  }

  Widget _financialConnectionsIcon(Color accentColor, int unreadCount) {
    return Semantics(
      button: true,
      label: unreadCount > 0
          ? 'Financial connections, $unreadCount unread'
          : 'Financial connections',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20.r),
          onTap: () {
            // INSTRUMENTED on purpose. This control was reported as still
            // opening the linked-banks screen after the destination was
            // changed, and nothing in the source can produce that: there is
            // one definition of this CTA, '/financial-connections' is
            // declared once and registered once, and the screen it names has
            // no path to linked banks. Logging the route actually requested
            // settles which of those assumptions is wrong, instead of
            // another theory.
            AppLogger.event('quick_services', 'financial_connections_tap',
                screen: 'dashboard',
                fields: {'route': AppRoutes.financialConnections});
            // Reload on return: a conversation read on that screen must clear
            // the badge here without waiting for anything else to rebuild.
            Get.toNamed(AppRoutes.financialConnections)?.then((_) {
              serviceLocator<P2PConversationsCubit>().loadConversations();
            });
          },
          child: Padding(
            // Generous around a small glyph: the tap target has to clear the
            // minimum even though the icon does not.
            padding: EdgeInsets.all(6.w),
            // Clip.none so the pill may sit proud of the glyph's corner. The
            // TAP TARGET is the padded icon beneath it, which stays inside
            // the row — a badge drawn outside its parent is not hit-testable,
            // and a customer tapping the number itself must still open the
            // list.
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.mark_unread_chat_alt_outlined,
                  size: 20.sp,
                  color: accentColor,
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: -5.w,
                    top: -5.h,
                    child: Container(
                      // Same pill as Select Recipient: red, 18 minimum so a
                      // single digit stays circular, widening only when the
                      // number needs it, and capped at 99+ so a busy inbox
                      // cannot push it across the card.
                      padding: EdgeInsets.symmetric(
                        horizontal: unreadCount > 9 ? 4.w : 0,
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16.w,
                        minHeight: 16.w,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        unreadCount > 99 ? '99+' : '$unreadCount',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFamilyProcessingNotice() {
    const accent = Color(0xFF2D2B6B);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF2D2D2D)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22.w,
            height: 22.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Setting up your account',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4.h),
                Text(
                  'We\'re creating your account details. You\'ll be able to send money and pay bills once it\'s ready.',
                  style: TextStyle(
                      color: const Color(0xFF9CA3AF),
                      fontSize: 12.sp,
                      height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilySetupCTA() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1A3E), Color(0xFF2D2B6B)],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1A3E).withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.family_restroom,
            color: Colors.white.withValues(alpha: 0.9),
            size: 48.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            'Complete Your Family Account Setup',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            'Add members and configure how funds are distributed among your family.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13.sp,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: _isResolvingFamilyId
                  ? null
                  : () async {
                      if (_activeFamilyAccountId != null) {
                        Get.toNamed(AppRoutes.familyActivationSetup,
                            arguments: {'familyId': _activeFamilyAccountId});
                      } else {
                        // familyAccountId unknown — resolve-or-create through the SAME
                        // canonical path the account-card "Get Started" uses, so this
                        // "Setup Now" card converges on the same activation-setup screen
                        // instead of dead-ending into the separate "create another"
                        // carousel (the flow/backend divergence this consolidates).
                        setState(() => _isResolvingFamilyId = true);
                        try {
                          final familyCubit =
                              serviceLocator<FamilyAccountCubit>();
                          final familyId =
                              await familyCubit.resolveOrCreatePendingFamilyId(
                            currency: _activeFamilyCurrency(),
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
                                  : 'Could not set up your family account. Please try again.',
                              backgroundColor: const Color(0xFFEF4444)
                                  .withValues(alpha: 0.9),
                              colorText: Colors.white,
                              snackPosition: SnackPosition.TOP,
                            );
                          }
                        } catch (_) {
                          Get.snackbar(
                            'Error',
                            'Failed to load family account. Please try again.',
                            backgroundColor:
                                const Color(0xFFEF4444).withValues(alpha: 0.9),
                            colorText: Colors.white,
                            snackPosition: SnackPosition.TOP,
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isResolvingFamilyId = false);
                          }
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1A1A3E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
                elevation: 0,
              ),
              child: _isResolvingFamilyId
                  ? LazerVaultLoader.small()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.settings_rounded, size: 18.sp),
                        SizedBox(width: 8.w),
                        Text(
                          'Setup Now',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
