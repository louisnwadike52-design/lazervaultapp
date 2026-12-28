import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lazervault/core/widgets/app_bottom_sheet.dart';
import '../../../../core/grpc/crypto_grpc_client.dart';
import '../../../../generated/crypto.pb.dart' show SavedCryptoAddress;

const _card = Color(0xFF1F1F1F);
const _row = Color(0xFF161616);
const _border = Color(0xFF2D2D2D);
const _muted = Color(0xFF9CA3AF);
const _accent = Color(0xFF8B5CF6);
const _danger = Color(0xFFEF4444);

/// Opens the saved-address book for the crypto send flow and returns the
/// address the user picked, or null if they dismissed the sheet.
///
/// [currency] and [network] narrow the book to the destinations valid for the
/// coin and chain the user is sending on, so they never pick an address that
/// cannot route. The sheet also lets the user delete an entry; a deletion does
/// not return a selection.
Future<SavedCryptoAddress?> showSavedCryptoAddressPicker(
  BuildContext context, {
  required String currency,
  String network = '',
}) {
  return showAppBottomSheet<SavedCryptoAddress>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => _SavedAddressSheet(currency: currency, network: network),
  );
}

class _SavedAddressSheet extends StatefulWidget {
  const _SavedAddressSheet({required this.currency, required this.network});

  final String currency;
  final String network;

  @override
  State<_SavedAddressSheet> createState() => _SavedAddressSheetState();
}

class _SavedAddressSheetState extends State<_SavedAddressSheet> {
  CryptoGrpcClient get _client => GetIt.I<CryptoGrpcClient>();

  bool _loading = true;
  String? _error;
  List<SavedCryptoAddress> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _client.getSavedCryptoAddresses(
        currency: widget.currency,
        network: widget.network,
      );
      if (!mounted) return;
      setState(() {
        _items = res.addresses;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load your saved addresses. Please try again.';
        _loading = false;
      });
    }
  }

  Future<void> _delete(SavedCryptoAddress a) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: _card,
        title: Text('Remove address',
            style: GoogleFonts.inter(
                color: Colors.white, fontWeight: FontWeight.w700)),
        content: Text(
          'Remove "${a.label}" from your saved addresses? This does not affect '
          'any send you have already made.',
          style: GoogleFonts.inter(color: _muted, fontSize: 13.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dctx).pop(false),
            child: Text('Cancel', style: GoogleFonts.inter(color: _muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dctx).pop(true),
            child: Text('Remove', style: GoogleFonts.inter(color: _danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _client.deleteSavedCryptoAddress(a.id);
    } catch (_) {}
    await _load();
  }

  String _shorten(String addr) {
    if (addr.length <= 16) return addr;
    return '${addr.substring(0, 8)}...${addr.substring(addr.length - 6)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF3D3D3D),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Icon(Icons.bookmark_rounded, size: 18.sp, color: _accent),
              SizedBox(width: 8.w),
              Text(
                'Saved ${widget.currency.toUpperCase()} addresses',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Flexible(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 28.h),
        child: const Center(
            child: CircularProgressIndicator(
                strokeWidth: 2.4, color: _accent)),
      );
    }
    if (_error != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          children: [
            Text(_error!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: _muted, fontSize: 13.sp)),
            SizedBox(height: 12.h),
            TextButton(
                onPressed: _load,
                child: Text('Try again',
                    style: GoogleFonts.inter(color: _accent))),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          children: [
            Icon(Icons.bookmark_border_rounded, size: 34.sp, color: _muted),
            SizedBox(height: 10.h),
            Text(
              'No saved addresses yet',
              style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Text(
              'Turn on "Save this address" below the destination field to keep '
              'one here for next time.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  color: _muted, fontSize: 12.sp, height: 1.4),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      itemCount: _items.length,
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (_, i) => _tile(_items[i]),
    );
  }

  Widget _tile(SavedCryptoAddress a) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(a),
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: _row,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Text(
                        _shorten(a.address),
                        style: GoogleFonts.robotoMono(
                            color: _muted, fontSize: 11.sp),
                      ),
                      if (a.network.isNotEmpty) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            a.network.toUpperCase(),
                            style: GoogleFonts.inter(
                                color: const Color(0xFFC4B5FD),
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove',
              icon: Icon(Icons.delete_outline_rounded,
                  size: 20.sp, color: _muted),
              onPressed: () => _delete(a),
            ),
          ],
        ),
      ),
    );
  }
}
