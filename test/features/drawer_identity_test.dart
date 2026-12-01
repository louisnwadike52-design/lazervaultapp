import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// THE DRAWER SHOWS WHO YOU ARE, INCLUDING THE NAME PEOPLE CAN ACTUALLY USE.
///
/// It carried a full name and an email. Neither is addressable: nobody can
/// pay "Nnaemeka Ezeke", and the email is not what the profile code encodes
/// or what the send-money field accepts. The USERNAME is the handle, and it
/// was the one identity missing from the one place the customer looks for
/// their own.
///
/// The profile code lost its instructions at the same time. It had "Your
/// profile code" over "Tap to show full screen" plus a fullscreen glyph —
/// three explanations of a QR square sitting directly under the customer's
/// own photo. What replaced them is the only thing the code cannot say about
/// itself: whose it is.
///
/// The GLYPH came back afterwards, by request: a 20px icon at the row's right
/// edge is not a caption, and with nothing at all the card reads as a label
/// rather than something that opens. The two prose lines are still gone.
///
/// The "View Profile" pill is also gone from the header — it opened MyAccount,
/// which is where the "My Account" row in the menu below goes, so the header's
/// last 40 pixels duplicated a menu item.
void main() {
  String code(String path) => File(path)
      .readAsStringSync()
      .split('\n')
      .where((l) =>
          !l.trimLeft().startsWith('//') && !l.trimLeft().startsWith('///'))
      .join('\n');

  final drawer = code('lib/src/features/widgets/themed_drawer.dart');
  final qr = code(
      'lib/src/features/profile/presentation/widgets/profile_qr_block.dart');

  group('the header', () {
    // THE HANDLE IS STILL SHOWN — ONCE, BESIDE THE CODE.
    //
    // It used to sit under the name AND beside the profile code, which is
    // two copies of the same six characters in one 80-pixel column and reads
    // as a rendering fault. The copy next to the code is the one that
    // survived, because it labels the thing being scanned.
    //
    // The original intent of these tests is unchanged and still enforced
    // below: the addressable identity is present, and it never renders as a
    // bare "@". Only its location moved.
    test('does not print the handle a second time under the name', () {
      expect(drawer.contains("'@\$userHandle'"), isFalse,
          reason: 'the header is duplicating the handle that already sits '
              'beside the profile code');
    });

    test('still passes the handle to the block that shows it', () {
      expect(drawer, contains('userHandle'));
      expect(drawer, contains('username: userHandle'),
          reason: 'the TRIMMED handle, not the raw column — a stray space '
              'rendered as "@ name" in the one place it is now shown');
    });

    test('does not overflow on a long name or email', () {
      // A drawer is ~70% of the screen; identity lines in it are the easiest
      // place in the app to produce a yellow overflow stripe. The handle's
      // own clipping is asserted on the QR block below, where it now lives.
      final headerFields = RegExp(r'maxLines: 1').allMatches(drawer).length;
      expect(headerFields, greaterThanOrEqualTo(2),
          reason: 'name and email must each be single-line clipped');
      expect(drawer, contains('TextOverflow.ellipsis'));
    });
  });

  group('the profile code', () {
    test('carries no instructions, but does carry an affordance', () {
      // THE CAPTIONS STAY BANNED. Both of these described the interaction
      // rather than the thing, and together they were the loudest text in the
      // drawer header.
      expect(qr.contains('Tap to show full screen'), isFalse,
          reason: 'it described the interaction, not the thing, and was the '
              'loudest text in the header');
      expect(qr.contains("'Your profile code'"), isFalse);

      // THE GLYPH IS NOW REQUIRED, which inverts what this guard said. The
      // original line banned it on the same reasoning as the captions. That
      // reasoning was right about two lines of prose and wrong about a 20px
      // icon: with no affordance at all the card reads as a label, and the one
      // thing a customer needs to know is that a counter-scannable version
      // exists. Requested explicitly after the captions came out, so the
      // decision is inverted here with the reason recorded rather than the
      // assertion deleted.
      expect(qr, contains('Icons.fullscreen_rounded'),
          reason: 'without an affordance the QR card reads as a label, and '
              'the full-screen version is what a scanner can actually read');
    });

    test('shows whose code it is', () {
      expect(qr, contains("'@\$username'"));
    });

    test('still opens full screen on tap', () {
      // The affordance is removed, not the behaviour.
      expect(qr, contains('_FullScreenQrRoute('));
      expect(qr, contains('kProfileQrHeroTag'),
          reason: 'both ends share the Hero tag or the transition cuts');
    });
  });

  test('the header does not duplicate the My Account menu row', () {
    // The "View Profile" pill navigated to MyAccount, and so does the
    // "My Account" row in the menu a few pixels below it in the same panel.
    // Two controls, one destination, and the pill was the more prominent.
    expect(drawer.contains("'View Profile'"), isFalse,
        reason: 'it duplicated the My Account menu row below it');
    expect(drawer, contains('MyAccount()'),
        reason: 'the menu row that replaces it must still be there — removing '
            'the pill must not remove the only route to the account screen');
  });

  test('tapping your own name on the dashboard opens the drawer', () {
    // "Hi <first name> 👋" in the services card is the only place on the
    // dashboard that names the customer, and a name is what people reach for
    // to get to their own account. The avatar in the top bar already opens the
    // drawer but is a 28px circle in the corner.
    final services = code('lib/src/features/widgets/app_services_builder.dart');
    expect(services, contains('_headerIsPersonal'),
        reason: 'only the personal greeting may open the drawer — an '
            'account-type title like "Business Services" labels the grid');
    expect(services, contains('openDrawer()'));
    // Scaffold.of THROWS where there is no Scaffold; this grid also builds
    // inside the all-services sheet. maybeOf + hasDrawer is what keeps a
    // convenience tap from crashing the dashboard's biggest card.
    expect(services, contains('Scaffold.maybeOf(context)'),
        reason: 'Scaffold.of would throw where this grid has no drawer above '
            'it, crashing the card to serve a convenience tap');
    expect(services, contains('hasDrawer'));
  });

  test('no hairline seams in the header', () {
    // A translucent pill with a 1px white outline, inside a frosted panel,
    // on a brand curve: three edges in the same few pixels.
    expect(
        drawer.contains('color: Colors.white.withValues(alpha: 0.3),\n'
            '                                ),'),
        isFalse);
    expect(qr.contains('border: Border.all(color: Colors.white'), isFalse);
  });
}
