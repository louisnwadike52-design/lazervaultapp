part of 'authentication_state.dart';

abstract class AuthenticationState extends Equatable {
  const AuthenticationState();

  @override
  List<Object?> get props => [];
}

class AuthenticationInitial extends AuthenticationState {
  const AuthenticationInitial();
}

// Checking for existing session
class AuthenticationCheckingSession extends AuthenticationState {
  const AuthenticationCheckingSession();
}

// Generic Loading state (can be used for various auth operations)
class AuthenticationLoading extends AuthenticationState {
  const AuthenticationLoading();
}

/// Signed in, with a profile — however the session was obtained.
///
/// THERE ARE TWO WAYS TO BE SIGNED IN AND THE DIFFERENCE MEANT NOTHING.
/// AuthenticationSuccess comes from an interactive sign-in;
/// AuthenticationAuthenticated comes from a session RESTORED at app start. So
/// `state is AuthenticationSuccess` is true only in the launch where somebody
/// typed their credentials and false on every cold start afterwards — which is
/// how the app is actually used.
///
/// 73 files type-tested one of the two. Every file that handled BOTH treated
/// them as equivalent — not one place in the app distinguished "just signed in"
/// from "restored" to do anything different — so the distinction was an
/// accident of the cubit's history that quietly broke any surface reachable
/// after a restart. The crypto deposit-routing control was invisible for
/// exactly this reason: correct server-side and whitelisted, but its gate read
/// a null user id on every normal launch.
///
/// Test for THIS when you mean "is somebody signed in". Test for a concrete
/// subclass only when you specifically mean how they got here.
abstract class AuthenticatedState extends AuthenticationState {
  const AuthenticatedState();

  ProfileEntity get profile;
}

// State indicating successful authentication (login, signup, social)
class AuthenticationSuccess extends AuthenticatedState {
  @override
  final ProfileEntity profile;

  const AuthenticationSuccess(this.profile);

  @override
  List<Object?> get props => [profile];
}

// Risk-based step-up: login needs an OTP before a session is issued. The login
// screen navigates to the OTP screen, which calls AuthenticationCubit.verifyLoginOtp.
class LoginStepUpRequired extends AuthenticationState {
  final String stepUpToken;
  final String method; // "email" | "sms"
  final String destination; // masked, for display

  /// Code lifetime in seconds as the server reported it. 0 = not supplied.
  final int expiresInSeconds;

  /// Whether this identity has signed in on THIS INSTALL before.
  ///
  /// Drives only the wording of the challenge screen, never whether it is
  /// shown — the server alone decides that. The screen used to assert "New
  /// sign-in detected on this device" unconditionally, which was false for
  /// anyone unlocking a phone they use daily and trains people to dismiss the
  /// one warning that should never be dismissed.
  ///
  /// Defaults to FALSE so any path that has not been taught to resolve it
  /// keeps the cautious wording. Over-warning is recoverable; under-warning
  /// on a device that really is new is not.
  final bool knownDevice;

  /// The OTHER channel the server says is usable, masked for display. Empty
  /// when there is none — see StepUpResend for why the client is told rather
  /// than left to infer it.
  final String altMethod;
  final String altDestination;

  const LoginStepUpRequired({
    required this.stepUpToken,
    required this.method,
    required this.destination,
    this.expiresInSeconds = 0,
    this.knownDevice = false,
    this.altMethod = '',
    this.altDestination = '',
  });

  @override
  List<Object?> get props => [
        stepUpToken,
        method,
        destination,
        expiresInSeconds,
        knownDevice,
        altMethod,
        altDestination,
      ];
}

// 2FA required at login: the user has 2FA enabled. The login screen navigates to
// the TwoFactorVerificationScreen with this temp token + method.
class LoginTwoFactorRequired extends AuthenticationState {
  final String twoFactorToken;
  final String method; // "totp" | "sms" | "email"

  const LoginTwoFactorRequired(
      {required this.twoFactorToken, required this.method});

  @override
  List<Object?> get props => [twoFactorToken, method];
}

// State indicating user is authenticated (alias for AuthenticationSuccess)
class AuthenticationAuthenticated extends AuthenticatedState {
  @override
  final ProfileEntity profile;

  const AuthenticationAuthenticated(this.profile);

  @override
  List<Object?> get props => [profile];
}

// Email verified state
class EmailVerified extends AuthenticationState {
  final ProfileEntity profile;

  const EmailVerified(this.profile);

  @override
  List<Object?> get props => [profile];
}

// Password reset email sent
class PasswordResetEmailSent extends AuthenticationState {
  const PasswordResetEmailSent();
}

// Password reset completed
class PasswordResetSuccess extends AuthenticationState {
  const PasswordResetSuccess();
}

// Forgot Password Flow State
class ForgotPasswordInProgress extends AuthenticationState {
  const ForgotPasswordInProgress({
    this.email = '',
    this.isLoading = false,
    this.errorMessage,
  });

  final String email;
  final bool isLoading;
  final String? errorMessage;

  ForgotPasswordInProgress copyWith({
    String? email,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ForgotPasswordInProgress(
      email: email ?? this.email,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [email, isLoading, errorMessage];
}

// Reset Password Flow State
class ResetPasswordInProgress extends AuthenticationState {
  const ResetPasswordInProgress({
    this.email = '',
    this.token = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.isLoading = false,
    this.errorMessage,
  });

  final String email;
  final String token;
  final String newPassword;
  final String confirmPassword;
  final bool isLoading;
  final String? errorMessage;

  ResetPasswordInProgress copyWith({
    String? email,
    String? token,
    String? newPassword,
    String? confirmPassword,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ResetPasswordInProgress(
      email: email ?? this.email,
      token: token ?? this.token,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props =>
      [email, token, newPassword, confirmPassword, isLoading, errorMessage];
}

class UserCreated extends AuthenticationState {
  const UserCreated();
}

class AuthenticationError extends AuthenticationState {
  const AuthenticationError(this.message, {this.code = ''});

  final String message;

  /// Stable server reason, when there is one (LoginResponse.error_code):
  /// OTP_EXPIRED, OTP_USED, OTP_ATTEMPTS_EXCEEDED, OTP_INCORRECT,
  /// STEP_UP_SESSION_EXPIRED, STEP_UP_UNAVAILABLE.
  ///
  /// The OTP screen has to treat these differently — a wrong code keeps the
  /// user on the screen to retry, everything else is terminal and needs a
  /// fresh sign-in — and matching on prose breaks the moment copy is reworded.
  final String code;

  @override
  List<Object?> get props => [message, code];
}

// Enum to track which contact type was entered on page 1
enum PrimaryContactType {
  email,
  phone,
  none, // Initial state before user chooses
}

// Enum to track identity verification type per country
enum IdentityType {
  // Nigeria
  bvn, // Bank Verification Number (11 digits)
  nin, // National Identification Number (11 digits)

  // UK
  passport, // UK Passport
  drivingLicence, // UK Driving Licence

  // US
  ssn, // Social Security Number (last 4 or full)
  stateId, // State-issued ID
  usPassport, // US Passport

  // Ghana
  ghanaCard, // Ghana Card (National ID)
  ghanaVoterId, // Ghana Voter ID
  ghanaPassport, // Ghana Passport

  // Kenya
  kenyaNationalId, // Kenya National ID
  kenyaPassport, // Kenya Passport

  // South Africa
  saId, // South African ID Number
  saPassport, // South African Passport
}

/// Helper extension to get display name and validation info for identity types
extension IdentityTypeExtension on IdentityType {
  String get displayName {
    switch (this) {
      case IdentityType.bvn:
        return 'BVN';
      case IdentityType.nin:
        return 'NIN';
      case IdentityType.passport:
        return 'Passport';
      case IdentityType.drivingLicence:
        return 'Driving Licence';
      case IdentityType.ssn:
        return 'Social Security Number';
      case IdentityType.stateId:
        return 'State ID';
      case IdentityType.usPassport:
        return 'US Passport';
      case IdentityType.ghanaCard:
        return 'Ghana Card';
      case IdentityType.ghanaVoterId:
        return 'Voter ID';
      case IdentityType.ghanaPassport:
        return 'Ghana Passport';
      case IdentityType.kenyaNationalId:
        return 'National ID';
      case IdentityType.kenyaPassport:
        return 'Kenya Passport';
      case IdentityType.saId:
        return 'SA ID Number';
      case IdentityType.saPassport:
        return 'SA Passport';
    }
  }

  String get placeholder {
    switch (this) {
      case IdentityType.bvn:
        return 'Enter your 11-digit BVN';
      case IdentityType.nin:
        return 'Enter your 11-digit NIN';
      case IdentityType.passport:
      case IdentityType.usPassport:
      case IdentityType.ghanaPassport:
      case IdentityType.kenyaPassport:
      case IdentityType.saPassport:
        return 'Enter your passport number';
      case IdentityType.drivingLicence:
        return 'Enter your driving licence number';
      case IdentityType.ssn:
        return 'Enter your SSN (last 4 digits)';
      case IdentityType.stateId:
        return 'Enter your state ID number';
      case IdentityType.ghanaCard:
        return 'Enter your Ghana Card number';
      case IdentityType.ghanaVoterId:
        return 'Enter your Voter ID number';
      case IdentityType.kenyaNationalId:
        return 'Enter your National ID number';
      case IdentityType.saId:
        return 'Enter your 13-digit SA ID number';
    }
  }

  String get description {
    switch (this) {
      case IdentityType.bvn:
        return '';
      case IdentityType.nin:
        return '';
      case IdentityType.passport:
        return 'Your UK passport number is 9 characters.';
      case IdentityType.drivingLicence:
        return 'Your UK driving licence number from your photocard licence.';
      case IdentityType.ssn:
        return 'Your Social Security Number (we only need the last 4 digits for verification).';
      case IdentityType.stateId:
        return 'The ID number from your state-issued identification card.';
      case IdentityType.usPassport:
        return 'Your US passport number (9 digits).';
      case IdentityType.ghanaCard:
        return 'Your Ghana Card number (GHA-XXXXXXXXX-X format).';
      case IdentityType.ghanaVoterId:
        return 'Your Ghana Voter ID number from your voter registration card.';
      case IdentityType.ghanaPassport:
        return 'Your Ghana passport number.';
      case IdentityType.kenyaNationalId:
        return 'Your Kenya National ID number (8 digits).';
      case IdentityType.kenyaPassport:
        return 'Your Kenya passport number.';
      case IdentityType.saId:
        return 'Your 13-digit South African ID number.';
      case IdentityType.saPassport:
        return 'Your South African passport number.';
    }
  }

  int? get maxLength {
    switch (this) {
      case IdentityType.bvn:
      case IdentityType.nin:
        return 11;
      case IdentityType.ssn:
        return 4; // Last 4 only
      case IdentityType.saId:
        return 13;
      case IdentityType.kenyaNationalId:
        return 8;
      case IdentityType.passport:
        return 9;
      case IdentityType.usPassport:
        return 9;
      default:
        return null;
    }
  }

  /// Get available identity types for a country
  static List<IdentityType> forCountry(String countryCode) {
    switch (countryCode) {
      case 'NG':
        return [IdentityType.bvn, IdentityType.nin];
      case 'GB':
        return [IdentityType.passport, IdentityType.drivingLicence];
      case 'US':
        return [
          IdentityType.ssn,
          IdentityType.stateId,
          IdentityType.usPassport
        ];
      case 'GH':
        return [
          IdentityType.ghanaCard,
          IdentityType.ghanaVoterId,
          IdentityType.ghanaPassport
        ];
      case 'KE':
        return [IdentityType.kenyaNationalId, IdentityType.kenyaPassport];
      case 'ZA':
        return [IdentityType.saId, IdentityType.saPassport];
      default:
        return [];
    }
  }

  /// Get the default identity type for a country
  static IdentityType defaultForCountry(String countryCode) {
    switch (countryCode) {
      case 'NG':
        return IdentityType.bvn;
      case 'GB':
        return IdentityType.passport;
      case 'US':
        return IdentityType.ssn;
      case 'GH':
        return IdentityType.ghanaCard;
      case 'KE':
        return IdentityType.kenyaNationalId;
      case 'ZA':
        return IdentityType.saId;
      default:
        return IdentityType.bvn;
    }
  }
}

// Passcode Setup States
class PasscodeSetupInProgress extends AuthenticationState {
  const PasscodeSetupInProgress({
    this.enteredPasscode = '',
    this.isConfirmMode = false,
    this.initialPasscode = '',
    this.isRegistering = false,
    this.errorMessage,
  });

  final String enteredPasscode;
  final bool isConfirmMode;
  final String initialPasscode;
  final bool isRegistering;
  final String? errorMessage;

  PasscodeSetupInProgress copyWith({
    String? enteredPasscode,
    bool? isConfirmMode,
    String? initialPasscode,
    bool? isRegistering,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PasscodeSetupInProgress(
      enteredPasscode: enteredPasscode ?? this.enteredPasscode,
      isConfirmMode: isConfirmMode ?? this.isConfirmMode,
      initialPasscode: initialPasscode ?? this.initialPasscode,
      isRegistering: isRegistering ?? this.isRegistering,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        enteredPasscode,
        isConfirmMode,
        initialPasscode,
        isRegistering,
        errorMessage,
      ];
}

// Passcode Login States
class PasscodeLoginInProgress extends AuthenticationState {
  const PasscodeLoginInProgress({
    this.enteredPasscode = '',
    this.isAuthenticating = false,
    this.errorMessage,
  });

  final String enteredPasscode;
  final bool isAuthenticating;
  final String? errorMessage;

  PasscodeLoginInProgress copyWith({
    String? enteredPasscode,
    bool? isAuthenticating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PasscodeLoginInProgress(
      enteredPasscode: enteredPasscode ?? this.enteredPasscode,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        enteredPasscode,
        isAuthenticating,
        errorMessage,
      ];
}

class AuthenticationFailure extends AuthenticationState {
  final String message;
  final int? statusCode;

  const AuthenticationFailure(this.message, {this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class FacialRecognitionEnabled extends AuthenticationState {
  final bool isEnabled;
  final String? registeredAt;

  const FacialRecognitionEnabled({
    required this.isEnabled,
    this.registeredAt,
  });

  @override
  List<Object?> get props => [isEnabled, registeredAt];
}

/// The signed-in customer's profile, from whichever authenticated state is
/// live — or null when nobody is signed in.
///
/// THERE ARE TWO AUTHENTICATED STATES AND THE DIFFERENCE IS INVISIBLE AT THE
/// CALL SITE:
///
///   AuthenticationSuccess       — emitted by an interactive sign-in
///                                 (password, passcode, OTP, social)
///   AuthenticationAuthenticated — emitted when an existing session is
///                                 RESTORED at app start
///
/// So `state is AuthenticationSuccess` is true in the session where somebody
/// typed their credentials and false on every cold start afterwards — which is
/// how most people use the app most of the time. A feature gate written that
/// way reads "signed in" as false for a signed-in customer, and simply never
/// appears. That is exactly what happened to the crypto deposit-routing
/// control: correct server-side, whitelisted, and invisible on the device
/// because the only person who would ever have seen it was somebody who had
/// just logged in on that launch.
///
/// Use this instead of testing either class. Measured 2026-12-01: 74 files
/// test only AuthenticationSuccess. Many are post-sign-in screens where that
/// is genuinely the live state; any surface reachable after a RESTART is not.
ProfileEntity? authenticatedProfile(AuthenticationState state) =>
    state is AuthenticatedState ? state.profile : null;
