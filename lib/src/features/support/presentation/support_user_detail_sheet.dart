import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

import '../data/support_user_api.dart';
import '../data/support_user_models.dart';

/// Opens the PII-safe user profile for a support agent as a bottom sheet — the
/// in-app equivalent of the console's "open this user" modal. Pass a loaded
/// [user], or a [userId] to fetch. Shows only what the backend allow-lists:
/// name, contact, onboarding state and dates. Never IDs, balances or secrets.
Future<void> showSupportUserDetail(
  BuildContext context, {
  required SupportUserApi api,
  SupportUser? user,
  String? userId,
}) {
  return showAppBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (_) =>
        _SupportUserDetailBody(api: api, initial: user, userId: userId),
  );
}

const _statusLabels = {
  'created': 'Account created',
  'email_verified': 'Email verified',
  'phone_verified': 'Phone verified',
  'passcode_set': 'Passcode set',
  'identity_verified': 'Identity verified',
  'complete': 'Onboarding complete',
};

String _statusLabel(String v) =>
    _statusLabels[v] ?? (v.isEmpty ? 'Unknown' : v.replaceAll('_', ' '));

class _SupportUserDetailBody extends StatefulWidget {
  const _SupportUserDetailBody({required this.api, this.initial, this.userId});
  final SupportUserApi api;
  final SupportUser? initial;
  final String? userId;

  @override
  State<_SupportUserDetailBody> createState() => _SupportUserDetailBodyState();
}

class _SupportUserDetailBodyState extends State<_SupportUserDetailBody> {
  SupportUser? _user;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _user = widget.initial;
    // Fetch only when we were handed an id without an already-loaded user.
    if (_user == null && (widget.userId ?? '').isNotEmpty) _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final u = await widget.api.detail(widget.userId!);
      if (!mounted) return;
      setState(() {
        _user = u;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16.w, 4.h, 16.w, 16.h + MediaQuery.of(context).viewInsets.bottom),
      child: _loading
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 40.h),
              child: const Center(child: CircularProgressIndicator()))
          : _error != null
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 28.h),
                  child: Text(_error!,
                      style: TextStyle(color: theme.colorScheme.error)))
              : _user == null
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: 28.h),
                      child: const Text('No profile to show.'))
                  : _profile(theme, _user!),
    );
  }

  Widget _profile(ThemeData theme, SupportUser u) {
    final initials = u.fullName.trim().isEmpty
        ? '?'
        : u.fullName
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
            .join();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 22.r,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(initials,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimaryContainer)),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(u.fullName,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  if (u.username.trim().isNotEmpty)
                    Text('@${u.username}',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            if (u.isArchived)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(20.r)),
                child: Text('Archived',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.onErrorContainer)),
              ),
          ],
        ),
        SizedBox(height: 16.h),
        _row(theme, Icons.alternate_email, 'Email',
            u.email.isEmpty ? '—' : u.email,
            verified: u.email.isNotEmpty ? u.emailVerified : null),
        _row(theme, Icons.phone_outlined, 'Phone',
            u.phone.isEmpty ? '—' : u.phone,
            verified: u.phone.isNotEmpty ? u.phoneVerified : null),
        _row(theme, Icons.flag_outlined, 'Onboarding',
            _statusLabel(u.signupStatus)),
        _row(theme, Icons.verified_user_outlined, 'KYC tier',
            'Tier ${u.kycTier}'),
        if (u.countryCode.trim().isNotEmpty)
          _row(theme, Icons.public, 'Country', u.countryCode),
        if (u.referredByCode.trim().isNotEmpty)
          _row(theme, Icons.link, 'Referral code', u.referredByCode),
        _row(theme, Icons.event_outlined, 'Joined', _date(u.createdAt)),
        _row(theme, Icons.login, 'Last seen', _date(u.lastLoginAt)),
      ],
    );
  }

  Widget _row(ThemeData theme, IconData icon, String label, String value,
      {bool? verified}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.sp, color: theme.colorScheme.onSurfaceVariant),
          SizedBox(width: 10.w),
          SizedBox(
            width: 92.w,
            child: Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Row(
              children: [
                Flexible(
                    child: Text(value,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500))),
                if (verified != null) ...[
                  SizedBox(width: 6.w),
                  Icon(
                    verified ? Icons.check_circle : Icons.cancel_outlined,
                    size: 14.sp,
                    color: verified ? Colors.green : theme.colorScheme.outline,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _date(DateTime? d) {
    if (d == null) return '—';
    final l = d.toLocal();
    return '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
  }
}
