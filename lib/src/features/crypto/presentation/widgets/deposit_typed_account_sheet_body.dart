part of 'deposit_typed_account_sheet.dart';

/// The view for [DepositTypedAccountSheet]. A `part`, so it shares the state
/// class's private members and the parent's imports — the zero-behaviour-change
/// way to keep each file readable (root CLAUDE.md §4).
extension _TypedAccountView on _DepositTypedAccountSheetState {
  static const _card = Color(0xFF14121C);
  static const _accent = Color(0xFF9F7AEA);

  Widget _buildSheet(BuildContext context) {
    return BlocProvider.value(
      value: widget.cubit,
      child: Padding(
        // The keyboard is up for the whole of this sheet, so the field and the
        // resolved name must sit above it rather than behind it.
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 20.h),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          // min, so the sheet is only as tall as what it is showing. The
          // destination sheet shipped with an inner Column left at the default
          // MainAxisSize.max and ballooned to fill the screen.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _grabber(),
              Text(
                'Add a bank account',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Enter the account number and we will find the bank and the '
                'account name.',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  height: 1.4,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(height: 16.h),
              _numberField(),
              BlocBuilder<AccountVerificationCubit, AccountVerificationState>(
                builder: (context, state) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._resolutionArea(context, state),
                    SizedBox(height: 16.h),
                    _continueButton(context, state),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grabber() => Center(
    child: Container(
      width: 38.w,
      height: 4.h,
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(2.r),
      ),
    ),
  );

  Widget _numberField() {
    return TextField(
      controller: _number,
      autofocus: true,
      keyboardType: TextInputType.number,
      // 11, not 10: the wallet banks assign phone-number-based accounts that
      // carry a leading zero. isCompleteDestinationAccount knows both forms.
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(11),
      ],
      style: GoogleFonts.inter(
        fontSize: 16.sp,
        color: Colors.white,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
      onChanged: _onNumberChanged,
      decoration: InputDecoration(
        hintText: 'Account number',
        hintStyle: GoogleFonts.inter(
          fontSize: 14.sp,
          color: Colors.white.withValues(alpha: 0.35),
          letterSpacing: 0,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  /// Everything between the number field and Continue: the resolution spinner,
  /// the candidate banks, the resolved name, and the manual fallback.
  List<Widget> _resolutionArea(
    BuildContext context,
    AccountVerificationState state,
  ) {
    final out = <Widget>[];

    if (_resolving || state is AccountVerificationLoading) {
      out.add(
        _status(
          icon: null,
          text: _resolving ? 'Finding the bank…' : 'Checking the account…',
        ),
      );
      return out;
    }

    // SEVERAL BANKS SHARE THIS NUMBER — the customer chooses, because each one
    // resolves to a different person.
    if (_suggestions.length > 1) {
      out
        ..add(SizedBox(height: 14.h))
        ..add(
          Text(
            'More than one bank matches this number',
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        )
        ..add(SizedBox(height: 8.h));
      for (final s in _suggestions) {
        out
          ..add(_candidate(s))
          ..add(SizedBox(height: 8.h));
      }
      return out;
    }

    if (state is AccountVerificationSuccess) {
      out
        ..add(SizedBox(height: 14.h))
        ..add(_resolvedCard(state))
        ..add(SizedBox(height: 10.h))
        ..add(_changeBankLink());
      return out;
    }

    if (state is AccountVerificationFailure) {
      out
        ..add(SizedBox(height: 14.h))
        ..add(
          _status(
            icon: Icons.error_outline_rounded,
            text: state.userMessage.trim().isNotEmpty
                ? state.userMessage
                : 'We could not confirm that account.',
            danger: true,
          ),
        );
    }

    // The manual picker, shown once resolution could not answer or the
    // customer asked to overrule it.
    if (_bankFieldRevealed) {
      out
        ..add(SizedBox(height: 14.h))
        ..add(_bankRow());
    }
    return out;
  }

  Widget _candidate(AccountSuggestion s) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => _apply(s),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.bankName,
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    s.accountName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11.sp,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.sp,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  /// The resolved holder, which is the thing the customer is really being
  /// asked to check. Given its own card so it cannot be skimmed past.
  Widget _resolvedCard(AccountVerificationSuccess s) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: _accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_rounded, size: 18.sp, color: _accent),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.accountName.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  '${s.bankName} · ${maskAccountNumber(s.accountNumber)}',
                  style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _changeBankLink() {
    return GestureDetector(
      onTap: _pickBank,
      child: Text(
        'Not the right bank? Choose it yourself',
        style: GoogleFonts.inter(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: _accent,
        ),
      ),
    );
  }

  Widget _bankRow() {
    final chosen = _bankName;
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: _pickBank,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(Icons.account_balance_rounded, size: 18.sp, color: _accent),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                chosen ?? 'Choose the bank',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: chosen == null
                      ? Colors.white.withValues(alpha: 0.6)
                      : Colors.white,
                ),
              ),
            ),
            Icon(
              Icons.expand_more_rounded,
              size: 20.sp,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _status({IconData? icon, required String text, bool danger = false}) {
    final colour = danger ? const Color(0xFFF87171) : Colors.white;
    return Padding(
      padding: EdgeInsets.only(top: 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon == null)
            SizedBox(
              width: 14.w,
              height: 14.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _accent.withValues(alpha: 0.8),
              ),
            )
          else
            Icon(icon, size: 16.sp, color: colour),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                height: 1.4,
                color: colour.withValues(alpha: danger ? 1 : 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Enabled ONLY on a resolved name. That reading is the single human check
  /// between a mistyped digit and a standing instruction to pay a stranger, so
  /// there is deliberately no way to continue without it — not even a manual
  /// "I know the name" escape, which would defeat the comparison
  /// banking-service makes at every payout.
  Widget _continueButton(BuildContext context, AccountVerificationState state) {
    final ready = state is AccountVerificationSuccess && _bankCode != null;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: ready ? () => _confirm(state.accountName) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _accent,
          disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
          padding: EdgeInsets.symmetric(vertical: 15.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Text(
          ready ? 'Use this account' : 'Enter an account number',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: ready ? Colors.white : Colors.white.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}
