/// THE ONE PLACE A CANONICAL EVENT BECOMES AN AD-PLATFORM EVENT — AND LOSES ITS
/// MONEY DETAIL ON THE WAY.
///
/// Lazervault moves money, so the rule is absolute: THAT an event happened, plus
/// campaign attribution, may go to Meta and GA4; the amount, balance, reference,
/// account number, counterparty, BVN or email may NOT. Meta and Google both
/// forbid financial PII, and it cuts against the platform's AML/SCUML posture.
///
/// This mapper is pure and has no SDK imports on purpose: it is the seam the
/// AppsFlyer and Firebase-Analytics fan-out calls, and it is unit-tested, so the
/// stripping rule is enforced by a passing test rather than by every caller
/// remembering it. See docs/MARKETING_ANALYTICS_ATTRIBUTION.md §3.
library;

/// A canonical app event reduced to what is safe to send outward.
///
/// [afName] / [ga4Name] are null when a canonical event has no outward mapping
/// (most do not — screen views and errors stay internal). [params] is already
/// stripped: only the allow-listed, non-financial keys below ever survive.
class MappedMarketingEvent {
  const MappedMarketingEvent({
    this.afName,
    this.ga4Name,
    this.metaStandardEvent,
    this.params = const {},
  });

  final String? afName;
  final String? ga4Name;
  final String? metaStandardEvent;
  final Map<String, Object> params;

  bool get isOutward => afName != null || ga4Name != null;

  static const none = MappedMarketingEvent();
}

/// The ONLY property keys permitted to leave the device. Anything else is
/// dropped — a new canonical property is invisible to the ad platforms until it
/// is deliberately added here, which is the safe default for a money app.
const Set<String> kMarketingSafeKeys = {
  'method', // google / apple / email — how they signed up or funded
  'tier', // kyc tier: t1 / t2 / t3
  'currency', // NGN / USD — the rail's currency, never an amount
  'flow', // which transfer flow
  'destination', // withdrawal destination KIND (bank / wallet), never a number
};

/// Keys that must NEVER appear outward, named explicitly so the guard test can
/// assert each one is stripped even if it is somehow allow-listed by mistake.
const Set<String> kMarketingForbiddenKeys = {
  'amount',
  'amount_kobo',
  'balance',
  'reference',
  'account_number',
  'account_name',
  'recipient',
  'counterparty',
  'bvn',
  'email',
  'phone',
  'user_id',
  'pin',
};

/// Maps a canonical event name + raw properties to the outward form.
///
/// Unknown or internal events return [MappedMarketingEvent.none] — the default
/// is "do not send", never "pass through".
MappedMarketingEvent mapMarketingEvent(
  String canonicalName,
  Map<String, dynamic> raw,
) {
  Map<String, Object> safe([Iterable<String> keys = kMarketingSafeKeys]) {
    final out = <String, Object>{};
    for (final k in keys) {
      final v = raw[k];
      if (v != null && !kMarketingForbiddenKeys.contains(k)) {
        out[k] = v is num || v is bool ? v : v.toString();
      }
    }
    return out;
  }

  // A settled money event is only interesting outward on SUCCESS: a failed
  // deposit is not a conversion. The caller passes the settlement status in the
  // canonical 'status' field; anything other than success maps to none.
  bool settledOk() {
    final s = (raw['status'] ?? '').toString().toLowerCase();
    return s == 'success' || s == 'settled' || s == 'completed';
  }

  switch (canonicalName) {
    case 'sign_up_completed':
      return MappedMarketingEvent(
        afName: 'af_complete_registration',
        ga4Name: 'sign_up',
        metaStandardEvent: 'CompleteRegistration',
        params: safe({'method'}),
      );
    case 'kyc_completed':
      return MappedMarketingEvent(
        afName: 'af_kyc_complete',
        ga4Name: 'kyc_complete',
        params: safe({'tier'}),
      );
    case 'deposit.screen_view':
      return MappedMarketingEvent(
        afName: 'af_deposit_view',
        ga4Name: 'deposit_view',
        params: safe({'currency'}),
      );
    case 'deposit.settled':
      if (!settledOk()) return MappedMarketingEvent.none;
      final first = raw['first'] == true;
      return MappedMarketingEvent(
        afName: first ? 'af_first_deposit' : 'af_deposit',
        ga4Name: first ? 'first_deposit' : 'deposit',
        // Meta Purchase only on first deposit, and with a FIXED nominal value —
        // never the customer's amount. Value is set by the fan-out from config.
        metaStandardEvent: first ? 'Purchase' : null,
        params: safe({'currency', 'method'}),
      );
    case 'send_funds.settled':
      if (!settledOk()) return MappedMarketingEvent.none;
      return MappedMarketingEvent(
        afName: 'af_transfer',
        ga4Name: 'transfer',
        params: safe({'flow'}),
      );
    case 'withdrawal.settled':
      if (!settledOk()) return MappedMarketingEvent.none;
      return MappedMarketingEvent(
        afName: 'af_withdrawal',
        ga4Name: 'withdrawal',
        params: safe({'destination'}),
      );
    default:
      return MappedMarketingEvent.none;
  }
}
