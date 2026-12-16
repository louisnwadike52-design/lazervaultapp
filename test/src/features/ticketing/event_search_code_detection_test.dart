import 'package:flutter_test/flutter_test.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/events_screen.dart'
    show isShareCodeShaped;

/// The events search box tries a share-code lookup ONLY for a query shaped like
/// a real code (so a buyer can paste a code into the one box), then falls back
/// to an ordinary catalogue search. This pins the shape so an ordinary search
/// term is never diverted, and a genuine code always is.
///
/// The alphabet must stay in step with newEventShareCode in
/// ticket_visibility.go: 7 chars over "23456789ABCDEFGHJKMNPQRSTUVWXYZ"
/// (digits 2-9 and A-Z minus the ambiguous 0/1/I/L/O), matched case-insensitive.
void main() {
  group('isShareCodeShaped', () {
    test('a minted-shape code is detected, any case, with surrounding spaces',
        () {
      expect(isShareCodeShaped('ABCDEFG'), isTrue);
      expect(isShareCodeShaped('abcdefg'), isTrue); // server uppercases
      expect(isShareCodeShaped('  AB2C3DK  '), isTrue); // trimmed
      expect(isShareCodeShaped('2345678'), isTrue); // all digits in-alphabet
      expect(isShareCodeShaped('9ZYXWVU'), isTrue);
    });

    test('ordinary search terms are NOT treated as codes', () {
      // Too short / too long.
      expect(isShareCodeShaped('kompa'), isFalse);
      expect(isShareCodeShaped('Eventrybe'), isFalse);
      // Spaces inside a phrase.
      expect(isShareCodeShaped('Kompa Party'), isFalse);
      expect(isShareCodeShaped('City Gate'), isFalse);
      // Empty / blank.
      expect(isShareCodeShaped(''), isFalse);
      expect(isShareCodeShaped('   '), isFalse);
    });

    test('a 7-char word with an excluded letter is not a code', () {
      // The real host on the discover screen: 7 letters but O and I are not in
      // the alphabet, so it must read as a search term, not a code.
      expect(isShareCodeShaped('OBIFADA'), isFalse);
      // Each ambiguous character the mint omits disqualifies a 7-char string.
      expect(isShareCodeShaped('AAAAAA0'), isFalse); // 0
      expect(isShareCodeShaped('AAAAAA1'), isFalse); // 1
      expect(isShareCodeShaped('AAAAAAI'), isFalse); // I
      expect(isShareCodeShaped('AAAAAAL'), isFalse); // L
      expect(isShareCodeShaped('AAAAAAO'), isFalse); // O
    });

    test('non-alphanumeric or 7-length-but-symbol strings are rejected', () {
      expect(isShareCodeShaped('ABC-DEF'), isFalse);
      expect(isShareCodeShaped('ABCDEF!'), isFalse);
    });
  });
}
