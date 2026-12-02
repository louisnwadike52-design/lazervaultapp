import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// THREE DEFECTS REPORTED FROM ONE SCREENSHOT OF THE DEPOSIT-ROUTING SHEET.
///
/// Source-text, because each is a property of HOW the widget tree is built
/// rather than of what it renders for one input: a widget test would need the
/// whole sheet's DI (OpenBankingCubit, AccountVerificationCubit, a session)
/// and would still not say why the sheet was full of blank space.
void main() {
  const dir = 'lib/src/features/crypto/presentation/widgets';
  const sheet = '$dir/deposit_destination_sheet.dart';
  const typed = '$dir/deposit_typed_account_sheet.dart';
  const typedBody = '$dir/deposit_typed_account_sheet_body.dart';

  String read(String path) {
    final f = File(path);
    expect(f.existsSync(), isTrue, reason: '$path is missing');
    // Comments stripped: these files explain the bugs at length and would
    // otherwise satisfy the assertions with their own prose.
    return f
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
  }

  group('the sheet is as tall as its content', () {
    test('the empty state does not expand to fill the sheet', () {
      // THE BUG, pinned where it was: _nothingYet() is the only Column that
      // sits DIRECTLY in the Flexible's vertical subtree, and it shipped with
      // no mainAxisSize — so it took the default max, expanded to the 90% cap
      // and produced a screen-height sheet of blank space with the only
      // action stranded at the bottom.
      //
      // Counting every Column in the file would be the wrong guard: the tile's
      // inner Column lives inside a Row, where the vertical axis is bounded by
      // its siblings and min changes nothing.
      final src = read(sheet);
      final start = src.indexOf('Widget _nothingYet(');
      expect(start, isNot(-1), reason: '_nothingYet is gone — re-pin this');
      final body = src.substring(start);
      final firstColumn = body.indexOf('Column(');
      expect(firstColumn, isNot(-1));
      final head = body.substring(firstColumn, firstColumn + 200);
      expect(head, contains('MainAxisSize.min'),
          reason: 'the empty state Column is back on the default max, which '
              'is what filled the sheet with blank space and pushed the only '
              'action to the very bottom of the screen');
    });

    test('the cap is still a maximum, not a fixed height', () {
      expect(read(sheet), contains('maxHeight'),
          reason: 'a sheet with two banks in it should still be short');
    });
  });

  group('every destination is a tile in one list', () {
    test('the add action is built by the shared tile, not a bare link', () {
      final src = read(sheet);
      expect(src, contains('Widget _addTile('),
          reason: 'the add action was a stray TextButton-style link pinned '
              'under the list, which is why it read as a footer rather than '
              'as one of the choices');
      // All three row kinds go through one builder, so a bank and the add
      // action cannot drift into looking like different kinds of thing.
      for (final t in ['_linkedTile(', '_typedTile(', '_addTile(']) {
        expect(src, contains(t), reason: '$t is gone');
      }
    });

    test('already-added accounts are offered, not just linked ones', () {
      expect(read(sheet), contains('knownTyped'),
          reason: 'an account added by number must appear next time instead '
              'of being retyped — the sheet listed only linked banks');
    });
  });

  group('adding a bank is account-number-first, like send funds', () {
    test('the bank picker is not opened before a number is entered', () {
      final src = read(typed);
      // The picker must be reachable only from _pickBank, the fallback — not
      // from the field order. The old sheet opened it first and asked for the
      // number second, which puts the question a person is least sure of
      // (which bank is this?) before the one they are reading off a screen.
      expect(src, contains('_bankFieldRevealed = false'),
          reason: 'the bank selector must start hidden, or this is the '
              'bank-first flow again under a new name');
      expect(src, contains('suggestBanks('),
          reason: 'the bank must be RESOLVED from the number, using the same '
              'cubit call add_recipient.dart uses, so the two cannot drift');
    });

    test('ten OR eleven digits count as complete', () {
      final src = read(typed);
      expect(src, contains('isCompleteDestinationAccount'),
          reason: 'the old sheet hardcoded length != 10, so an 11-digit '
              'OPay/PalmPay/Moniepoint wallet number could never be verified '
              'at all. Use the one shared rule.');
      expect(src.contains('length != 10'), isFalse,
          reason: 'the hardcoded NUBAN length is back');
      expect(read(typedBody), contains('LengthLimitingTextInputFormatter(11)'),
          reason: 'the field must accept the 11th digit it validates');
    });

    test('a Lazervault match is never offered as a bank payout', () {
      expect(read(typed), contains('!s.isLazervault'),
          reason: 'a Lazervault receiving number resolves on a bank enquiry, '
              'so paying it out would send money over NIBSS with a fee to '
              'land back in a wallet it never left — and keeping the naira in '
              'the wallet is already a first-class mode one tap away');
    });

    test('continue is gated on a resolved name', () {
      expect(read(typedBody), contains('AccountVerificationSuccess'),
          reason: 'the resolved name is the one human check between a '
              'mistyped digit and a standing instruction to pay a stranger');
    });
  });
}
