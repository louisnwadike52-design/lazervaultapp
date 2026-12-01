import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart' hide Transition;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/core/shared_widgets/load_more_footer.dart';
import 'package:lazervault/core/utils/debouncer.dart';
import 'package:lazervault/src/features/transaction_history/presentation/cubit/transaction_history_cubit.dart';
import 'package:lazervault/src/features/transaction_history/presentation/cubit/transaction_history_state.dart';
import 'package:lazervault/src/features/transaction_history/presentation/widgets/transaction_card.dart';
import 'package:lazervault/src/features/transaction_history/presentation/widgets/transaction_details_sheet.dart';
import 'package:lazervault/src/features/transaction_history/presentation/widgets/transaction_filters.dart';
import 'package:lazervault/src/features/transaction_history/presentation/widgets/transaction_states.dart';
import 'package:lazervault/src/features/transaction_history/presentation/widgets/export_bottom_sheet.dart';
import 'package:lazervault/src/features/transaction_history/utils/transaction_export_helper.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/src/features/recipients/data/repositories/bank_repository.dart';

/// Revolut-style dashboard transaction history screen
class DashboardTransactionHistoryScreen extends StatefulWidget {
  const DashboardTransactionHistoryScreen({super.key});

  @override
  State<DashboardTransactionHistoryScreen> createState() =>
      _DashboardTransactionHistoryScreenState();
}

class _DashboardTransactionHistoryScreenState
    extends State<DashboardTransactionHistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer.search();

  TransactionFilters? _activeFilters;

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
    context.read<TransactionHistoryCubit>().loadAllTransactions();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchDebouncer.dispose();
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

  void _clearAllFilters() {
    setState(() => _activeFilters = null);
    _searchController.clear();
    context.read<TransactionHistoryCubit>().clearFilters();
  }

  void _onFiltersChanged(TransactionFilters updatedFilters) {
    setState(() =>
        _activeFilters = updatedFilters.hasFilters ? updatedFilters : null);
    // Merge with current search query
    final merged = _searchController.text.isNotEmpty
        ? updatedFilters.copyWith(searchQuery: _searchController.text)
        : updatedFilters;
    if (merged.hasFilters) {
      context.read<TransactionHistoryCubit>().applyFilters(merged);
    } else {
      context.read<TransactionHistoryCubit>().clearFilters();
    }
  }

  void _onTransactionTap(UnifiedTransaction transaction) {
    _showTransactionDetailDialog(transaction);
  }

  /// Delegates to the shared sheet. This used to BE the sheet, 322 lines of
  /// it, private to this screen — which is why chat and voice had no way to
  /// show transaction details without rebuilding them.
  void _showTransactionDetailDialog(UnifiedTransaction tx) {
    TransactionDetailsSheet.show(context, tx);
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
            TransactionSearchBar(
              controller: _searchController,
              onChanged: (query) {
                _searchDebouncer.run(() {
                  if (!mounted) return;
                  final merged = (_activeFilters ?? const TransactionFilters())
                      .copyWith(searchQuery: query.isNotEmpty ? query : null);
                  if (merged.hasFilters) {
                    context
                        .read<TransactionHistoryCubit>()
                        .applyFilters(merged);
                  } else {
                    context.read<TransactionHistoryCubit>().clearFilters();
                  }
                });
              },
              onClear: () {
                _searchController.clear();
                if (_activeFilters != null && _activeFilters!.hasFilters) {
                  // Keep other filters, just clear search
                  context
                      .read<TransactionHistoryCubit>()
                      .applyFilters(_activeFilters!);
                } else {
                  context.read<TransactionHistoryCubit>().clearFilters();
                }
              },
            ),
            SizedBox(height: 4.h),
            TransactionFilterBar(
              activeFilters: _activeFilters,
              onClearAll: _clearAllFilters,
              onFiltersChanged: _onFiltersChanged,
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
                      action: (_activeFilters != null ||
                              _searchController.text.isNotEmpty)
                          ? _buildClearFiltersButton()
                          : null,
                    );
                  } else if (state is TransactionHistoryError) {
                    return TransactionErrorState(
                      message: state.message,
                      onRetry: () => context
                          .read<TransactionHistoryCubit>()
                          .loadAllTransactions(),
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

  void _showExportSheet() {
    ExportBottomSheet.show(
      context,
      onExport: (startDate, endDate, format) async {
        final cubit = context.read<TransactionHistoryCubit>();
        final transactions = await cubit.fetchTransactionsForExport(
          startDate: startDate,
          endDate: endDate,
        );

        if (transactions.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No transactions found for the selected period',
                    style: TextStyle(fontSize: 13.sp)),
                backgroundColor: const Color(0xFFF59E0B),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }

        await TransactionExportHelper.exportAndShare(
          transactions: transactions,
          format: format,
          startDate: startDate,
          endDate: endDate,
        );
      },
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 8.h, 12.w, 4.h),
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
          SizedBox(width: 4.w),
          Expanded(
            child: Text(
              'Transactions',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Inter',
              ),
            ),
          ),
          IconButton(
            onPressed: _showExportSheet,
            icon: Icon(
              Icons.file_download_outlined,
              color: Colors.white,
              size: 22.sp,
            ),
            tooltip: 'Quick export (this view)',
          ),
          // Overflow menu — keeps the in-app "share what's loaded" flow
          // (above) AND surfaces the backend-rendered server statement
          // for the full canonical export.
          PopupMenuButton<String>(
            color: const Color(0xFF1F1F1F),
            iconColor: Colors.white,
            onSelected: (key) {
              if (key == 'export_server') {
                Get.toNamed(AppRoutes.statementExport);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem<String>(
                value: 'export_server',
                child: Row(
                  children: [
                    Icon(Icons.cloud_download_outlined,
                        color: const Color(0xFF3B82F6), size: 18.sp),
                    SizedBox(width: 10.w),
                    Text(
                      'Export… (official statement)',
                      style: TextStyle(color: Colors.white, fontSize: 13.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildList(
      List<UnifiedTransaction> transactions, bool hasMore, bool loadingMore) {
    if (transactions.isEmpty) {
      return const TransactionEmptyState();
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
              onTap: () => _onTransactionTap(tx),
            ),
          );
        },
      ),
    );
  }

  Widget _buildClearFiltersButton() {
    return GestureDetector(
      onTap: _clearAllFilters,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          'Clear Filters',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}
