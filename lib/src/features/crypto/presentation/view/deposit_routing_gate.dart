import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_state.dart';

/// Whether this customer may see deposit routing at all.
///
/// ONE DEFINITION FOR EVERY ENTRY POINT. There are three — the gear in the
/// crypto top bar, the Crypto Tools card, and the row on each coin's deposit
/// sheet — and each had its own copy of "read the auth state, pull email and
/// id, ask FeatureFlags". Three copies of a gate is three chances for one of
/// them to keep showing a control the server will refuse (CLAUDE.md §4a-bis:
/// the cost of a second implementation is the day the two disagree).
///
/// It reads the id AND the email because the whitelist is published as sha256
/// digests of either, and a pilot cohort is listed by whichever the operator
/// had to hand.
///
/// FALSE when the auth state is not a success — including while the profile is
/// still loading. Deliberate, and the safe direction: the control authorises
/// unattended selling, so an unknown customer is not offered it.
bool cryptoDepositRoutingVisible(BuildContext context) {
  // A MISSING PROVIDER IS A FALSE, NOT A CRASH. context.read throws
  // ProviderNotFoundException when AuthenticationCubit is not above the
  // caller, and this helper is now asked from four places — including two
  // deposit-address screens that previously had no bloc dependency at all. A
  // thrown exception there would take down a screen showing a customer their
  // deposit address, to decide whether to draw one optional row. Refusing is
  // both safer and the same answer the gate gives when it cannot identify the
  // customer.
  try {
    final auth = context.read<AuthenticationCubit>().state;
    final email =
        auth is AuthenticationSuccess ? auth.profile.user.email : null;
    final userId = auth is AuthenticationSuccess ? auth.profile.user.id : null;
    return FeatureFlags.cryptoDepositRoutingAvailable(
        email: email, userId: userId);
  } catch (_) {
    return false;
  }
}
