import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/core/shared_widgets/app_snackbar.dart';
import 'package:lazervault/core/types/app_routes.dart';
import '../../../transaction_pin/presentation/utils/pin_step_prefetch.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/phone_passcode_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/phone_passcode_state.dart';
import 'package:lazervault/src/features/authentication/presentation/widgets/phone_flow_scaffold.dart';
import 'package:lazervault/src/features/widgets/build_form_field.dart';
import 'package:lazervault/src/features/widgets/resend_code_button.dart';
import 'package:lazervault/src/features/widgets/verification_code_input.dart';
import 'package:lazervault/src/features/widgets/verification_decorations.dart';
import 'package:lazervault/src/features/authentication/domain/signup_phone_rules.dart';
import 'package:lazervault/core/services/endpoint_registry.dart';
import 'package:lazervault/src/features/authentication/domain/signup_steps.dart';

/// Step 5 (final signup step) of the phone+passcode flow: collect the email AND
/// verify it inline. Two phases on one slide:
///   1. EMAIL — enter the email (required for the account / KYC). On Continue the
///      account is created (which sends a verification code), then the code
///      section slides down.
///   2. CODE  — enter the 6-digit code. "Verify" confirms it; a "Skip for now"
///      CTA is offered when the admin has NOT made email verification mandatory
///      (`email_verification_required`, skippable by default — mirrors phone
///      verification). Either way the flow then continues to transaction-PIN
///      setup.
class PhoneEmailVerificationScreen extends StatefulWidget {
  const PhoneEmailVerificationScreen({super.key});

  @override
  State<PhoneEmailVerificationScreen> createState() =>
      _PhoneEmailVerificationScreenState();
}

enum _Phase { email, code }

class _PhoneEmailVerificationScreenState
    extends State<PhoneEmailVerificationScreen> {
  static const _brand = Color(0xFF4834D4);
  static const _ink = Color(0xFF1F2937);

  final _emailCtrl = TextEditingController();
  _Phase _phase = _Phase.email;

  /// True once submitSignup has created the account.
  ///
  /// Decides which call an email submission makes. Before: create the account
  /// with this address. After: CHANGE the address on the account that exists —
  /// re-submitting would be refused as a duplicate phone, which is what a user
  /// correcting a typo would otherwise have hit.
  bool _accountCreated = false;

  /// Set while a change-email request is in flight, so its completion can be
  /// told apart from any other state the cubit emits. The change succeeds
  /// into PhonePasscodeInitial, which carries no payload of its own.
  bool _awaitingEmailChange = false;
  String _code = '';
  int _resendInitial = 0;
  int _resendKey = 0;

  /// Bumped on a refused code so the input remounts EMPTY and focused.
  ///
  /// Separate from [_resendKey], which only moves when a NEW code is sent. A
  /// rejected code is the commoner case and left the boxes full — and a full
  /// pin field is inert: `maxLength` discards further keypresses and the
  /// decoration paints no caret past the last box, so the screen reads as
  /// broken while behaving as written.
  int _codeResetKey = 0;

  /// Keeps the primary CTA in its loading state while the PIN step is being
  /// resolved, between verification succeeding and the next screen appearing.
  ///
  /// Without it the spinner stops the instant the cubit emits PhoneEmailVerified
  /// and the screen sits idle-looking for the length of a round trip — which is
  /// the gap the black "second loading screen" used to fill. The wait did not
  /// get longer; it moved under the spinner the user was already watching.
  bool _advancing = false;
  String? _error;

  bool get _required => FeatureFlags.isEmailVerificationRequired;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(email);

  String _maskEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 1) return email;
    final name = email.substring(0, at);
    final domain = email.substring(at);
    final keep = name.length <= 2 ? 1 : 2;
    return '${name.substring(0, keep)}${'*' * (name.length - keep)}$domain';
  }

  // ── Phase 1: submit email → create account (sends code) ──────────────────
  void _onPrimary() {
    if (_phase == _Phase.email) {
      final email = _emailCtrl.text.trim();
      if (email.isEmpty || !_isValidEmail(email)) {
        setState(() => _error = 'Please enter a valid email address.');
        return;
      }
      setState(() => _error = null);
      if (_accountCreated) {
        // Correcting the address on an account that already exists.
        _awaitingEmailChange = true;
        context.read<PhonePasscodeCubit>().changeSignupEmail(email);
      } else {
        context.read<PhonePasscodeCubit>().submitSignup(email: email);
      }
    } else {
      // Phase 2: verify the entered code.
      context.read<PhonePasscodeCubit>().verifyEmailCode(_code);
    }
  }

  void _onSkip() {
    // Account already created (email present, just unverified). The login gate
    // re-prompts later only if the admin flips email verification to required.
    //
    // Same route as verifying, so the same resolve-then-navigate: skipping
    // should not be the one path that still lands on a black loading screen.
    _goToPin();
  }

  /// Continue to the transaction-PIN step, having resolved it first.
  ///
  /// See pin_step_prefetch.dart: the PIN screen used to ask the server whether
  /// a PIN already exists AFTER it was on screen, rendering a full-black page
  /// with a logo while it waited. Doing it here puts that wait under the
  /// Verify spinner instead, and the PIN keypad then paints on its first frame.
  Future<void> _goToPin() async {
    if (!mounted) return;
    setState(() => _advancing = true);
    try {
      await continueToPinSetup();
    } finally {
      // The screen is usually gone by now (offAllNamed); this only matters on
      // the path where navigation was refused and the user is still here.
      if (mounted) setState(() => _advancing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PhonePasscodeCubit, PhonePasscodeState>(
      listener: (context, state) {
        // A change-email request that came back clean: return to the code
        // phase, now showing the corrected address. A FAILURE falls through
        // to the generic handler below and is shown beside the field the user
        // is editing, which is where they can act on it.
        if (_awaitingEmailChange &&
            state is! PhonePasscodeLoading &&
            state is! PhonePasscodeFailure) {
          _awaitingEmailChange = false;
          setState(() {
            _phase = _Phase.code;
            _code = '';
          });
          showAppSnackbar(
            'Code sent',
            'We sent a new code to ${_emailCtrl.text.trim()}.',
            type: AppSnackbarType.success,
          );
          return;
        }
        if (_awaitingEmailChange && state is PhonePasscodeFailure) {
          _awaitingEmailChange = false;
        }
        if (state is PhoneSignupSuccess) {
          // Account created + verification code dispatched → reveal the code
          // section and hydrate the shared profile for downstream screens.
          context.read<AuthenticationCubit>().hydrateProfile(state.profile);
          setState(() {
            _phase = _Phase.code;
            // submitSignup CREATED the account. Re-submitting would be
            // rejected as a duplicate phone, so a later edit must take the
            // change-email path instead.
            _accountCreated = true;
            // The admin's dial, not a number compiled in here.
            _resendInitial = endpointRegistry.otpResendCooldownSeconds;
            _resendKey++;
          });
          // Moving to the code phase IS the confirmation, and that screen
          // names the address the code went to.
        } else if (state is PhoneEmailVerified) {
          context.read<AuthenticationCubit>().hydrateProfile(state.profile);
          _goToPin();
        } else if (state is PhoneEmailCodeResent) {
          // Nothing to show: the ResendCodeButton owns its own countdown and
          // restarts it on tap, which already tells the user the resend went
          // through. A toast on top of that is noise.
        } else if (state is PhonePasscodeFailure) {
          if (state.restartFlow) {
            // Not always an expiry — a lost phone number lands here too, and
            // the message says which. A title that contradicts the line under
            // it is worse than a general one.
            showAppSnackbar('Let\'s start that again', state.message,
                type: AppSnackbarType.error);
            Get.offAllNamed(AppRoutes.phoneEntry);
          } else {
            // On the CODE step the refusal is about the six digits on screen,
            // so clear them — otherwise the user is left tapping a full,
            // unresponsive field. On the EMAIL step there is nothing to clear.
            if (_phase == _Phase.code) {
              setState(() {
                _code = '';
                _codeResetKey++;
              });
            }
            showAppSnackbar(
                signupFailureTitle(state.message,
                    onCodeStep: _phase == _Phase.code),
                state.message,
                type: AppSnackbarType.error);
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is PhonePasscodeLoading || _advancing;
        final inCode = _phase == _Phase.code;
        return PhoneFlowScaffold(
          // BACK FROM THE CODE PHASE RETURNS TO THE EMAIL FIELD.
          //
          // Without this, back popped the whole step. A user who reached the
          // code screen and realised the address was wrong — the commonest
          // reason a code never arrives — had no way to correct it: the
          // account already existed, attached to an inbox they do not read,
          // and abandoning signup was the only exit.
          //
          // Only overridden while IN the code phase. On the email phase back
          // means what it always meant: leave this step.
          onBack: inCode
              ? () => setState(() {
                    _phase = _Phase.email;
                    _code = '';
                  })
              : null,
          title: inCode ? 'Verify your email' : 'Your email',
          subtitle: inCode
              ? 'Enter the 6-digit code we sent to ${_maskEmail(_emailCtrl.text.trim())}.'
              : 'We\'ll send a code to confirm it\'s really you, so make sure it\'s valid.',
          step: signupStepNumber(SignupStep.emailVerification),
          totalSteps: signupStepTotal(SignupStep.emailVerification),
          // Email phase: allow back to edit the stashed details. Code phase: the
          // account already exists, so block back to avoid a re-create attempt.
          showBack: !inCode,
          primaryLabel: inCode ? 'Verify' : 'Continue',
          isLoading: isLoading,
          onPrimary: isLoading ? null : _onPrimary,
          // Skip is offered once the account exists (code phase) and ONLY when
          // an admin has explicitly turned the requirement off.
          //
          // The build-flavour check that used to sit here is gone. It hard-wired
          // "mandatory in production", which meant the admin toggle was inert
          // exactly where it matters — an operator could switch verification off
          // and nothing changed for a single real user. The toggle is now the
          // single source of truth in every flavour.
          //
          // What replaces that safety is the DEFAULT: _required is true unless
          // the server has said otherwise, so a fresh install, a cleared cache
          // or an unreachable backend all show no skip. Being wrong now fails
          // towards asking for verification rather than away from it.
          secondaryAction: (inCode && !_required)
              ? Center(
                  child: TextButton(
                    onPressed: isLoading ? null : _onSkip,
                    style: TextButton.styleFrom(
                      foregroundColor: _brand,
                      padding:
                          EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Skip for now',
                            style: GoogleFonts.inter(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: _brand)),
                        SizedBox(width: 6.w),
                        Icon(Icons.arrow_forward_rounded,
                            size: 18.sp, color: _brand),
                      ],
                    ),
                  ),
                )
              : null,
          children: [
            SizedBox(height: inCode ? 4.h : 8.h),
            Center(
              // Smaller badge once the code section is in, so the Verify + Skip
              // CTAs stay on the white body (not the bottom purple wave).
              child: VerificationBadgeIcon(
                  icon: Icons.email_rounded, size: (inCode ? 56 : 84).r),
            ),
            SizedBox(height: inCode ? 14.h : 20.h),
            BuildFormField(
              name: 'email',
              placeholder: 'Email',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              enableSuggestions: false,
              // Once the account is created the email is fixed — lock the field.
              readOnly: inCode,
              prefixIcon:
                  const Icon(Icons.email_outlined, color: Colors.black45),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            if (_error != null) ...[
              SizedBox(height: 8.h),
              Text(_error!,
                  style: GoogleFonts.inter(
                      color: const Color(0xFFEF4444),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500)),
            ],
            // The verification code section slides down once the account exists.
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: inCode
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 24.h),
                        Text('Verification code',
                            style: GoogleFonts.inter(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: _ink)),
                        SizedBox(height: 12.h),
                        VerificationCodeInput(
                          key: ValueKey('code-$_resendKey-$_codeResetKey'),
                          // This verifies an EMAIL code. Leaving SMS autofill
                          // on subscribes the screen to Android's SMS
                          // retriever, whose default match is any 4-6 digit
                          // run in ANY incoming message — so an unrelated bank
                          // alert could overwrite a half-typed code.
                          enableSmsAutofill: false,
                          onChanged: (v) => _code = v,
                          onCompleted: (v) {
                            _code = v;
                            if (!isLoading) _onPrimary();
                          },
                        ),
                        SizedBox(height: 16.h),
                        ResendCodeButton(
                          key: ValueKey('resend-$_resendKey'),
                          initialSeconds: _resendInitial,
                          prompt: 'Didn\'t get the code? ',
                          onResend: () async {
                            // AWAITED, and the ANSWER decides the cooldown.
                            // Firing this and returning a fixed number started
                            // the countdown before the server had said
                            // anything, and kept it running when the answer
                            // was a refusal — so a rate-limit banner sat above
                            // a cheerful "Resend in 57s". null = nothing was
                            // sent, so nothing to count down.
                            final cubit = context.read<PhonePasscodeCubit>();
                            await cubit.resendSignupEmailCode();
                            if (!mounted) return null;
                            if (cubit.state is PhonePasscodeFailure) {
                              return null;
                            }
                            // The same dial the server reads, not a second
                            // number compiled in here.
                            return endpointRegistry.otpResendCooldownSeconds;
                          },
                        ),
                      ],
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
            // Reassurance shown while entering the email. Hidden in the code
            // phase to keep the slide compact so the Verify + "Skip for now"
            // CTAs land on the white body and stay visible.
            if (!inCode) ...[
              SizedBox(height: 28.h),
              const SecureVerificationNote(
                message:
                    'Your email is used to secure your account and recover access. '
                    'We only send a one-time code, never your password.',
              ),
              SizedBox(height: 8.h),
            ],
          ],
        );
      },
    );
  }
}
