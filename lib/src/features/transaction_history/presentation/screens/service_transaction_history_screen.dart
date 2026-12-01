import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart' hide Transition;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/core/shared_widgets/load_more_footer.dart';
import 'package:lazervault/src/features/transaction_history/presentation/cubit/transaction_history_cubit.dart';
import 'package:lazervault/src/features/transaction_history/presentation/cubit/transaction_history_state.dart';
import 'package:lazervault/src/features/transaction_history/presentation/widgets/transaction_card.dart';
import 'package:lazervault/src/features/transaction_history/utils/transaction_receipt_router.dart';
import 'package:lazervault/src/features/transaction_history/presentation/widgets/transaction_filters.dart';
import 'package:lazervault/src/features/transaction_history/presentation/widgets/transaction_states.dart';
import 'package:lazervault/src/features/statements/presentation/widgets/statement_export_host.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/src/features/recipients/data/repositories/bank_repository.dart';

/// Revolut-style service-specific transaction history
class ServiceTransactionHistoryScreen extends StatefulWidget {
  final TransactionServiceType serviceType;

  const ServiceTransactionHistoryScreen({
    super.key,
    required this.serviceType,
  });

  @override
  State<ServiceTransactionHistoryScreen> createState() =>
      _ServiceTransactionHistoryScreenState();
}

class _ServiceTransactionHistoryScreenState
    extends State<ServiceTransactionHistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  UnifiedTransactionStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    // WITHOUT THIS, ONLY THE 38 BUNDLED BANKS GET A LOGO HERE.
    //
    // A bank transfer's row asks BankLogoLookup for the recipient bank's
    // logo, and that index is filled by the BANK LIST — which only loads when
    // somebody opens a bank picker. Reaching history without having started a
    // transfer this session left the index empty, so the ~280 URL-backed
    // banks all fell through to initials while the handful with a bundled
    // asset (Zenith among them) rendered properly. That is exactly how it was
    // reported: one row with a real mark, the next with two letters.
    //
    // warmUp serves the cache and never blocks the screen; the lookup's
    // revision notifier repaints the logos when it lands.
    serviceLocator<BankRepository>().warmUp('NG');
    context
        .read<TransactionHistoryCubit>()
        .loadServiceTransactions(widget.serviceType);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final cubit = context.read<TransactionHistoryCubit>();
      final state = cubit.state;
      // Loaded is the ONLY state this can fire in, and keeping it that way is
      // the whole reason appending no longer emits a loading state: it used to
      // swap the list for a skeleton, which took the state out of Loaded and
      // left nothing able to request page three.
      if (state is TransactionHistoryLoaded &&
          state.hasMore &&
          !state.isLoadingMore) {
        cubit.loadMoreTransactions();
      }
    }
  }

  void _onStatusChanged(UnifiedTransactionStatus? status) {
    setState(() => _selectedStatus = status);

    if (status == null) {
      context
          .read<TransactionHistoryCubit>()
          .loadServiceTransactions(widget.serviceType);
    } else {
      final filters = TransactionFilters(statuses: [status]);
      context
          .read<TransactionHistoryCubit>()
          .loadServiceTransactions(widget.serviceType, filters: filters);
    }
  }

  void _onTransactionTap(UnifiedTransaction transaction) {
    TransactionReceiptRouter.navigateToReceipt(transaction);
  }

  Map<DateTime, List<UnifiedTransaction>> _groupByDate(
      List<UnifiedTransaction> transactions) {
    final grouped = <DateTime, List<UnifiedTransaction>>{};
    for (var tx in transactions) {
      final date =
          DateTime(tx.createdAt.year, tx.createdAt.month, tx.createdAt.day);
      (grouped[date] ??= []).add(tx);
    }
    return Map.fromEntries(
      grouped.entries.toList()..sort((a, b) => b.key.compareTo(a.key)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            SizedBox(height: 8.h),
            StatusFilterRow(
              selectedStatus: _selectedStatus,
              onChanged: _onStatusChanged,
            ),
            SizedBox(height: 8.h),
            Expanded(
              child:
                  BlocBuilder<TransactionHistoryCubit, TransactionHistoryState>(
                builder: (context, state) {
                  if (state is TransactionHistoryLoading) {
                    return const TransactionInitialLoading();
                  } else if (state is TransactionHistoryLoaded) {
                    return _buildList(
                        state.transactions, state.hasMore, state.isLoadingMore);
                  } else if (state is TransactionHistoryEmpty) {
                    return TransactionEmptyState(
                      message: state.message,
                      icon: widget.serviceType.icon,
                    );
                  } else if (state is TransactionHistoryError) {
                    return TransactionErrorState(
                      message: state.message,
                      onRetry: () => context
                          .read<TransactionHistoryCubit>()
                          .loadServiceTransactions(widget.serviceType),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 8.h, 20.w, 4.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 22.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: widget.serviceType.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.serviceType.icon,
              color: widget.serviceType.color,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              widget.serviceType.displayName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Inter',
              ),
            ),
          ),
          // Official statement, the same export panel as everywhere else.
          // This screen had no export at all, so a user looking at one
          // service's history had to go back to the dashboard (or into
          // settings) to get a document covering it.
          IconButton(
            onPressed: () => showStatementExportSheet(context),
            icon: Icon(
              Icons.cloud_download_outlined,
              color: Colors.white,
              size: 20.sp,
            ),
            tooltip: 'Export official statement',
          ),
        ],
      ),
    );
  }

  Widget _buildList(
      List<UnifiedTransaction> transactions, bool hasMore, bool loadingMore) {
    if (transactions.isEmpty) {
      return TransactionEmptyState(
        message: 'No ${widget.serviceType.displayName} transactions',
        icon: widget.serviceType.icon,
      );
    }

    final grouped = _groupByDate(transactions);

    return RefreshIndicator(
      onRefresh: () =>
          context.read<TransactionHistoryCubit>().refreshTransactions(),
      backgroundColor: const Color(0xFF1F1F1F),
      color: const Color(0xFF581CD9),
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: grouped.length + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= grouped.length) {
            final cubit = context.read<TransactionHistoryCubit>();
            return LoadMoreFooter(
              loading: loadingMore,
              error: cubit.lastLoadMoreError,
              onLoadMore: cubit.loadMoreTransactions,
            );
          }

          final date = grouped.keys.elementAt(index);
          final dateTxns = grouped[date]!;

          return TransactionGroup(
            date: date,
            transactions: dateTxns,
            transactionBuilder: (tx) => TransactionCard(
              transaction: tx,
              showServiceIcon: false,
              onTap: () => _onTransactionTap(tx),
            ),
          );
        },
      ),
    );
  }
}
