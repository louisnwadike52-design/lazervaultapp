import 'package:lazervault/core/config/feature_flags.dart';

abstract class AppRoutes {
  static const String root = '/';
  // No splash/auth-check route — boot destination is resolved in main()
  // before runApp(), so the GetMaterialApp opens directly on the real
  // destination route while the native Android splash stays up behind.
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String home = '/home';
  static const String newCard = '/new-card';
  static const String cameraScan = '/camera-scan';
  static const String uploadImage = '/upload-image';
  static const String selectRecipient = '/select-recipient';
  // Transparent host for the short-flow "quick send" to a KNOWN recipient
  // (chat/QR/repeat autoContinue). Same screen + cubits as selectRecipient but
  // registered opaque:false so the amount sheet presents directly over the
  // caller with no opaque intermediate flashing on open/close.
  static const String quickSend = '/quick-send';
  static const String addRecipient = '/add-recipient';
  static const String qrScanner = '/qr-scanner';
  static const String myQRCode = '/my-qr-code';
  static const String splitBills = '/split-bills';
  static const String createSplitBill = '/split-bills/create';
  static const String splitBillDetail = '/split-bills/detail';
  static const String paySplitBill = '/split-bills/pay';
  static const String splitBillReceipt = '/split-bills/receipt';
  static const String invoice = '/invoice';
  static const String invoiceList = '/invoice/list';
  static const String createInvoice = '/invoice/create';
  static const String invoiceDetails = '/invoice/details';
  static const String invoicePreview = '/invoice/preview';
  static const String invoicePayment = '/invoice/payment';
  static const String invoiceProcessing = '/invoice/processing';
  static const String incomingTaggedInvoices = '/invoice/incoming-tagged';
  static const String outgoingTaggedInvoices = '/invoice/outgoing-tagged';
  static const String invoiceItemPayment = '/invoice/item-payment';
  static const String invoicePaymentReceipt = '/invoice/payment-receipt';
  static const String sendFunds = '/send-funds';
  static const String initiateSendFunds = '/initiate-send-funds';
  static const String chatbotTransfer = '/chatbot-transfer';
  static const String transferProcessing = '/transfer-processing';
  static const String transferProof = '/transfer-proof';
  static const String inputPin = '/input-pin';
  static const String sendFundReceipt = '/send-funds-receipts';
  static const String reviewFundsTransfer = '/review-funds-transfer';
  // Bills Hub Route
  static const String billsHub = '/bills';

  // Electricity Bill Payment Routes
  // Foreign-currency (USD/GBP/EUR) virtual-account activation — the Fincra
  // FCY KYC flow. Args: {'currency': 'USD'|'GBP'|'EUR'}.
  static const String fcyActivation = '/accounts/fcy-activation';

  static const String electricityBillHome = '/electricity-bill';
  static const String electricityBillMeterInput =
      '/electricity-bill/meter-input';
  static const String electricityBillConfirmation =
      '/electricity-bill/confirmation';
  static const String electricityBillProcessing =
      '/electricity-bill/processing';
  static const String electricityBillReceipt = '/electricity-bill/receipt';
  static const String electricityBillHistory = '/electricity-bill/history';
  static const String electricityBillBeneficiaries =
      '/electricity-bill/beneficiaries';
  static const String electricityBillAutoRecharge =
      '/electricity-bill/auto-recharge';
  static const String electricityBillReminders = '/electricity-bill/reminders';
  static const String electricityBillCreateReminder =
      '/electricity-bill/reminders/create';

  // Cable TV Routes
  static const String cableTVHome = '/cable-tv';
  static const String cableTVSmartCardInput = '/cable-tv/smart-card-input';
  static const String cableTVPackageSelection = '/cable-tv/package-selection';
  static const String cableTVPaymentConfirmation =
      '/cable-tv/payment-confirmation';
  static const String cableTVPaymentProcessing = '/cable-tv/payment-processing';
  static const String cableTVPaymentReceipt = '/cable-tv/payment-receipt';
  static const String cableTVBeneficiaries = '/cable-tv/beneficiaries';
  static const String cableTVAutoRecharge = '/cable-tv/auto-recharge';
  static const String cableTVAutoRechargeCreate =
      '/cable-tv/auto-recharge/create';
  static const String cableTVReminders = '/cable-tv/reminders';
  static const String cableTVReminderCreate = '/cable-tv/reminders/create';
  static const String cableTVHistory = '/cable-tv/history';

  // Internet Bill Routes
  static const String internetBillHome = '/internet-bill';
  static const String internetAccountInput = '/internet-bill/account-input';
  static const String internetPackageSelection =
      '/internet-bill/package-selection';
  static const String internetPaymentConfirmation =
      '/internet-bill/payment-confirmation';
  static const String internetPaymentProcessing =
      '/internet-bill/payment-processing';
  static const String internetPaymentReceipt = '/internet-bill/payment-receipt';
  // Quick-access sub-pages — mirror the data bundles sub-page set
  // so the internet landing has the same Saved / Rollover / Reminders
  // / History entry points.
  static const String internetBillSaved = '/internet-bill/saved';
  static const String internetBillRollover = '/internet-bill/rollover';
  static const String internetBillRolloverCreate =
      '/internet-bill/rollover/create';
  static const String internetBillReminders = '/internet-bill/reminders';
  static const String internetBillReminderCreate =
      '/internet-bill/reminders/create';
  static const String internetBillHistory = '/internet-bill/history';

  // Education PIN Routes
  static const String educationHome = '/education';
  static const String educationPurchase = '/education/purchase';
  static const String educationPaymentConfirmation =
      '/education/payment-confirmation';
  static const String educationPaymentProcessing =
      '/education/payment-processing';
  static const String educationPinResult = '/education/pin-result';
  static const String educationHistory = '/education/history';
  static const String educationPinDetails = '/education/pin-details';
  static const String educationSavedCandidates = '/education/saved-candidates';
  static const String educationReminders = '/education/reminders';
  static const String educationRemindersCreate = '/education/reminders/create';

  // Water Bill Routes (Refactored)
  static const String waterBillHome = '/water-bill';
  static const String waterBillCustomerInput = '/water-bill/customer-input';
  static const String waterBillPaymentConfirmation =
      '/water-bill/payment-confirmation';
  static const String waterBillPaymentProcessing =
      '/water-bill/payment-processing';
  static const String waterBillPaymentReceipt = '/water-bill/payment-receipt';
  static const String waterBillHistory = '/water-bill/history';
  static const String waterBillSavedAccounts = '/water-bill/saved-accounts';
  static const String waterBillAutoRecharge = '/water-bill/auto-recharge';
  static const String waterBillAutoRechargeCreate =
      '/water-bill/auto-recharge/create';
  static const String waterBillReminders = '/water-bill/reminders';
  static const String waterBillRemindersCreate = '/water-bill/reminders/create';

  // Data Bundles Routes
  static const String dataBundlesHome = '/data-bundles';
  static const String dataBundlesPlanSelection = '/data-bundles/plan-selection';
  static const String dataBundlesRecipientInput =
      '/data-bundles/recipient-input';
  static const String dataBundlesPaymentConfirmation =
      '/data-bundles/payment-confirmation';
  static const String dataBundlesPaymentProcessing =
      '/data-bundles/payment-processing';
  static const String dataBundlesPaymentReceipt =
      '/data-bundles/payment-receipt';
  static const String autoRenewManagement = '/data-bundles/auto-renew';
  // International data (Reloadly-backed) — mirrors intl_airtime structure.
  // Reuses Reloadly's /operators?dataOnly=true and /topups endpoints per
  // provider docs (same audience as airtime; no separate API).
  static const String intlDataCountrySelection =
      '/data-bundles/intl/country-selection';
  static const String intlDataOperatorSelection =
      '/data-bundles/intl/operator-selection';
  static const String intlDataBundleSelection =
      '/data-bundles/intl/bundle-selection';
  static const String intlDataReview = '/data-bundles/intl/review';
  static const String intlDataReceipt = '/data-bundles/intl/receipt';
  // Alias for the consolidated single-screen purchase flow so code
  // mirroring the intl_airtime convention (AppRoutes.intlAirtimePurchase
  // is a single entry point) keeps its `Get.toNamed(intlDataPurchase)`
  // call sites readable. Resolves to the same screen as
  // intlDataCountrySelection in app_router.dart.
  static const String intlDataPurchase = '/data-bundles/intl/purchase';
  static const String intlDataCheckout = '/data-bundles/intl/checkout';
  static const String intlDataProcessing = '/data-bundles/intl/processing';
  // Shared data utilities: beneficiaries, rollover (auto-recharge for
  // data), reminders, and the all-flows history view with a `scope` arg
  // ('local'|'intl') mirroring airtimeHistory.
  static const String dataBundlesBeneficiaries = '/data-bundles/beneficiaries';
  static const String dataBundlesRollover = '/data-bundles/rollover';
  static const String dataBundlesRolloverCreate =
      '/data-bundles/rollover/create';
  static const String dataBundlesReminders = '/data-bundles/reminders';
  static const String dataBundlesReminderCreate =
      '/data-bundles/reminders/create';
  static const String dataBundlesHistory = '/data-bundles/history';
  // International data management screens — filter the shared
  // data_beneficiaries / data_auto_recharges / data_reminders tables
  // by country_code != 'NG'.
  static const String intlDataBeneficiaries =
      '/data-bundles/intl/beneficiaries';
  static const String intlDataAutoRecharge = '/data-bundles/intl/auto-recharge';
  static const String intlDataAutoRechargeCreate =
      '/data-bundles/intl/auto-recharge/create';
  static const String intlDataReminders = '/data-bundles/intl/reminders';
  static const String intlDataReminderCreate =
      '/data-bundles/intl/reminders/create';

  // Subscription Tracker Routes
  static const String subscriptionDashboard = '/subscriptions/dashboard';
  static const String subscriptionDetail = '/subscriptions/detail';

  static const String flights = '/flights';
  static const String payInvoice = '/pay-invoice';
  static const String crypto = '/crypto';
  static const String stocks = '/stocks';
  static const String transactionHistory = '/transaction-history';

  // New Transaction History Routes (Redesigned)
  static const String dashboardTransactionHistory = '/transactions/dashboard';
  static const String serviceTransactionHistory = '/transactions/service';
  // Hydrating loader for a notification deep link that names a transaction by
  // id/reference rather than carrying the record. Fetches the row, then
  // REPLACES itself with the real receipt — or with the owning service's
  // history when the id cannot be resolved. Never pushed from the UI; the
  // notification resolver is its only caller.
  // Arguments: {'id': String, 'serviceType': TransactionServiceType?}
  static const String transactionDeepLink = '/transactions/open';
  // Backend-rendered account statement export (PDF / CSV uploaded to
  // storage-service; user gets a download URL). Distinct from the
  // existing local export sheet which renders client-side and shares
  // immediately.
  static const String statementExport = '/transactions/statement-export';

  // WhatsApp Integration Routes
  static const String whatsappBanking = '/whatsapp-banking';
  static const String whatsappLinking = '/whatsapp-banking/linking';
  static const String whatsappSecurity = '/whatsapp-banking/security';
  static const String whatsappConfirm = '/whatsapp-banking/confirm';
  static const String reviewTransferFunds = '/review-transfer-funds';
  static const String profileSettings = '/profile-settings';
  static const String languages = '/profile-settings/languages';
  static const String myAccount = '/profile-settings/my-account';

  /// The support ticket list, and the destination a "support replied" push
  /// points at.
  ///
  /// WHY IT NEEDED A NAME. Every caller reached this screen with
  /// `Get.to(() => const SupportTicketsScreen())`, which is fine from a button
  /// but unusable from a notification: NotificationTarget routes by NAME so a
  /// renamed route breaks the build instead of silently dead-ending a link.
  /// Without it, a support reply had nowhere to point and the push resolved to
  /// the account screen — the user was told support had replied and then shown
  /// their profile.
  static const String supportTickets = '/support/tickets';

  /// THE IN-APP SUPPORT DESK, for operators with support access.
  ///
  /// Distinct from [supportTickets], which is the CUSTOMER's own ticket list.
  /// They must never share a route: an agent sent to supportTickets by a desk
  /// push would be shown their own (probably empty) tickets while a customer
  /// waited — and `_is(type, 'support')` matches "support_desk" too, which is
  /// exactly how that would happen if the resolver did not branch first.
  static const String supportDesk = '/support/desk';

  /// Admin-only read-only "view as user" directory. Gated before push and
  /// enforced server-side at both endpoints; a non-admin who reaches it sees
  /// an empty list and a 403.
  static const String impersonationSearch = '/admin/view-as-user';
  static const String setFingerPrint = '/profile-settings/set-fingerprint';
  static const String changePin = '/profile-settings/change-pin';
  static const String depositFunds = '/profile-settings/deposit-funds';
  static const String withdrawFunds = '/profile-settings/withdraw-funds';
  static const String cbCurrencyExchange =
      '/profile-settings/cb-currency-exchange';
  static const String currencyDeposit = '/currency-deposit';
  // Currency Exchange Routes (Consolidated Flow)
  static const String exchangeHome = '/exchange';
  static const String exchangeRecipient = '/exchange/recipient';
  static const String exchangeProcessing = '/exchange/processing';
  static const String exchangeReceipt = '/exchange/receipt';
  static const String exchangeDetail = '/exchange/detail';
  static const String exchangeHistory = '/exchange/history';

  // Legacy aliases (for navigation from other screens)
  static const String currencyExchange = '/exchange';

  // Deposit Flow Routes
  static const String depositMethodSelection = '/deposit/method-selection';
  static const String depositAmount = '/deposit/amount';
  static const String depositReview = '/deposit/review';
  static const String depositSuccess = '/deposit/success';

  static const String signUp = '/auth/sign-up';
  static const String signIn = '/auth/sign-in';
  static const String emailSignIn = '/auth/email-sign-in';
  static const String passcodeLogin = '/auth/passcode-login';

  // Phone + Passcode authentication mode (admin-selected via auth_mode).
  // Signup journey: phoneEntry → phoneOtp → phonePasscodeCreate →
  // phonePersonalDetails (name + required email, submits signup) →
  // (transaction PIN → KYC → dashboard). LOGIN reuses the canonical
  // passcodeLogin screen (phone accounts have a stored email + passcode).
  static const String phoneEntry = '/auth/phone-entry';
  static const String phoneOtp = '/auth/phone-otp';
  static const String phonePasscodeCreate = '/auth/phone-passcode-create';
  static const String phonePersonalDetails = '/auth/phone-personal-details';
  // Email + inline verification step (phone_passcode signup, after details).
  static const String phoneEmailVerification = '/auth/phone-email-verification';
  // "Switch User" (phone+passcode login for a different user) + phone-OTP
  // passcode reset ("Forgot your passcode?") for phone+passcode accounts.
  static const String phonePasscodeLogin = '/auth/phone-passcode-login';
  static const String forgotPasscodePhone = '/auth/forgot-passcode-phone';

  /// Signup entry, driven by the PLATFORM auth mode — deliberately NOT by the
  /// per-user cached login flow the two getters below use.
  ///
  /// WHY SIGNUP IS DIFFERENT FROM LOGIN
  ///
  /// [FeatureFlags.isEmailPasswordLogin] reads `effective_login_method`, which
  /// is resolved and cached from the SIGNED-IN ACCOUNT's own shape. That is
  /// exactly right for logging back in — an existing email account must keep
  /// its email screen. It is exactly wrong for a signup, because the person
  /// signing up does not have that account and often is not that person: a
  /// device that once held an email account sent every brand-new user to the
  /// email signup, no matter what the platform default said.
  ///
  /// [FeatureFlags.isPhonePasscodeMode] reads the platform's own
  /// `authentication_mode` (admin-tunable via the `auth_mode` setting,
  /// defaulting to phone_passcode), which is the right question for somebody
  /// who has no account yet.
  static String get signupEntry =>
      FeatureFlags.isPhonePasscodeMode ? phoneEntry : signUp;

  /// Login entry for a RETURNING/logged-out user with a cached identity.
  ///
  /// DRIVEN BY THE PLATFORM MODE ([FeatureFlags.isPhonePasscodeMode]), NOT the
  /// per-account [FeatureFlags.loginFlow]. Product directive: a deep link (or any
  /// auth entry) must never land on the email+password screen while the platform
  /// is phone+passcode — it goes to the passcode LOCK, which serves phone AND
  /// email accounts (an email account with no passcode reaches its own screen via
  /// the lock's "Forgot passcode?" → email, and "Switch user" → email). This is a
  /// deliberate change from the old per-account routing, which dragged a stale
  /// `effective_login_method=email_password` (it survives logout) onto the email
  /// screen for deep links on a phone+passcode platform. Only a platform genuinely
  /// in email mode routes to [emailSignIn] here.
  static String get loginEntry =>
      FeatureFlags.isPhonePasscodeMode ? passcodeLogin : emailSignIn;

  /// Login entry for a FRESH install / no cached user. Platform-driven, same rule
  /// as [loginEntry]: phone+passcode platform → the full phone+passcode LOGIN
  /// screen ([phonePasscodeLogin], phone + passcode, NOT the lock); only a genuine
  /// email-mode platform → [emailSignIn].
  static String get freshLoginEntry =>
      FeatureFlags.isPhonePasscodeMode ? phonePasscodeLogin : emailSignIn;

  static const String passcodeSetup = '/auth/passcode-setup';
  static const String transactionPinSetup = '/auth/transaction-pin-setup';
  static const String pinManagement = '/settings/pin-management';
  static const String forgotPin = '/pin/forgot';
  static const String changePasscode = '/auth/change-passcode';
  // Unified passcode entry point (setup / change / reset) used by the
  // settings accordion. `changePasscode` is kept as a deprecated alias so
  // existing callers continue to work — both resolve to PasscodeFlowScreen
  // in app_router.dart, with `changePasscode` defaulting to mode=change.
  static const String passcodeFlow = '/auth/passcode-flow';
  static const String emailVerification = '/auth/email-verification';
  static const String phoneVerification = '/auth/phone-verification';
  // Inserted between email verification and passcode setup. Lets the user
  // pick a phone-number country independent of their registration locale,
  // and pre-fills via SIM autofill on Android. Skippable — user can defer.
  // addPhoneNumber removed — phone is captured inline on signup page 2.
  static const String otpVerification = '/auth/otp-verification';
  static const String enableBiometricAccess = '/auth/enable-biometric-access';
  static const String passwordRecovery = '/auth/password-recovery';
  static const String createNewPassword = '/auth/create-new-password';
  static const String verifyPasswordResetOTP =
      '/auth/verify-password-reset-otp';
  static const String selectCountry = '/auth/select-country';
  static const String facialBiometricVerification =
      '/auth/facial-biometric-verification';
  static const String faceScan = '/auth/face-scan';
  static const String facialLogin = '/auth/facial-login';
  static const String proofOfResidence = '/auth/proof-of-residence';
  // Mandatory BVN capture in signup — verified independently (Flutterwave VA
  // mint) BEFORE dashboard access. Distinct from the optional Mono Prove
  // screen (kycBVNVerification), which stays skippable.
  static const String bvnSignup = '/auth/bvn-signup';

  // Referral Routes
  static const String referralDashboard = '/referral/dashboard';
  static const String allReferrals = '/referral/all';
  static const String lazerPoints = '/referral/points';

  // Gift Card Routes
  static const String giftCards = '/gift-cards';
  static const String purchaseGiftCard = '/gift-cards/purchase';
  static const String giftCardPurchaseProcessing =
      '/gift-cards/purchase-processing';
  static const String giftCardSellProcessing = '/gift-cards/sell-processing';
  static const String giftCardDetails = '/gift-card-details';
  static const String myGiftCards = '/gift-cards/my-cards';

  /// Opens a gift card from a TRANSACTION row's "GC-…" reference (history
  /// rows carry no card id). Resolves, then replaces itself with the card's
  /// own details screen — where the code/PIN and receipt PDF live.
  static const String giftCardFromReference = '/gift-card-from-reference';
  static const String giftCardSaleReceipt = '/gift-cards/sale-receipt';
  static const String sellGiftCard = '/gift-cards/sell';
  static const String mySales = '/gift-cards/my-sales';

  // Stock Exchange Routes
  static const String stockDetails = '/stocks/details';
  static const String stockTrade = '/stocks/trade';
  static const String stockTradeAmount = '/stocks/trade/amount';

  /// Portfolio cash flows (add / withdraw / rebalance); not equity trade checkout.
  static const String stockTradePayment = '/stocks/trade/payment';
  static const String stockTradeReview = '/stocks/trade/review';
  static const String stockTradeReceipt = '/stocks/trade/receipt';
  static const String stockPortfolio = '/stocks/portfolio';
  static const String stockWatchlist = '/stocks/watchlist';
  static const String stockOrders = '/stocks/orders';
  static const String stockNews = '/stocks/news';
  static const String stockChartDetails = '/stock-chart-details';

  // Portfolio Routes
  static const String portfolioDetails = '/portfolio/details';

  // RMB (Chinese Yuan cross-border payout) Routes
  static const String rmb = '/rmb';
  static const String rmbReceipt = '/rmb/receipt';
  static const String rmbHistory = '/rmb/history';

  // Crypto Routes
  static const String cryptoDetails = '/crypto/details';
  static const String buyCrypto = '/crypto/buy';
  static const String cryptoTrade = '/crypto/trade';
  static const String cryptoTradeAmount = '/crypto/trade/amount';
  static const String cryptoTradePayment = '/crypto/trade/payment';
  static const String cryptoTradeReview = '/crypto/trade/review';
  static const String cryptoTradeReceipt = '/crypto/trade/receipt';
  static const String cryptoPortfolio = '/crypto/portfolio';
  static const String cryptoWatchlist = '/crypto/watchlist';
  static const String cryptoOrders = '/crypto/orders';
  static const String cryptoNews = '/crypto/news';
  static const String cryptoChartDetails = '/crypto-chart-details';

  // AI Scan to Pay Routes
  static const String aiScanToPay = '/ai-scan-to-pay';
  static const String aiScanSelection = '/ai-scan-to-pay/selection';
  static const String aiScanCamera = '/ai-scan-to-pay/camera';
  static const String aiScanChat = '/ai-scan-to-pay/chat';
  static const String aiScanPayment = '/ai-scan-to-pay/payment';
  static const String aiScanPaymentSuccess = '/ai-scan-to-pay/payment-success';
  // Unified intelligent-scan flow routes.
  static const String aiScanConfirm = '/ai-scan-to-pay/confirm';
  static const String aiScanReceipt = '/ai-scan-to-pay/receipt';

  // Group Account Routes
  static const String groupAccount = '/group-account';
  static const String groupDetails = '/group-account/details';
  static const String createGroup = '/group-account/create';
  static const String addGroupMember = '/group-account/add-member';
  static const String createContribution = '/group-account/create-contribution';
  static const String contributionDetails =
      '/group-account/contribution-details';
  static const String makePayment = '/group-account/make-payment';

  // ── Lazerfunds (uplift) ────────────────────────────────────────────────
  //
  // LAZERFUNDS HAD NO NAMED ROUTE AT ALL. Both screens were only ever pushed
  // with Get.to(() => ...) from inside the feature, so the notification
  // resolver had no name to send anyone to — every uplift notice, including
  // "Applications closing soon" and "Pool committed", landed on the
  // transaction history instead of the fund it was about.
  static const String lazerfunds = '/lazerfunds';
  static const String lazerfundDetails = '/lazerfunds/details';
  static const String paymentReceipt = '/group-account/payment-receipt';
  static const String contributionTranscript =
      '/group-account/contribution-transcript';
  static const String contributionHistory =
      '/group-account/contribution-history';
  // Past Contributions / Past Groups (read-only ex-member surface)
  static const String pastContributions = '/group-account/past-contributions';
  static const String pastGroups = '/group-account/past-groups';
  static const String pastContributionDetails =
      '/group-account/past-contribution-details';

  // Insurance Routes
  static const String insurance = '/insurance';
  static const String insuranceDetails = '/insurance/details';
  // insuranceEdit removed: MyCover.ai has no policy-update endpoint.
  static const String createInsurance = '/insurance/create';
  static const String insurancePayment = '/insurance/payment';
  static const String insurancePaymentProcessing =
      '/insurance/payment-processing';
  static const String insurancePaymentConfirmation =
      '/insurance/payment-confirmation';
  static const String insuranceClaims = '/insurance/claims';
  // createClaim removed: claims are filed via the provider's hosted
  // webview only, scoped to customer_id + policy_id.
  // insuranceTerms route removed — terms now load in an in-app webview
  // bottom sheet (InsuranceTermsBottomSheet) sourced from the admin-set
  // link. The static InsuranceTermsScreen has been deleted.
  static const String insuranceGuide = '/insurance/guide';
  static const String insuranceContact = '/insurance/contact';
  static const String insuranceFaq = '/insurance/faq';
  static const String insuranceDocuments = '/insurance/documents';
  static const String insuranceClaimTracking = '/insurance/claim-tracking';
  static const String insuranceHowItWorks = '/insurance/how-it-works';
  static const String insuranceCreditLifeClaim = '/insurance/credit-life-claim';
  static const String insuranceAllPolicies = '/insurance/all-policies';
  // Slice 4 / Phase D — user-facing CTAs
  static const String insuranceMyClaims = '/insurance/my-claims';
  static const String insurancePurchaseHistory = '/insurance/purchase-history';
  static const String insurancePurchaseDetail = '/insurance/purchase-detail';

  // Airtime Routes
  static const String airtime = '/airtime';

  // International Airtime Routes
  static const String intlAirtimeCountrySelection =
      '/airtime/intl/country-selection';
  static const String intlAirtimePurchase = '/airtime/intl/purchase';
  static const String intlAirtimeReview = '/airtime/intl/review';
  static const String intlAirtimeReceipt = '/airtime/intl/receipt';
  static const String airtimePaymentConfirmation =
      '/airtime/payment-confirmation';
  static const String airtimeHistory = '/airtime/history';
  static const String airtimeDetails = '/airtime/details';
  static const String airtimeBeneficiaries = '/airtime/beneficiaries';
  static const String airtimeAutoRecharge = '/airtime/auto-recharge';
  static const String airtimeReminders = '/airtime/reminders';
  static const String airtimeCreateReminder = '/airtime/reminders/create';
  static const String airtimeTransfer = '/airtime/transfer';
  static const String airtimeTransferReview = '/airtime/transfer/review';

  // ePIN (Recharge card printing) Routes
  static const String epinHome = '/epin';
  // Review is now a bottom sheet (showEpinReviewSheet), not a pushed route.
  static const String epinProcessing = '/epin/processing';
  static const String epinReceipt = '/epin/receipt';
  static const String epinOrders = '/epin/orders';

  // Betting (Fund betting account) Routes
  static const String bettingHome = '/betting';
  static const String bettingReview = '/betting/review';
  static const String bettingProcessing = '/betting/processing';
  static const String bettingReceipt = '/betting/receipt';
  static const String bettingHistory = '/betting/history';
  static const String bettingBeneficiaries = '/betting/beneficiaries';

  // Bulk SMS Routes
  static const String bulkSms = '/bulk-sms';
  static const String bulkSmsBuyCredits = '/bulk-sms/buy-credits';
  static const String bulkSmsCompose = '/bulk-sms/compose';
  static const String bulkSmsReview = '/bulk-sms/review';
  static const String bulkSmsProcessing = '/bulk-sms/processing';
  static const String bulkSmsReceipt = '/bulk-sms/receipt';
  static const String bulkSmsCampaigns = '/bulk-sms/campaigns';
  static const String bulkSmsCampaignDetail = '/bulk-sms/campaigns/detail';
  static const String bulkSmsSenderIds = '/bulk-sms/sender-ids';

  // AutoSave Routes
  static const String autoSave = '/auto-save';
  static const String autoSaveDashboard = '/auto-save';
  static const String createAutoSaveRule = '/auto-save/create';
  static const String editAutoSaveRule = '/auto-save/edit';
  static const String autoSaveRuleReview = '/auto-save/review';
  static const String autoSaveRuleProcessing = '/auto-save/processing';
  static const String autoSaveRuleReceipt = '/auto-save/receipt';
  static const String autoSaveDetails = '/auto-save/details';
  static const String autoSaveTransactions = '/auto-save/transactions';
  static const String autoSaveRulesList = '/auto-save/rules';

  // Event Ticketing Routes.
  //
  // NO STATIC SEGMENT SITS UNDER A PARAM SEGMENT. "my-events" and "my-tickets"
  // are deliberately not '/events/mine' — this file's own note at the param
  // routes records that a param route placed above a static one EATS it, so
  // '/events/:id' would swallow '/events/mine' with id == "mine".
  static const String ticketing = '/events';
  static const String ticketingMyEvents = '/events-mine';
  static const String ticketingMyTickets = '/tickets-mine';
  static const String ticketingCreate = '/events-create';
  static const String ticketingDetail = '/events/:eventId';
  static const String ticketingOrganiser = '/events-organiser/:eventId';
  static const String ticketingCheckIn = '/events-checkin/:eventId';
  static const String ticketingAttendees = '/events-attendees/:eventId';

  /// ONE HOST'S WHOLE PROGRAMME.
  ///
  /// The host travels as a QUERY PARAMETER, not a path segment: host names are
  /// free text with spaces, ampersands and slashes in them, and a path segment
  /// would have to be encoded at every call site and decoded here — one missed
  /// encode and the route simply does not match. A query parameter is decoded
  /// by the router itself, and the link stays shareable.
  static const String ticketingHost = '/events-host';

  /// Builds a host-page link with the name encoded exactly once.
  static String ticketingHostFor(String host) =>
      '$ticketingHost?host=${Uri.encodeQueryComponent(host)}';

  /// Takes the event as a GetX argument rather than an id in the path: the
  /// organiser page already holds the loaded event, and re-fetching it to fill
  /// a form the user is already looking at is a round-trip for nothing.
  static const String ticketingEdit = '/events-edit';

  // Vendor Campaign Routes — launch-day promotions at partner venues.
  static const String vendorCampaigns = '/vendor-campaigns';
  static const String vendorCampaignScan = '/vendor-campaigns/scan';
  static const String vendorCampaignRedemptions =
      '/vendor-campaigns/redemptions';

  // Crowdfund Routes
  static const String crowdfund = '/crowdfund';
  static const String crowdfundList = '/crowdfund/list';
  static const String crowdfundDetails = '/crowdfund/details';
  static const String createCrowdfund = '/crowdfund/create';
  static const String crowdfundReport = '/crowdfund/report';
  static const String crowdfundNotificationChannels =
      '/crowdfund/notification-channels';
  static const String donationPayment = '/crowdfund/donation-payment';
  static const String donationProcessing = '/crowdfund/donation-processing';
  static const String donationReceipt = '/crowdfund/donation-receipt';
  static const String crowdfundLeaderboard = '/crowdfund/leaderboard';
  static const String crowdfundMyCampaigns = '/crowdfund/my-campaigns';
  static const String crowdfundMyDonations = '/crowdfund/my-donations';
  static const String crowdfundStatistics = '/crowdfund/statistics';

  /// A creator challenging a block on their own campaign. Reached from the
  /// moderation panel on their campaign, and from the push that tells them it
  /// was not published.
  static const String crowdfundAppeal = '/crowdfund/appeal';

  // Public Group Discovery Routes
  static const String publicGroups = '/groups/public';
  static const String groupLeaderboard = '/groups/leaderboard';

  // Batch Transfer Routes
  static const String batchTransfer = '/batch-transfer';
  static const String batchTransferReview = '/batch-transfer-review';
  static const String batchTransferProcessing = '/batch-transfer-processing';
  static const String batchTransferReceipt = '/batch-transfer-receipt';
  static const String batchTransferHistory = '/batch-transfer-history';
  static const String batchTransferDetail = '/batch-transfer-detail';

  // Saved Batches (drafts) Routes — drafts NEVER move money; execution
  // delegates to the existing batch-transfer money path.
  static const String savedBatches = '/saved-batches';
  static const String savedBatchDetail = '/saved-batches/detail';

  // Batch Receipt Routes (full collective + per-item drilldown).
  static const String batchReceiptDetailed = '/batch-transfer-receipt-detailed';
  static const String batchItemReceipt = '/batch-transfer-item-receipt';

  // Recurring Transfer Routes
  static const String recurringTransfers = '/recurring-transfers';
  static const String recurringTransferDetail = '/recurring-transfers/detail';

  static const String investments = '/investments';

  // Statistics Routes
  static const String statisticsSpendingDetail = '/statistics/spending-detail';
  static const String statisticsMonthlyTrends = '/statistics/monthly-trends';
  static const String statisticsCategoryAnalysis =
      '/statistics/category-analysis';
  static const String statisticsComparison = '/statistics/comparison';
  static const String categoryManagement = '/statistics/category-management';

  // Budget Routes
  static const String budgetList = '/statistics/budgets';
  static const String createBudget = '/statistics/budgets/create';
  static const String budgetDetail = '/statistics/budgets/detail';
  static const String budgetAIInsights = '/statistics/budgets/ai-insights';
  static const String budgetReminders = '/statistics/budgets/reminders';
  static const String createBudgetReminder =
      '/statistics/budgets/reminders/create';

  // Recurring Bills Routes
  static const String recurringBills = '/statistics/recurring-bills';
  static const String createRecurringBill =
      '/statistics/recurring-bills/create';
  static const String recurringBillDetail =
      '/statistics/recurring-bills/detail';
  static const String upcomingBills = '/statistics/upcoming-bills';

  // Financial Goals Routes
  static const String financialGoals = '/statistics/financial-goals';
  static const String createFinancialGoal =
      '/statistics/financial-goals/create';

  // Credit Score Routes
  static const String creditScore = '/credit-score';

  // Open Banking Routes
  static const String linkedBanks = '/open-banking/linked-banks';
  static const String linkBank = '/open-banking/link';
  static const String openBankingConnect = '/open-banking/connect';
  static const String openBankingCallback = '/open-banking/callback';
  static const String openBankingSync = '/open-banking/sync';

  // Social Linking Routes
  static const String linkedSocialAccounts = '/settings/linked-accounts';

  // Tag Pay Routes
  static const String tagPay = '/tag-pay';
  static const String createTag = '/tag-pay/create-tag';
  static const String tagAmount = '/tag-pay/tag-amount';
  static const String tagPaymentConfirmation = '/tag-pay/payment-confirmation';
  static const String tagPaymentReceipt = '/tag-payment-receipt';
  static const String tagCreationProcessing = '/tag-creation-processing';
  static const String tagCreationReceipt = '/tag-creation-receipt';

  // Escrow Routes
  static const String escrow = '/escrow';
  static const String escrowCreate = '/escrow/create';
  static const String escrowDetail = '/escrow/detail';
  static const String escrowReceipt = '/escrow/receipt';
  static const String escrowInvoice = '/escrow/invoice';
  // Two-sided offers: the listing page (args offerId/shareToken; the
  // '/:shareToken' variant serves web/universal-link handoffs).
  static const String escrowOfferView = '/escrow/offer';

  /// LazerSpray session join, reachable by shared link
  /// (https://lazervault.app/lazerspray/join?code=XXXXXX). LazerSpray had no
  /// named routes at all, which is why nothing — not a notification, not a
  /// deep link — could open it; the share link 404'd on the web and had
  /// nowhere to land in the app.
  static const String lazerSprayJoin = '/lazerspray/join';
  // NOT '/escrow/offer/create' — that would be captured by the
  // '/escrow/offer/:shareToken' param route as a bogus token.
  static const String escrowOfferCreate = '/escrow/create-offer';
  static const String escrowOffers = '/escrow/offers';

  // QR Pay Routes
  static const String qrPayHome = '/qr-pay';
  static const String generateQR = '/qr-pay/generate';
  static const String qrDisplay = '/qr-pay/display';
  static const String scanQR = '/qr-pay/scan';
  static const String qrPaymentConfirmation = '/qr-pay/payment-confirmation';
  static const String qrPaymentProcessing = '/qr-pay/payment-processing';
  static const String qrPaymentReceipt = '/qr-pay/payment-receipt';
  static const String generatedQRHistory = '/qr-pay/generated-history';
  static const String qrPaymentsHistory = '/qr-pay/payments-history';

  // IDPay Routes
  static const String idPayHome = '/id-pay';
  static const String createIdPay = '/id-pay/create';
  static const String idPayCreated = '/id-pay/created';
  static const String idPayLookup = '/id-pay/lookup';
  static const String idPayPayment = '/id-pay/payment';
  static const String idPayReceipt = '/id-pay/receipt';
  static const String idPayDetails = '/id-pay/details';
  static const String idPayOrganizations = '/id-pay/organizations';
  static const String createIdPayOrganization = '/id-pay/organizations/create';
  static const String idPayOrganizationDetails =
      '/id-pay/organizations/details';

  // Contactless Payment Routes
  static const String contactlessPay = '/contactless-pay';

  /// Merchant-facing card acceptance (SoftPOS) — the phone as the terminal.
  static const String cardAcceptance = '/card-acceptance';
  static const String contactlessPayCreate = '/contactless-pay/create';
  static const String contactlessPayReader = '/contactless-pay/reader';
  static const String contactlessPayHistory = '/contactless-pay/history';

  // Card Management Routes
  static const String cardCreationForm = '/cards/create';
  static const String cardCreationReceipt = '/cards/receipt';
  static const String cardsList = '/cards/list';
  static const String cardDetails = '/cards/details';
  static const String requestPhysicalCard = '/cards/physical';
  static const String cardPinSetup = '/cards/pin-setup';

  // Lock Funds Routes
  static const String lockFunds = '/lock-funds';
  static const String createLockFund = '/lock-funds/create';
  static const String lockFundDetails = '/lock-funds/details';
  static const String lockFundReceipt = '/lock-funds/receipt';

  // Voice Enrollment Routes
  static const String voiceEnrollment = '/voice/enrollment';
  static const String voiceActivationPrompt = '/voice/activation-prompt';
  static const String voiceVerification = '/voice/verification';
  static const String voiceSettings = '/voice/settings';
  static const String voiceCloning = '/voice/cloning';

  // Family Account Routes
  static const String familyAccounts = '/family/accounts';
  static const String familyCreate = '/family/create';
  static const String familySetup = '/family/setup';
  static const String familyAddMember = '/family/add-member';
  static const String familyInviteMemberFlow = '/family/invite-member';
  static const String familyDetails = '/family/details';
  static const String familyEditMemberLimits = '/family/edit-limits';
  static const String familyInvitations = '/family/invitations';

  /// Landing for a SHARED group invite link
  /// (`https://lazervault.app/family/invite/<token>`). Distinct from
  /// [familyInvitations], which lists targeted invites already addressed to
  /// you — this one resolves an open link anyone could have forwarded.
  static const String groupJoinLink = '/group-account/join';
  static const String familySentInvitations = '/family/sent-invitations';
  static const String familySettings = '/family/settings';
  static const String familyActivationSetup = '/family/activation-setup';

  /// Family & Friends accounts the creator has closed. Archived rows are
  /// excluded from every other read, so this is the only way to reach them.
  static const String familyArchivedAccounts = '/family/previous-accounts';

  // Microservice Chat Routes
  static const String microserviceChat = '/microservice-chat';
  static const String generalChat = '/general-chat';

  // P2P Chat Routes
  static const String financialConnections = '/financial-connections';
  static const String p2pChat = '/p2p-chat';

  // Two-Factor Authentication Routes
  static const String twoFactorSetup = '/auth/2fa/setup';
  static const String twoFactorVerification = '/auth/2fa/verify';
  static const String twoFactorSettings = '/settings/2fa';

  // KYC Routes
  static const String kycProgressive = '/kyc/progressive';
  static const String kycVerifyId = '/kyc/verify-id';
  static const String kycBVNVerification = '/kyc/bvn-verification';
  static const String kycStatus = '/kyc/status';
  static const String kycDocuments = '/kyc/documents';
  static const String kycSkip = '/kyc/skip';

  // Business Dashboard Routes
  static const String businessDashboard = '/business/dashboard';
  static const String businessAnalytics = '/business/analytics';
  static const String recordSale = '/business/record-sale';
  static const String sales = '/business/sales';

  // Payroll Routes (Business)
  static const String payroll = '/payroll';
  static const String payrollEmployees = '/payroll/employees';
  static const String addEmployee = '/payroll/employees/add';
  static const String employeeDetails = '/payroll/employees/details';
  static const String payRuns = '/payroll/pay-runs';
  static const String createPayRun = '/payroll/pay-runs/create';
  static const String payRunDetails = '/payroll/pay-runs/details';
  static const String payRunReceipt = '/payroll/pay-runs/receipt';
  static const String paySlipDetails = '/payroll/payslip';

  // Customer CRM Routes (Business)
  static const String customers = '/customers';
  static const String addCustomer = '/customers/add';
  static const String customerDetails = '/customers/details';
  static const String editCustomer = '/customers/edit';

  // Expense Tracking Routes (Business — Phase 5)
  static const String expenses = '/expenses';
  static const String addExpense = '/expenses/add';
  static const String expenseDetails = '/expenses/details';
  static const String editExpense = '/expenses/edit';

  // Tax Management Routes (Business)
  static const String taxDashboard = '/tax/dashboard';
  static const String taxCalendar = '/tax/calendar';
  static const String taxObligations = '/tax/obligations';
  static const String taxDocuments = '/tax/documents';
  static const String vatSchedule = '/tax/vat/schedule';
  static const String recordVat = '/tax/vat/record';
  static const String whtSchedule = '/tax/wht/schedule';
  static const String recordWht = '/tax/wht/record';

  // Inventory Routes (Business)
  static const String inventory = '/inventory';
  static const String addInventoryItem = '/inventory/items/add';
  static const String inventoryItemDetails = '/inventory/items/details';
  static const String editInventoryItem = '/inventory/items/edit';
  static const String supplierList = '/inventory/suppliers';
  static const String addSupplier = '/inventory/suppliers/add';
  static const String purchaseOrders = '/inventory/purchase-orders';
  static const String createPurchaseOrder = '/inventory/purchase-orders/create';
  static const String purchaseOrderDetails =
      '/inventory/purchase-orders/details';
  static const String inventoryValuation = '/inventory/valuation';
  static const String expiryAlerts = '/inventory/expiry-alerts';

  // Move Money Routes
  static const String moveMoney = '/move-money';
  static const String moveMoneyTransfer = '/move-money/transfer';
  static const String moveMoneyHistory = '/move-money/history';
  static const String moveMoneyReceipt = '/move-money/receipt';
  static const String moveMoneyDetail = '/move-money/detail';
  static const String walletTransfer = '/move-money/wallet-transfer';
  static const String walletTransferReceipt = '/move-money/wallet-receipt';
  static const String walletTransferHistory = '/move-money/wallet-history';

  // Channel Management Routes
  static const String channelManagement = '/settings/channels';
  static const String channelActivation = '/settings/channels/activate';
  static const String channelPinSetup = '/settings/channels/pin-setup';

  // Airtime-to-Cash Routes (Dual Provider: VTU Africa + Automation).
  // Two live flows: provider-select → vtuafrica (transfer) or automation
  // (SMS OTP) → processing/pending → result. (History uses the shared
  // airtimeHistory route.) Legacy step-by-step screens + their routes were
  // removed as dead code.
  static const String airtimeToCash = '/airtime-to-cash';
  static const String airtimeToCashProviderSelect = '/airtime-to-cash/select';
  static const String airtimeToCashVtuafrica = '/airtime-to-cash/vtuafrica';
  static const String airtimeToCashVtuafricaTransfer =
      '/airtime-to-cash/vtuafrica/transfer';
  static const String airtimeToCashAutomation = '/airtime-to-cash/automation';
  static const String airtimeToCashPending = '/airtime-to-cash/pending';
  static const String airtimeToCashProcessing = '/airtime-to-cash/processing';
  static const String airtimeToCashResult = '/airtime-to-cash/result';

  // Debug Routes (Remove before production)
  static const String debugSettings = '/debug/settings';

  // Plan My Day — Gmail / email integration
  static const String emailInbox = '/plan-my-day/email';
  static const String emailThread = '/plan-my-day/email/thread';
  static const String emailDrafts = '/plan-my-day/email/drafts';
  static const String emailSettings = '/plan-my-day/email/settings';

  // Screens that only a notification sends you to. They existed before as
  // widget pushes (`Get.to(() => const AdminAlertsScreen())`), which meant they
  // had no name a deep link could address — so a notification could reach them
  // from a hard-coded tap handler but never from a link, an email or the
  // in-app feed. Naming them makes them routable like everything else.
  static const String adminAlerts = '/admin/alerts';
  static const String planReminders = '/plan-my-day/reminders';
  static const String notificationsFeed = '/notifications';
}
