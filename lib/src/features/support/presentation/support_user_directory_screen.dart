import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/services/secure_storage_service.dart';
import 'package:lazervault/core/widgets/infinite_scroll_mixin.dart';

import '../data/support_desk_api.dart'; // DeskForbidden
import '../data/support_user_api.dart';
import '../data/support_user_models.dart';
import 'support_user_detail_sheet.dart';

/// THE AGENT USER DIRECTORY.
///
/// An agent working a ticket taps the customer's name and lands here: a debounced
/// search over name / username / email / phone, lazily paginated, and a tap opens
/// the PII-safe profile sheet. Arriving from a ticket it is pre-filled with the
/// customer's email ([initialQuery]) and, with [autoOpenSingle], opens that one
/// person's profile straight away — the in-app equivalent of the console's
/// "open user" deep link, which is where a locked-out (pre-auth) customer is
/// found by the address they wrote in.
class SupportUserDirectoryScreen extends StatefulWidget {
  const SupportUserDirectoryScreen({
    super.key,
    this.initialQuery = '',
    this.autoOpenSingle = false,
  });

  final String initialQuery;
  final bool autoOpenSingle;

  @override
  State<SupportUserDirectoryScreen> createState() =>
      _SupportUserDirectoryScreenState();
}

class _SupportUserDirectoryScreenState extends State<SupportUserDirectoryScreen>
    with InfiniteScrollMixin<SupportUserDirectoryScreen> {
  late final SupportUserApi _api =
      SupportUserApi(serviceLocator<SecureStorageService>());
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;

  List<SupportUser> _users = const [];
  bool _loading = true;
  String? _error;
  bool _autoOpened = false;

  @override
  void initState() {
    super.initState();
    attachInfiniteScroll();
    _search.text = widget.initialQuery;
    _loadFirst();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    detachInfiniteScroll();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    // A user typing their own name should not fire a request per keystroke.
    _debounce = Timer(const Duration(milliseconds: 350), _loadFirst);
  }

  Future<void> _loadFirst() async {
    resetPagination();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _api.search(_search.text, page: 1);
      if (!mounted) return;
      setState(() {
        _users = res.users;
        hasMore = res.hasMore;
        page = 1;
        _loading = false;
      });
      _maybeAutoOpen();
    } on DeskForbidden {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'You do not have access to the user directory.';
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
  Future<void> onLoadMore() => runLoadMore(() async {
        final next = page + 1;
        final res = await _api.search(_search.text, page: next);
        if (!mounted) return;
        setState(() {
          _users = [..._users, ...res.users];
          page = next;
          hasMore = res.hasMore;
        });
      });

  // When opened from a ticket pre-filled with the customer's email, and that
  // resolves to exactly one person, show their profile immediately — the agent
  // tapped a name meaning "show me this customer", not "let me search".
  void _maybeAutoOpen() {
    if (!widget.autoOpenSingle || _autoOpened || _users.length != 1) return;
    _autoOpened = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showSupportUserDetail(context, api: _api, user: _users.first);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Find a user')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 6.h),
            child: TextField(
              controller: _search,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _loadFirst(),
              decoration: InputDecoration(
                hintText: 'Name, email, or phone',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _search.clear();
                          _loadFirst();
                        },
                      ),
                isDense: true,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
            ),
          ),
          Expanded(child: _body(theme)),
        ],
      ),
    );
  }

  Widget _body(ThemeData theme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _centered(theme, _error!, isError: true);
    }
    if (_users.isEmpty) {
      return _centered(
          theme,
          _search.text.trim().isEmpty
              ? 'No users yet.'
              : 'No users match “${_search.text.trim()}”.');
    }
    return RefreshIndicator(
      onRefresh: _loadFirst,
      child: ListView.builder(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _users.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i >= _users.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: const Center(
                  child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))),
            );
          }
          return _userTile(theme, _users[i]);
        },
      ),
    );
  }

  Widget _userTile(ThemeData theme, SupportUser u) {
    final initials = u.fullName.trim().isEmpty
        ? '?'
        : u.fullName
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
            .join();
    final subtitle =
        [u.email, u.phone].where((s) => s.trim().isNotEmpty).join(' · ');
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Text(initials,
            style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onPrimaryContainer)),
      ),
      title: Text(u.fullName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: subtitle.isEmpty
          ? null
          : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showSupportUserDetail(context, api: _api, user: u),
    );
  }

  Widget _centered(ThemeData theme, String msg, {bool isError = false}) {
    // Scrollable so pull-to-refresh still works on an empty/error state.
    return LayoutBuilder(
      builder: (_, c) => RefreshIndicator(
        onRefresh: _loadFirst,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: c.maxHeight * 0.35),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: Text(
                  msg,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                      color: isError
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
