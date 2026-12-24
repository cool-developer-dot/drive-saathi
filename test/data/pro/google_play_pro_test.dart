import 'dart:async';

import 'package:drive_saathi/data/pro/pro_service.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/platform/pro_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Google Play, as the plugin shows it.
class _Shop implements InAppPurchase {
  final stream = StreamController<List<PurchaseDetails>>.broadcast();
  final completed = <PurchaseDetails>[];
  bool available = true;
  bool hasProduct = true;

  /// What the Google account owns; null when Google never answers.
  List<PurchaseDetails>? owned = [];
  int bought = 0;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => stream.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(
        productDetails: [
          if (hasProduct)
            ProductDetails(
              id: ids.single,
              title: 'Pro',
              description: '',
              price: 'Rs 999.00',
              rawPrice: 999,
              currencyCode: 'PKR',
            ),
        ],
        notFoundIDs: const [],
      );

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    bought++;
    return true;
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    if (owned case final list?) stream.add(list);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async =>
      completed.add(purchase);

  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

PurchaseDetails _purchase(
  PurchaseStatus status, {
  String id = GooglePlayProStore.productId,
  int state = 0,
  bool confirmed = false,
}) => PurchaseDetails(
  productID: id,
  verificationData: PurchaseVerificationData(
    localVerificationData: '{"productId": "$id", "purchaseState": $state}',
    serverVerificationData: 'token',
    source: 'google_play',
  ),
  transactionDate: '0',
  status: status,
)..pendingCompletePurchase = !confirmed;

void main() {
  late _Shop shop;
  late GooglePlayProStore store;
  late List<ProEvent> events;

  setUp(() async {
    shop = _Shop();
    store = GooglePlayProStore(shop: shop);
    events = [];
    store.events.listen(events.add);
    // Google Play is only asked when the page opens or the app has started.
    expect(shop.stream.hasListener, isFalse);
    await store.price();
  });

  Future<void> arrive(List<PurchaseDetails> purchases) async {
    shop.stream.add(purchases);
    await pumpEventQueue();
  }

  test('the price is Google Play’s own text', () async {
    expect(await store.price(), 'Rs 999.00');
    shop.hasProduct = false;
    expect(await store.price(), isNull);
    shop.available = false;
    expect(await store.price(), isNull);
  });

  test(
    'bought: said once, and confirmed so the money is not returned',
    () async {
      expect(await store.buy(), isTrue);
      await arrive([_purchase(PurchaseStatus.purchased)]);
      expect(events, [ProEvent.bought]);
      expect(shop.completed, hasLength(1));
    },
  );

  test('a phone without Google Play cannot buy', () async {
    shop
      ..available = false
      ..hasProduct = false;
    final fresh = GooglePlayProStore(shop: shop);
    expect(await fresh.buy(), isFalse);
    expect(shop.bought, 0);
  });

  test('a cancelled or failed payment comes without a product', () async {
    await arrive([_purchase(PurchaseStatus.canceled, id: '')]);
    await arrive([_purchase(PurchaseStatus.error, id: '')]);
    expect(events, [ProEvent.cancelled, ProEvent.failed]);
    expect(shop.completed, isEmpty);
  });

  test('to be paid in cash: not Pro yet', () async {
    await arrive([_purchase(PurchaseStatus.pending, state: 4)]);
    expect(events, [ProEvent.pending]);
    expect(shop.completed, isEmpty);

    // Asked again before the cash is paid, the plugin says "restored".
    shop.owned = [_purchase(PurchaseStatus.restored, state: 4)];
    expect(await store.owns(), isFalse);
    expect(shop.completed, isEmpty);
  });

  test('owned, paid back, or another product', () async {
    shop.owned = [_purchase(PurchaseStatus.restored, confirmed: true)];
    expect(await store.owns(), isTrue);
    expect(shop.completed, isEmpty);
    // Bought just before the app was closed: confirmed now.
    shop.owned = [_purchase(PurchaseStatus.restored)];
    expect(await store.owns(), isTrue);
    expect(shop.completed, hasLength(1));

    shop.owned = [];
    expect(await store.owns(), isFalse);
    shop.owned = [_purchase(PurchaseStatus.restored, id: 'other')];
    expect(await store.owns(), isFalse);
    expect(events, isEmpty);
  });

  test('no answer is not the same as "not owned"', () async {
    shop.available = false;
    expect(await store.owns(), isNull);
  });

  test('a purchase that arrives while asking is not the answer', () async {
    shop.owned = null;
    final answer = store.owns();
    await pumpEventQueue();
    await arrive([_purchase(PurchaseStatus.canceled, id: '')]);
    await arrive([_purchase(PurchaseStatus.restored, confirmed: true)]);
    expect(await answer, isTrue);
  });

  group('remembered on the phone', () {
    late MemorySettingsStore settings;
    late TestProStore play;
    late ProService service;

    setUp(() {
      settings = MemorySettingsStore({ProService.settingKey: 'true'});
      play = TestProStore();
      service = ProService(store: play, settings: settings);
    });

    test('stays without an answer, ends when paid back', () async {
      play.owned = null;
      expect(await service.check(), isNull);
      expect(await service.stored(), isTrue);

      play.owned = false;
      expect(await service.check(), isFalse);
      expect(await service.stored(), isFalse);

      play.owned = true;
      expect(await service.check(), isTrue);
      expect(await service.stored(), isTrue);
    });
  });
}
