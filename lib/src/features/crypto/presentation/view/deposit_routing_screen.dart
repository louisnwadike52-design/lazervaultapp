import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lazervault/core/utils/currency_formatter.dart';
import 'package:lazervault/src/features/transaction_pin/widgets/transaction_pin_modal.dart';

import '../../../../../core/services/injection_container.dart';
import '../../../../core/grpc/crypto_grpc_client.dart';
import '../../../../generated/crypto.pb.dart'
    show DepositRouting, DepositRoutingPref;
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_state.dart';
import '../../../open_banking/cubit/open_banking_cubit.dart';
import '../../../recipients/presentation/cubit/account_verification_cubit.dart';
import 'package:lazervault/core/utils/transfer_metadata_keys.dart';

import '../../cubit/deposit_routing_cubit.dart';
import '../../cubit/deposit_routing_state.dart';
import '../widgets/deposit_destination_choice.dart';
import '../widgets/deposit_destination_sheet.dart';
import '../widgets/deposit_routing_outcome.dart';

part 'deposit_routing_receipts.dart';

const _bg = Color(0xFF0A0A0A);
const _card = Color(0xFF1F1F1F);
const _accent = Color.fromARGB(255, 78, 3, 208);
const _sub = Color(0xFF9CA3AF);

/// Deposit routing: what happens to a crypto deposit when it arrives.
///
/// Three answers per asset — keep it in the crypto wallet (the default and
/// today's behaviour), sell it and keep the naira in the Lazervault wallet, or
/// sell it and send the naira to a bank. The `*` row is the answer for every
/// asset without one of its own, so a coin that arrives before the customer has
/// thought about it still has one.
class DepositRoutingScreen extends StatelessWidget {
  const DepositRoutingScreen({super.key, this.focusCurrency});

  /// A coin the customer arrived here to set, lowercased — the deposit sheet
  /// passes the asset whose address they are looking at.
  ///
  /// Without it this screen can only EDIT overrides that already exist, so a
  /// customer wanting to treat one coin differently from their default would
  /// have nowhere to say so. With it, a row for that coin is shown even when
  /// no override exists yet.
  final String? focusCurrency;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DepositRoutingCubit(client: serviceLocator<CryptoGrpcClient>())
            ..load(),
      child: _DepositRoutingView(focusCurrency: focusCurrency),
    );
  }
}

class _DepositRoutingView extends StatelessWidget {
  const _DepositRoutingView({this.focusCurrency});
  final String? focusCurrency;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        // AN EXPLICIT, VISIBLE WAY BACK.
        //
        // AppBar's automatic leading was being drawn in the ambient theme's
        // icon colour against this screen's near-black ground, so the only
        // route back to Crypto was the OS gesture — and on a settings screen
        // reached from a gear, a customer who does not use that gesture is
        // simply stuck.
        //
        // The chip is the same 34x34 / #1F1F1F / 10.r shape as the crypto
        // page's own top-bar buttons (see cryptoSettingsButton), so arriving
        // from that bar and going back use the same visual language rather
        // than two different ideas of what a control looks like.
        //
        // maybePop, not pop: this screen is also pushed from the deposit
        // sheet's routing row and from its own per-coin flow, and popping a
        // route that is not there throws.
        leading: Padding(
          padding: EdgeInsets.only(left: 12.w),
          child: Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                height: 34.h,
                width: 34.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1F1F),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 18.sp),
              ),
            ),
          ),
        ),
        leadingWidth: 58.w,
        title: Text('Deposit routing',
            style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
      ),
      body: BlocConsumer<DepositRoutingCubit, DepositRoutingState>(
        listener: (context, state) {
          // Reported as a snackbar rather than inline, so a refusal cannot be
          // mistaken for the current setting. The message is the SERVER's
          // wording wherever there is one.
          final notice = state.notice;
          final error = state.error;
          if (error != null && error.isNotEmpty) {
            Get.snackbar('Not saved', error,
                backgroundColor: Colors.red.shade900,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM);
          } else if (notice != null && notice.isNotEmpty) {
            Get.snackbar('Saved', notice,
                backgroundColor: _accent,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM);
          }
        },
        builder: (context, state) {
          if (state.status == DepositRoutingStatus.loading &&
              state.policy == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == DepositRoutingStatus.failure &&
              state.policy == null) {
            return _Retry(
              message: state.error ?? 'We could not load your settings.',
              onRetry: () => context.read<DepositRoutingCubit>().load(),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<DepositRoutingCubit>().load(),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
              children: [
                // THE JOURNEY FIRST, the policy second. A customer opening
                // this screen wants to know what happens to their money; the
                // floors and ceilings only matter once they know that.
                _WhatHappens(state: state),
                SizedBox(height: 12.h),
                _PolicyNotice(state: state),
                SizedBox(height: 16.h),
                // PER COIN FIRST. A customer thinks about their coins one by
                // one; each card shows the answer in force for that coin (its
                // own, or the one it inherits), so the setting a coin actually
                // has is never left blank. The every-coin default sits beneath
                // them as the fallback the per-coin answers build on.
                ..._perCoinSection(state, focusCurrency),
                _DefaultRow(state: state),
                SizedBox(height: 20.h),
                _DepositRoutingReceipts(routings: state.routings),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Explains the operator's policy, so a refusal is never unexplained.
class _PolicyNotice extends StatelessWidget {
  const _PolicyNotice({required this.state});
  final DepositRoutingState state;

  @override
  Widget build(BuildContext context) {
    final lines = <String>[];
    if (!state.routingAvailable) {
      // Said plainly, and said even though the screen stays usable: a customer
      // may configure a destination now and have it honoured when the feature
      // is switched on. Hiding the fact would make a stored instruction that
      // does nothing look broken.
      lines.add(
          'Automatic selling is not switched on for your account yet. You can '
          'set a destination now and we will use it once it is.');
    }
    // WHAT AN INSTRUCTION ACTUALLY COVERS, said first.
    //
    // The '*' card is labelled "All coins", and with the shipped policy
    // (asset_mode=selected, selected_assets=usdt,usdc) that is not true: a
    // customer setting it to "sell to my bank" is told their BTC will be sold
    // and it will not be. A control that over-promises about money is worse
    // than one that explains its limits.
    final scope = state.scopeSentence;
    if (scope.isNotEmpty) lines.add(scope);

    // THE ONE THING "every coin" ADDS that stablecoins did not: a volatile
    // coin is sold at whatever the market is doing the moment it lands, so the
    // naira is not knowable in advance. Said here rather than refused, because
    // the operator chose to allow it — the customer is told plainly and decides.
    if (state.policy?.assetMode == 'all') {
      lines.add(
          'Each coin is sold at the market rate the moment it arrives, so '
          'the naira you receive depends on the price at that time. A coin that '
          'cannot be sold for naira stays in your crypto wallet.');
    }

    final min = state.policy?.minFiatMinor.toInt() ?? 0;
    if (min > 0) {
      lines.add('Deposits worth less than ${_naira(min)} stay in your crypto '
          'wallet. The exchange will not sell an amount that small.');
    }
    final max = state.policy?.maxFiatMinor.toInt() ?? 0;
    if (max > 0) {
      lines.add('Deposits worth more than ${_naira(max)} stay in your wallet '
          'so the decision is yours.');
    }
    final left = state.dailyRemainingMinor;
    if (left != null) {
      lines.add('${_naira(left)} left of today\'s automatic limit.');
    }
    if (lines.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: _accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in lines) ...[
            Text(l,
                style: GoogleFonts.inter(
                    fontSize: 12.sp, height: 1.45, color: Colors.white70)),
            if (l != lines.last) SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.inter(
          fontSize: 13.sp, fontWeight: FontWeight.w600, color: _sub));
}

class _Retry extends StatelessWidget {
  const _Retry({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(message,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 13.sp, height: 1.45, color: Colors.white70)),
            SizedBox(height: 16.h),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

/// Formats minor units as naira. KOBO IN, NAIRA OUT — every figure the server
/// sends this screen is in minor units, and rendering one of them as naira
/// without the divide is the 100x error root CLAUDE.md names.
///
/// The currency is named explicitly rather than taken from the device locale:
/// these caps are stored in kobo under
/// crypto.deposit_routing.daily_cap_minor_ngn, so they are naira whatever the
/// customer's display currency happens to be.
String _naira(int minor) =>
    CurrencySymbols.formatAmountWithCurrency(minor / 100, 'NGN');
