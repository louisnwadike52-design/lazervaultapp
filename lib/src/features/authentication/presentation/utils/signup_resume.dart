import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/utils/kyc_completion.dart';

/// THE post-login destination. Every successful-auth surface routes through it.
///
/// ## The state decides, not the step label
///
/// Every screen this can land on exists to CHANGE one fact about the account:
/// the email is verified, the phone is verified, a passcode exists, a PIN
/// exists, identity is verified. So the only question worth asking before
/// showing one is whether that fact is already true — and every login
/// response carries the answer: `email_verified`, `phone_verified`,
/// `has_passcode`, `has_transaction_pin`, `kyc_tier` / `kyc_status`.
///
/// An earlier version routed from `users.current_signup_step` first and asked
/// those questions second. The step column is written by a tracker that, until
/// today, moved a FINISHED account back to a step whenever it verified
/// something later — a phone verified from Settings a month after signup put
/// `current_signup_step = identity_verify` on a Tier-3 holder, and
/// `passcode_setup` on someone who had typed their passcode that morning. The
/// router believed the label over the facts, so the next login opened on
/// "Set Up Passcode" for a passcode that existed, and on a verification screen
/// that greeted the holder with "You're Verified".
///
/// The backend no longer regresses the column, and heals rows it already did
/// (see auth-service `ReconcileSignupStatus`). But a label is still only a
/// hint: here it is consulted for exactly one thing — whether an unfinished
/// signup is parked at email verification when the admin does not otherwise
/// require it. Everything else reads the fact.
///
/// ## Order, and why
///
///   1. forgot-passcode reset — the user is here to set a passcode, nothing else
///   2. email, when it is unverified and either required or the signup is
///      parked on it
///   3. passcode — the credential everything else assumes. NO skip, for any
///      account: a social (Google/Apple) sign-in with no passcode resumes
///      INTO this step like any other unfinished onboarding step
///   4. phone, when the account has a number it has not verified. Shown whether
///      or not the admin requires it; the admin setting decides only whether
///      the screen offers "Skip for now"
///   5. transaction PIN
///   6. identity verification, when the platform requires it
///   7. dashboard
///
/// KYC is LAST because it is the heaviest step and the one most likely to be
/// abandoned halfway. Asking for it before the PIN would mean a user who gives
/// up on verification has no working transaction PIN either, and comes back to
/// two unfinished things instead of one.
///
/// ## Chaining
///
/// A verification screen that finishes (or is skipped) does not get to guess
/// where to go next. It is handed `nextRoute` + `nextRouteArgs`, computed HERE
/// by re-running this resolver with that one fact flipped to done — so the
/// phone screen hands over to the PIN gate, the KYC gate or the dashboard by
/// the same rule every login uses, and never to "passcode setup" for someone
/// who has one.
({String name, Map<String, dynamic>? args}) resolvePostLoginRoute({
  required String? step,
  required String? status,
  required String email,
  String? phone,
  required bool hasPasscode,
  required bool hasTransactionPin,
  bool fromForgotPasscode = false,

  /// Identity verification state + whether the platform requires it.
  ///
  /// REQUIRED, and one value rather than two optionals, so a surface cannot
  /// supply half of it and silently lose the gate. Pass [KycLoginGate.none] to
  /// mean "not gating on this here".
  required KycLoginGate kyc,

  /// Admin toggle: whether phone verification may be skipped. This does NOT
  /// decide whether the phone screen is shown — an unverified number is shown
  /// either way — only whether it carries "Skip for now".
  bool phoneVerificationRequired = false,
  bool phoneVerified = true,

  /// Whether a phone OTP can actually be DELIVERED.
  ///
  /// Separate from [phoneVerificationRequired], which only decides whether the
  /// screen carries "Skip for now". This decides whether the screen is shown at
  /// all, and the two are not the same question.
  ///
  /// THE BUG THIS FIXES. The gate below was `phone.isNotEmpty && !phoneVerified`
  /// and nothing more. With no active SMS provider, signup SKIPS the OTP step
  /// (phone_passcode_cubit.dart) and mints the account with
  /// phone_verified = false — so this gate then fired on EVERY login, for
  /// precisely the users who were never offered the step. They got a verify-
  /// phone screen for a code that cannot be sent, skipped it (the skip
  /// deliberately does not set the flag), and were asked again next login,
  /// forever.
  ///
  /// `SmsPolicy.showLoginOtpStep` was written for exactly this and had no
  /// consumers. Passed in rather than read here so this resolver stays pure and
  /// testable, which is the same reason phoneVerificationRequired is a
  /// parameter.
  ///
  /// Defaults TRUE so an existing caller keeps today's behaviour and only a
  /// surface that knows the policy changes it.
  bool phoneOtpDeliverable = true,

  /// Admin toggle for email, same shape. Email is ALSO gated server-side at
  /// login when required, so by the time this runs a required-and-unverified
  /// email is rare; the gate here is belt-and-braces plus the signup-parked
  /// case.
  bool emailVerificationRequired = false,
  bool isEmailVerified = true,

  /// An ADMIN set this account's login passcode/password and the holder has
  /// not replaced it yet (auth: `users.must_change_credentials`).
  ///
  /// An operator can set a credential so a customer can be onboarded in person
  /// or recovered after losing access. That necessarily means someone who is
  /// not the account holder knows a working credential — which the platform
  /// refuses to allow permanently; the transaction-PIN admin action will only
  /// ever CLEAR a PIN, never choose one. So the admin's value is admitted
  /// exactly ONCE, and this is where that is enforced.
  ///
  /// Defaults FALSE so every existing caller and every older server response
  /// behaves exactly as before.
  bool mustChangeCredentials = false,
}) {
  // FIRST, ABOVE EVERY OTHER GATE — including the signup-resume branches.
  //
  // The obligation is to replace a credential somebody else chose, so nothing
  // may come before it: not email, not phone, not the PIN, not KYC. Each of
  // those would leave the admin's credential live for the length of a flow a
  // customer can abandon halfway, and abandoning is the common case for the
  // heavier ones.
  //
  // Routed to the passcode-setup screen because that screen's success path
  // calls the passcode-set API, which is what clears the flag server-side —
  // the client never clears it locally, so a client that lies about having
  // done it simply gets asked again.
  if (mustChangeCredentials) {
    return (
      name: AppRoutes.passcodeSetup,
      args: <String, dynamic>{
        'fromLoginFlow': true,
        'hasTransactionPin': hasTransactionPin,
        // Tells the screen this is a REQUIRED replacement, not the ordinary
        // signup step — so it cannot offer a skip, and its copy can say why
        // the customer is being asked.
        'mustChangeCredentials': true,
      },
    );
  }

  if (fromForgotPasscode) {
    return (
      name: AppRoutes.passcodeSetup,
      args: <String, dynamic>{
        'fromLoginFlow': true,
        'hasTransactionPin': hasTransactionPin,
        'fromForgotPasscode': true,
      },
    );
  }

  // Everything after a verification step is "this resolver, with that fact
  // now true, and the signup label out of the picture" — the label has done
  // its one job by then.
  ({String name, Map<String, dynamic>? args}) after({
    bool? emailDone,
    bool? phoneDone,
  }) =>
      resolvePostLoginRoute(
        step: null,
        status: null,
        email: email,
        phone: phone,
        hasPasscode: hasPasscode,
        hasTransactionPin: hasTransactionPin,
        // EVERY INPUT TRAVELS. This list used to be a SUBSET, and the two it
        // left out both have defaults that are wrong for a chained resolve:
        //
        //   phoneOtpDeliverable defaults TRUE. Dropping it meant that after an
        //   email verification the phone gate was re-decided as if SMS could be
        //   delivered — reintroducing, on this path only, the exact loop its
        //   own doc comment describes: a verify-phone screen for a code that
        //   cannot be sent, skipped (the skip deliberately does not set the
        //   flag), and asked again on every login, forever.
        //
        //   mustChangeCredentials defaults FALSE. That gate is deliberately
        //   above every other one and is admitted exactly ONCE — so dropping it
        //   here let a holder whose passcode was set by an admin walk past the
        //   replacement step by verifying their email first.
        //
        // The failure mode is silent in both cases, because a dropped named
        // argument is not an error; it is a different answer. Anything added to
        // resolvePostLoginRoute must be added here too — see the test that
        // asserts a chained resolve equals a direct one.
        fromForgotPasscode: fromForgotPasscode,
        kyc: kyc,
        phoneVerificationRequired: phoneVerificationRequired,
        phoneVerified: phoneDone ?? phoneVerified,
        phoneOtpDeliverable: phoneOtpDeliverable,
        emailVerificationRequired: emailVerificationRequired,
        isEmailVerified: emailDone ?? isEmailVerified,
        mustChangeCredentials: mustChangeCredentials,
      );

  // 2. Email.
  if (email.isNotEmpty &&
      !isEmailVerified &&
      (emailVerificationRequired ||
          _signupParkedAtEmail(step: step, status: status))) {
    final next = after(emailDone: true);
    return (
      name: AppRoutes.emailVerification,
      args: <String, dynamic>{
        'email': email,
        'codeSent': false,
        'isRequired': emailVerificationRequired,
        'secondaryPhone': phone,
        'nextRoute': next.name,
        'nextRouteArgs': next.args,
      },
    );
  }

  // 3. Passcode. `fromLoginFlow` is what hides the skip: a passcode is the
  // credential the lock screen, biometrics and every quick login assume, and
  // someone who is already signed in has no onboarding to be hurried through.
  //
  // That includes a PROVIDER-LINKED account. A Google or Apple holder signs
  // in through the provider, but the passcode is what the app lock, the
  // biometric unlock and every quick login use once they are inside — so a
  // social sign-in without one resumes into this step too, and there is
  // nothing to skip to. Setting it needs nothing external: six digits,
  // twice, with no code, no document and no provider in the way.
  if (!hasPasscode) {
    return (
      name: AppRoutes.passcodeSetup,
      args: <String, dynamic>{
        'fromLoginFlow': true,
        'hasTransactionPin': hasTransactionPin,
      },
    );
  }

  // 4. Phone. Three conditions, all necessary:
  //   - there IS a number (with none, blocking strands the user);
  //   - it is not already verified;
  //   - and a code can actually be delivered. Asking someone to verify by SMS
  //     when no SMS provider is active is a dead end they cannot clear, and it
  //     recurs every login because skipping does not set the flag.
  if ((phone?.isNotEmpty ?? false) && !phoneVerified && phoneOtpDeliverable) {
    final next = after(phoneDone: true);
    return (
      name: AppRoutes.phoneVerification,
      args: <String, dynamic>{
        'phoneNumber': phone,
        'codeSent': false,
        'isRequired': phoneVerificationRequired,
        'expiresIn': 600,
        'nextRoute': next.name,
        'nextRouteArgs': next.args,
      },
    );
  }

  // 5. Transaction PIN.
  //
  // DELIBERATELY DOES NOT FORWARD ITS ANSWER.
  //
  // The onboarding screens now resolve the PIN step before navigating and pass
  // the result in `pinCheckDone`/`hasPin`, so the PIN screen paints without
  // its own black loading page (see pin_step_prefetch.dart). This resolver
  // could appear to do the same for free — it already tested
  // `hasTransactionPin` to get here.
  //
  // It must not. That value comes from LoginFactsStore, which is PERSISTED TO
  // DISK and can be stale; the screen's own check is `forceRefresh` precisely
  // because a wrong answer here is how somebody ends up stranded with no PIN.
  // Reaching this line means the cached answer was "no PIN" — and if that is
  // stale, forwarding it would put a keypad in front of a user who already has
  // one, whose first attempt to create a PIN then fails with AlreadyExists.
  //
  // So resume keeps paying for the authoritative round trip. The prefetch is
  // an optimisation available to callers holding a FRESH answer, never a way
  // to launder a cached one.
  if (!hasTransactionPin) {
    return (
      name: AppRoutes.transactionPinSetup,
      args: <String, dynamic>{'fromLoginFlow': true},
    );
  }

  // 6. Identity verification.
  //
  // With the admin setting ON, an unverified account resumes INTO verification
  // on every login, exactly like any other unfinished onboarding step, and
  // there is no skip. With it OFF this never fires and the dashboard shows the
  // dismissible prompt instead — one setting, two coherent products, and the
  // two cannot disagree because both read the same gate.
  //
  // A verified holder never lands here whatever `current_signup_step` says:
  // the gate reads `kyc_tier` / `kyc_status`, which is the fact. `inReview`
  // does not land here either — that holder has done their part and would
  // otherwise be walked back into a form they already submitted.
  if (kyc.blocksDashboard) {
    return (
      name: AppRoutes.kycBVNVerification,
      // No args. The verification screen does not read `isRequired` or
      // `nextRoute` — it reads its own Prove status and enforces a stricter
      // rule than this flag asks for: compulsory below Tier 2, everywhere it
      // appears, with no skip until a BVN is inserted.
      args: null,
    );
  }

  return (name: AppRoutes.dashboard, args: null);
}

/// The one thing the backend's signup label is still consulted for.
///
/// An unfinished signup whose recorded step is email verification (or
/// account creation, which precedes it) is resumed there even when the admin
/// does not require email verification — that is where the person left off,
/// and the screen offers "Skip for now" in exactly that configuration. Once
/// the backend marks the signup complete, the label is ignored for good.
bool _signupParkedAtEmail({required String? step, required String? status}) {
  if (status == null || status.isEmpty || status == 'complete') return false;
  return step == 'email_verify' || step == 'account_created';
}
