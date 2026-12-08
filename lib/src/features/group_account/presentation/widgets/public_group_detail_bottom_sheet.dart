import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/group_entities.dart';
import '../cubit/group_account_cubit.dart';
import '../cubit/group_account_state.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

class PublicGroupDetailBottomSheet extends StatefulWidget {
  final String groupId;

  const PublicGroupDetailBottomSheet({
    super.key,
    required this.groupId,
  });

  /// Show the bottom sheet for a public group detail.
  static void show(BuildContext context, String groupId) {
    final cubit = context.read<GroupAccountCubit>();
    showAppBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider.value(
        value: cubit,
        child: PublicGroupDetailBottomSheet(groupId: groupId),
      ),
    );
  }

  @override
  State<PublicGroupDetailBottomSheet> createState() =>
      _PublicGroupDetailBottomSheetState();
}

class _PublicGroupDetailBottomSheetState
    extends State<PublicGroupDetailBottomSheet> {
  bool _isJoining = false;
  bool _hasJoined = false;

  /// Set when the tap filed a REQUEST rather than joining outright. Kept apart
  /// from [_hasJoined] because the two produce different buttons: one says the
  /// user is in, the other that somebody has to decide.
  bool _hasPendingRequest = false;

  // Watchdog so a tap can never leave the button spinning forever — a dropped
  // RPC, or a cubit state this sheet does not listen for, used to strand
  // _isJoining=true with no feedback, which reads as "the button does nothing".
  Timer? _joinTimeout;

  @override
  void dispose() {
    _joinTimeout?.cancel();
    super.dispose();
  }

  void _startJoin() {
    if (_isJoining) return;
    setState(() => _isJoining = true);
    _joinTimeout?.cancel();
    _joinTimeout = Timer(const Duration(seconds: 25), () {
      if (!mounted || !_isJoining) return;
      setState(() => _isJoining = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'That took too long. Check your connection and try again.'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        ),
      );
    });
    context.read<GroupAccountCubit>().joinPublicGroupById(widget.groupId);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupAccountCubit>().loadPublicGroupDetail(widget.groupId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      child: BlocConsumer<GroupAccountCubit, GroupAccountState>(
        // Only react to states this sheet cares about. Filtering here keeps
        // the sheet inert when the leaderboard (sharing the same cubit)
        // emits unrelated states for its own list — and vice versa.
        listenWhen: (previous, current) =>
            current is JoinPublicGroupSuccess ||
            (_isJoining &&
                (current is GroupAccountError ||
                    current is GroupAccountUnauthenticated)),
        listener: (context, state) {
          if (state is JoinPublicGroupSuccess) {
            _joinTimeout?.cancel();
            // A successful call is not always membership. On an
            // approval-gated group it means the request was filed, and
            // recording that as "joined" would tell someone they are inside a
            // group they cannot yet see. requiresApproval is exact rather than
            // a guess: the server joins outright only when it is false.
            final queued = state.group.requiresApproval;
            setState(() {
              _isJoining = false;
              _hasJoined = !queued;
              _hasPendingRequest = queued;
            });
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            );
          } else if (state is GroupAccountError && _isJoining) {
            _joinTimeout?.cancel();
            setState(() => _isJoining = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            );
          } else if (state is GroupAccountUnauthenticated && _isJoining) {
            // A restored-but-unauthenticated session reaches here instead of a
            // join result; without this branch the spinner stuck forever.
            _joinTimeout?.cancel();
            setState(() => _isJoining = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Please sign in again to join this group.'),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            );
          }
        },
        // Rebuild ONLY for this sheet's own detail-load lifecycle. The
        // leaderboard list shares the cubit and emits PublicGroupsLoaded /
        // GroupAccountLoading on its own refreshes — we ignore those here
        // so the sheet doesn't flicker when the list does background work.
        buildWhen: (previous, current) =>
            current is PublicGroupDetailLoading ||
            current is PublicGroupDetailLoaded ||
            current is PublicGroupDetailError,
        builder: (context, state) {
          if (state is PublicGroupDetailLoaded) {
            return _buildContent(state.detail);
          }

          if (state is PublicGroupDetailError) {
            return SizedBox(
              height: 300.h,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 40.sp,
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Failed to load group details',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextButton(
                      onPressed: () {
                        context
                            .read<GroupAccountCubit>()
                            .loadPublicGroupDetail(widget.groupId);
                      },
                      child: Text(
                        'Try Again',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF3B82F6),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Either PublicGroupDetailLoading or initial.
          //
          // size: 300 painted the app logo at 300pt — a full-width badge that
          // covered the sheet and the button behind it, reading as a broken
          // screen rather than as loading. The loader is a SPINNER; it wants
          // spinner proportions, with the height coming from padding so the
          // sheet does not snap open and collapse.
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 56.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LazerVaultLoader.medium(),
                SizedBox(height: 14.h),
                Text(
                  'Loading group…',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(PublicGroupDetail detail) {
    final group = detail.group;
    final stats = detail.statistics;
    final activeContributions =
        stats?['active_contributions']?.toString() ?? '0';
    final totalCollected = stats?['total_collected']?.toString() ??
        group.totalRaised.toStringAsFixed(2);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Drag handle
        Container(
          margin: EdgeInsets.only(top: 12.h),
          width: 40.w,
          height: 4.h,
          decoration: BoxDecoration(
            color: const Color(0xFF9CA3AF).withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(height: 16.h),

        // Scrollable content
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Group header
                Row(
                  children: [
                    Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF3B82F6),
                            const Color(0xFF3B82F6).withValues(alpha: 0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Center(
                        child: Text(
                          group.name.isNotEmpty
                              ? group.name[0].toUpperCase()
                              : 'G',
                          style: GoogleFonts.inter(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.name,
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h),
                          if (group.visibility == GroupVisibility.public)
                            Row(
                              children: [
                                Icon(
                                  Icons.public,
                                  color: const Color(0xFF10B981),
                                  size: 14.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'Public Group',
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF10B981),
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16.h),

                // Description
                Text(
                  group.description,
                  style: GoogleFonts.inter(
                    color: const Color(0xFF9CA3AF),
                    fontSize: 14.sp,
                    height: 1.5,
                  ),
                ),

                SizedBox(height: 20.h),

                // Stats row
                Row(
                  children: [
                    _buildStatCard(
                      icon: Icons.people_outline,
                      label: 'Members',
                      value: '${group.memberCount}',
                    ),
                    SizedBox(width: 10.w),
                    _buildStatCard(
                      icon: Icons.trending_up,
                      label: 'Active',
                      value: activeContributions,
                    ),
                    SizedBox(width: 10.w),
                    _buildStatCard(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Collected',
                      value: '${CurrencySymbols.currentSymbol}$totalCollected',
                    ),
                  ],
                ),

                SizedBox(height: 20.h),

                // Top contributors
                if (detail.topContributors.isNotEmpty) ...[
                  Text(
                    'Top Contributors',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  ...detail.topContributors.take(5).map(
                        (contributor) => _buildContributorRow(contributor),
                      ),
                  SizedBox(height: 12.h),
                ],

                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),

        // Join button
        _buildJoinButton(detail),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0A),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: const Color(0xFF3B82F6),
              size: 20.sp,
            ),
            SizedBox(height: 6.h),
            Text(
              value,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: GoogleFonts.inter(
                color: const Color(0xFF9CA3AF),
                fontSize: 11.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContributorRow(PublicGroupContributor contributor) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 18.r,
            backgroundColor: const Color(0xFF2D2D2D),
            backgroundImage: contributor.profileImage != null
                ? NetworkImage(contributor.profileImage!)
                : null,
            child: contributor.profileImage == null
                ? Text(
                    contributor.displayName.isNotEmpty
                        ? contributor.displayName[0].toUpperCase()
                        : '?',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),
          SizedBox(width: 10.w),
          // Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contributor.displayName,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${contributor.contributionCount} contribution${contributor.contributionCount == 1 ? '' : 's'}',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF9CA3AF),
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
          // Amount
          Text(
            '${CurrencySymbols.formatAmount(contributor.totalContributed)}',
            style: GoogleFonts.inter(
              color: const Color(0xFF10B981),
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinButton(PublicGroupDetail detail) {
    final isMember = detail.isMember || detail.group.isMember || _hasJoined;
    // Waiting on a decision is its own state. The server's answer covers a
    // request filed on an earlier run or another device; the local flag covers
    // the one filed seconds ago, before any refetch. Either way the button
    // must not invite a second request — the server would return the same row,
    // and a button that appears to do nothing reads as broken.
    final isPending =
        !isMember && (detail.group.hasPendingJoinRequest || _hasPendingRequest);
    final isDisabled = isMember || isPending || _isJoining;

    final String label;
    if (isMember) {
      label = 'Already a Member';
    } else if (isPending) {
      label = 'Awaiting admin approval';
    } else if (detail.group.requiresApproval) {
      // Say so before the tap, so joining a queue is never a surprise.
      label = 'Request to Join';
    } else {
      label = 'Join Group';
    }

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF2D2D2D),
            width: 1,
          ),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48.h,
        child: ElevatedButton(
          onPressed: isDisabled ? null : _startJoin,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isDisabled ? const Color(0xFF2D2D2D) : const Color(0xFF3B82F6),
            disabledBackgroundColor: const Color(0xFF2D2D2D),
            foregroundColor: Colors.white,
            disabledForegroundColor: const Color(0xFF9CA3AF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            elevation: 0,
          ),
          child: _isJoining
              ? LazerVaultLoader.small()
              : Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
