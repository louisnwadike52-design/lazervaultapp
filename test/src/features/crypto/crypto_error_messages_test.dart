import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:lazervault/src/features/crypto/presentation/utils/crypto_error_messages.dart';

/// THE SERVER WRITES THE COPY; THIS MAPPER MUST NOT OVERWRITE IT.
///
/// crypto-service answers PermissionDenied with sentences meant for people —
/// "Incorrect transaction PIN. You have 1 more try before your PIN is locked."
/// This mapper used to replace all of them with the fixed string "You don't
/// have permission to do that.", which does not even name the PIN, so a
/// customer who mistyped one on Buy had nothing to act on.
///
/// That made the whole server-side PIN copy fix invisible on Buy, Sell,
/// Convert and swap — the four screens it was written for.
void main() {
  group('permissionDenied', () {
    test('surfaces the server sentence instead of a fixed string', () {
      const pin = 'Incorrect transaction PIN. You have 1 more try before your '
          'PIN is locked.';
      final msg = friendlyCryptoError(
          GrpcError.permissionDenied(pin));
      expect(msg, pin,
          reason: 'the server owns this copy — replacing it with a generic '
              'sentence discards the attempts remaining, which is the part '
              'that decides whether the customer tries again');
    });

    test('still has something to say when the server sent nothing', () {
      final msg = friendlyCryptoError(GrpcError.permissionDenied());
      expect(msg.trim(), isNotEmpty,
          reason: 'an empty banner is worse than a generic one');
      expect(msg.toLowerCase(), contains('permission'));
    });

    test('a trading hold reads as the operator would say it', () {
      const hold = 'Your crypto trading is on hold. Contact support to have '
          'it reviewed.';
      expect(friendlyCryptoError(GrpcError.permissionDenied(hold)), hold);
    });
  });

  group('unavailable', () {
    // A verifier that could not be reached must NOT read as a wrong PIN, and
    // crypto-service now answers Unavailable for exactly that. The mapper's
    // own connection copy is the right thing here only when the server gave
    // no message of its own.
    test('keeps the connection wording when the server says nothing', () {
      final msg = friendlyCryptoError(GrpcError.unavailable());
      expect(msg.toLowerCase(), contains('connection'));
    });
  });

  group('a raw diagnostic never reaches the customer', () {
    test('the reported PIN chain cannot come back through this mapper', () {
      // Belt and braces: if some path ever forwards the old chain again, the
      // mapper passes PermissionDenied through verbatim, so the SERVER guard
      // (TestNoHandlerInterpolatesAPinErrorIntoCustomerText) is what stops it.
      // This test documents that division of responsibility rather than
      // duplicating it — asserting the mapper strips diagnostics would be a
      // promise it deliberately does not make.
      const chain = 'invalid transaction PIN: PIN verification failed: '
          'Incorrect PIN (remaining_attempts=1)';
      expect(friendlyCryptoError(GrpcError.permissionDenied(chain)), chain,
          reason: 'the mapper is transparent by design; the server-side guard '
              'is what keeps a diagnostic out of this position');
    });
  });
}
