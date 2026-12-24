import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../data/pro/pro_service.dart';

// The only file that touches Google Play's payments. Cards, prices and
// receipts are Google Play's business; the app only learns "bought" or not.

class GooglePlayProStore implements ProStore {
  GooglePlayProStore({InAppPurchase? shop}) : _given = shop;

  /// The product made in Play Console: a one-time product, see store/pro.md.
  static const productId = 'drivesaathi_pro';

  final InAppPurchase? _given;
  final _events = StreamController<ProEvent>.broadcast();
  ProductDetails? _product;

  /// The answer to [owns], which arrives like any other purchase.
  Completer<bool>? _asked;

  /// Connects to Google Play on first use, never with the app's start.
  late final InAppPurchase _shop = () {
    final shop = _given ?? InAppPurchase.instance;
    shop.purchaseStream.listen(
      _onPurchases,
      onError: (Object error) => _events.add(ProEvent.failed),
    );
    return shop;
  }();

  @override
  bool get isTest => false;

  @override
  Stream<ProEvent> get events => _events.stream;

  static const _patience = Duration(seconds: 10);

  /// False on a phone without Google Play.
  Future<bool> _isAvailable() => _shop.isAvailable().timeout(_patience);

  @override
  Future<String?> price() async {
    try {
      if (!await _isAvailable()) return null;
      final answer = await _shop
          .queryProductDetails({productId})
          .timeout(_patience);
      _product = answer.productDetails.firstOrNull;
      return _product?.price;
    } on Object catch (error) {
      debugPrint('DriveSaathi price: ${error.runtimeType}');
      return null;
    }
  }

  @override
  Future<bool> buy() async {
    try {
      if (_product == null) await price();
      final product = _product;
      if (product == null) return false;
      return await _shop.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } on Object catch (error) {
      debugPrint('DriveSaathi buy: ${error.runtimeType}');
      return false;
    }
  }

  @override
  Future<bool?> owns() async {
    final asked = _asked ??= Completer<bool>();
    try {
      if (!await _isAvailable()) return null;
      await _shop.restorePurchases().timeout(_patience);
      return await asked.future.timeout(_patience);
    } on Object catch (error) {
      debugPrint('DriveSaathi purchases: ${error.runtimeType}');
      return null;
    } finally {
      _asked = null;
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    var owned = false;
    // Only [owns] brings an empty list or restored purchases.
    final isAnswer = purchases.every(
      (p) => p.status == PurchaseStatus.restored,
    );
    for (final purchase in purchases) {
      // A cancelled or failed payment comes without a product.
      if (purchase.productID.isNotEmpty && purchase.productID != productId) {
        continue;
      }
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _events.add(ProEvent.pending);
        case PurchaseStatus.canceled:
          _events.add(ProEvent.cancelled);
        case PurchaseStatus.error:
          _events.add(ProEvent.failed);
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          if (purchase.productID.isEmpty ||
              isUnpaid(purchase.verificationData.localVerificationData)) {
            break;
          }
          owned = true;
          await _confirm(purchase);
          if (purchase.status == PurchaseStatus.purchased) {
            _events.add(ProEvent.bought);
          }
      }
    }
    if (isAnswer && !(_asked?.isCompleted ?? true)) _asked!.complete(owned);
  }

  /// Google gives the money back after three days without this. It is tried
  /// again with every start of the app.
  Future<void> _confirm(PurchaseDetails purchase) async {
    if (!purchase.pendingCompletePurchase) return;
    try {
      await _shop.completePurchase(purchase);
    } on Object catch (error) {
      debugPrint('DriveSaathi confirm purchase: ${error.runtimeType}');
    }
  }

  /// A purchase still to be paid, with cash for example. The plugin calls it
  /// "restored" like a paid one; only Google's own record tells them apart.
  @visibleForTesting
  static bool isUnpaid(String receipt) {
    try {
      return (jsonDecode(receipt) as Map<String, dynamic>)['purchaseState'] ==
          4;
    } on Object {
      return false;
    }
  }
}
