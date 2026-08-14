import 'package:in_app_purchase/in_app_purchase.dart';

/// Pro版（買い切り）の商品ID。App Store Connect / Google Play Console で
/// 同じ文字列の非消費型（Non-Consumable）商品として登録すること。
const proProductId = 'com.hikuzawa.garagenote.pro';

/// ストアとのやり取りだけを担当する薄いラッパー。
/// 状態管理は [ProPurchaseController]（Riverpod側）が持つ。
class ProPurchaseService {
  final InAppPurchase _iap = InAppPurchase.instance;

  Future<bool> isAvailable() => _iap.isAvailable();

  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  Future<ProductDetails?> queryProduct() async {
    final response = await _iap.queryProductDetails({proProductId});
    if (response.error != null) return null;
    if (response.productDetails.isEmpty) return null;
    return response.productDetails.first;
  }

  Future<void> buy(ProductDetails product) {
    final param = PurchaseParam(productDetails: product);
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() => _iap.restorePurchases();

  Future<void> completePurchase(PurchaseDetails purchase) =>
      _iap.completePurchase(purchase);
}
