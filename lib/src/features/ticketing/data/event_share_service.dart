import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Builds the shareable URL for a ticketed event.
///
/// Mirrors CrowdfundShareService exactly, including where the base URL comes
/// from: the `EVENT_SHARE_BASE_URL` env var, falling back to the crowdfund
/// one and then to the production host — so an operator repointing shares
/// does not have to remember that ticketing has its own variable.
///
/// WHY AN ORGANISER NEEDS THIS AT ALL. Publishing an event and then having no
/// way to send anyone to it makes the feature a list nobody finds. The link is
/// the distribution.
class EventShareService {
  static const String _defaultBase = 'https://lazervault.app';

  String get baseUrl {
    final raw = (dotenv.env['EVENT_SHARE_BASE_URL'] ??
            dotenv.env['CROWDFUND_SHARE_BASE_URL'])
        ?.trim();
    if (raw == null || raw.isEmpty) return _defaultBase;
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  /// The shareable URL for [eventId].
  ///
  /// `/tickets/`, NOT `/events/`.
  ///
  /// The website already owns `/events` and `/events/[slug]` for Lazervault's
  /// OWN marketing events — live sessions and workshops, served from its
  /// eventsDb and matched by public_id, slug or numeric id. Minting ticketed
  /// events at `/events/<uuid>` would have collided with that twice over:
  ///
  ///   * with no app installed, the share link lands on the marketing event
  ///     page, which looks the id up, finds nothing and 404s — on the one path
  ///     that is a ticketed event's whole acquisition route;
  ///   * and claiming `/events/` for the app would have REGRESSED the
  ///     website's own links: a marketing event shared to a device with the
  ///     app would be intercepted by the OS, handed to a parser with no such
  ///     event, and dropped on the dashboard.
  ///
  /// `/tickets/` is unclaimed on both sides. The in-app route stays
  /// `/events/:eventId` — the deep-link handler maps between them, exactly as
  /// it does for `/groups/<id>` → AppRoutes.groupAccount.
  String shareUrlFor(String eventId) => '$baseUrl/tickets/$eventId';

  /// The web-checkout URL for [idOrShareCode] — where a recipient WITHOUT the
  /// app buys the ticket and pays by bank transfer, no account needed.
  ///
  /// `/buy/`, NOT `/tickets/`. `/tickets/*` is claimed by the app's AppLinks /
  /// Universal-Links config, so the OS intercepts it and opens the app — the
  /// opposite of what "share to the web" means. `/buy/` is unclaimed, so a web
  /// share stays on the web. It accepts the event id OR the short share code,
  /// so a private event can be shared as its typeable code.
  String buyUrlFor(String idOrShareCode) => '$baseUrl/buy/$idOrShareCode';

  /// The message that travels with the APP (deep-link) share.
  ///
  /// Carries the price and the date because a bare URL in a group chat gets
  /// ignored — the recipient has to see what it is before they decide to tap.
  String messageFor({
    required String eventId,
    required String title,
    String? code,
    String? whenLabel,
    String? venue,
    String? priceLabel,
  }) =>
      _message(shareUrlFor(eventId),
          web: false,
          title: title,
          code: code,
          whenLabel: whenLabel,
          venue: venue,
          priceLabel: priceLabel);

  /// The message that travels with the WEB (buy-on-web) share.
  String webMessageFor({
    required String idOrShareCode,
    required String title,
    String? code,
    String? whenLabel,
    String? venue,
    String? priceLabel,
  }) =>
      _message(buyUrlFor(idOrShareCode),
          web: true,
          title: title,
          code: code,
          whenLabel: whenLabel,
          venue: venue,
          priceLabel: priceLabel);

  String _message(
    String url, {
    required String title,
    required bool web,
    String? code,
    String? whenLabel,
    String? venue,
    String? priceLabel,
  }) {
    final parts = <String>[title];
    if (whenLabel != null && whenLabel.isNotEmpty) parts.add(whenLabel);
    if (venue != null && venue.isNotEmpty) parts.add(venue);
    if (priceLabel != null && priceLabel.isNotEmpty) {
      parts.add('Tickets $priceLabel');
    }
    // The event code travels with the share, so a recipient can also find it by
    // typing the code if the link ever fails them.
    if (code != null && code.isNotEmpty) parts.add('Event code: $code');
    // And say plainly where the link goes, so the recipient knows what to expect
    // before they tap. Plain punctuation, no dashes.
    final cta = web
        ? 'Buy your ticket online, no app needed:'
        : 'Open it in the Lazervault app:';
    return '${parts.join('\n')}\n\n$cta\n$url';
  }
}
