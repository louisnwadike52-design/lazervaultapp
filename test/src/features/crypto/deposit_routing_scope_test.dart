import 'package:flutter_test/flutter_test.dart';
import 'package:lazervault/src/features/crypto/cubit/deposit_routing_state.dart';
import 'package:lazervault/src/generated/crypto.pb.dart'
    show DepositRoutingPolicy;

/// WHAT THE "EVERY COIN" CONTROL ACTUALLY COVERS.
///
/// The '*' card decides what happens to a coin the customer has not thought
/// about, and it was labelled "All coins" while the shipped policy
/// (asset_mode=selected, selected_assets=usdt,usdc — verified on prod) sells
/// only two. A customer setting it to "sell to my bank" was told their BTC
/// would be sold and it would not be.
///
/// These pin the sentence that says so, and the refusal to guess.
DepositRoutingState _withPolicy(String mode, List<String> selected) =>
    DepositRoutingState(
      policy: DepositRoutingPolicy()
        ..assetMode = mode
        ..selectedAssets.addAll(selected),
    );

void main() {
  test('a selected list is named, so the control cannot over-promise', () {
    final s = _withPolicy('selected', ['usdt', 'usdc']);
    expect(s.scopeSentence, contains('USDT'));
    expect(s.scopeSentence, contains('USDC'));
    expect(
        s.scopeSentence.toLowerCase(), contains('other coins stay as crypto'));
  });

  test('one selected coin reads as singular, not a dangling list', () {
    final s = _withPolicy('selected', ['usdt']);
    expect(s.scopeSentence, contains('USDT only'));
    expect(s.scopeSentence, isNot(contains(',')));
  });

  test('an EMPTY selected list says nothing will be sold', () {
    // The honest reading of "selected, with nothing selected": an operator
    // has disabled every coin. Saying "applies to  only" would be gibberish.
    final s = _withPolicy('selected', []);
    expect(s.scopeSentence.toLowerCase(), contains('no coins are set up'));
  });

  test('stablecoins is described in words, since only the server knows which',
      () {
    final s = _withPolicy('stablecoins', []);
    expect(s.scopeSentence.toLowerCase(), contains('stablecoins only'));
    // And it must NOT claim an empty coin list.
    expect(s.routableAssets, isEmpty);
  });

  test('all coins is stated plainly', () {
    expect(_withPolicy('all', []).scopeSentence.toLowerCase(),
        contains('every coin'));
  });

  test('an unrecognised mode makes NO claim at all', () {
    // A claim about which coins get sold is a claim about money. A build that
    // does not know the vocabulary must say nothing rather than guess.
    expect(_withPolicy('something_new', ['usdt']).scopeSentence, isEmpty);
  });

  test('coverage is permissive where it cannot be evaluated', () {
    // Claiming a coin is EXCLUDED when we cannot tell is the same
    // over-promise in reverse — it would tell a customer their instruction is
    // dead when the server would honour it.
    expect(_withPolicy('stablecoins', []).routableAssetsCover('usdt'), isTrue);
    expect(_withPolicy('all', []).routableAssetsCover('btc'), isTrue);
    // But an enumerable list is held to exactly.
    final sel = _withPolicy('selected', ['usdt', 'usdc']);
    expect(sel.routableAssetsCover('usdt'), isTrue);
    expect(sel.routableAssetsCover('BTC'), isFalse);
  });

  test('no policy yet claims nothing and excludes nobody', () {
    const s = DepositRoutingState();
    expect(s.scopeSentence, isEmpty);
    expect(s.routableAssetsCover('btc'), isTrue);
  });
}
