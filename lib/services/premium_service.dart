import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class PremiumService extends ChangeNotifier {
  static const String _premiumStatusKey = 'is_premium';
  static const String _purchaseIdKey = 'purchase_id';
  
  // Product ID untuk in-app purchase
  // TODO: Ganti dengan product ID yang dibuat di Google Play Console / App Store Connect
  static const String premiumProductId = 'premium_remove_ads'; // Android
  static const String premiumProductIdIOS = 'premium_remove_ads_ios'; // iOS
  
  bool _isPremium = false;
  bool get isPremium => _isPremium;
  
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  List<ProductDetails> _products = [];
  List<ProductDetails> get products => _products;
  
  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;
  
  bool _purchasePending = false;
  bool get purchasePending => _purchasePending;
  
  String? _queryProductError;
  String? get queryProductError => _queryProductError;

  PremiumService() {
    _loadPremiumStatus();
    _initializePurchase();
  }

  Future<void> _loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool(_premiumStatusKey) ?? false;
    notifyListeners();
  }

  Future<void> _initializePurchase() async {
    _isAvailable = await _inAppPurchase.isAvailable();
    
    if (_isAvailable) {
      // Listen untuk update purchase
      _inAppPurchase.purchaseStream.listen(
        _handlePurchaseUpdate,
        onDone: () {},
        onError: (error) {
          debugPrint('Purchase stream error: $error');
        },
      );
      
      // Load products
      await loadProducts();
      
      // Restore purchases
      await restorePurchases();
    }
    
    notifyListeners();
  }

  Future<void> loadProducts() async {
    if (!_isAvailable) return;

    final Set<String> productIds = {
      premiumProductId,
      if (defaultTargetPlatform == TargetPlatform.iOS) premiumProductIdIOS,
    };

    try {
      final ProductDetailsResponse response =
          await _inAppPurchase.queryProductDetails(productIds);
      
      if (response.notFoundIDs.isNotEmpty) {
        debugPrint('Product tidak ditemukan: ${response.notFoundIDs}');
      }
      
      _products = response.productDetails;
      _queryProductError = null;
    } catch (e) {
      _queryProductError = e.toString();
      debugPrint('Error loading products: $e');
    }
    
    notifyListeners();
  }

  Future<void> restorePurchases() async {
    if (!_isAvailable) return;

    try {
      await _inAppPurchase.restorePurchases();
    } catch (e) {
      debugPrint('Error restoring purchases: $e');
    }
  }

  Future<void> buyPremium() async {
    if (!_isAvailable || _products.isEmpty) {
      debugPrint('In-app purchase tidak tersedia atau produk tidak ditemukan');
      return;
    }

    final ProductDetails productDetails = _products.first;
    
    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: productDetails,
    );

    _purchasePending = true;
    notifyListeners();

    try {
      if (productDetails.id == premiumProductId || 
          productDetails.id == premiumProductIdIOS) {
        await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
      } else {
        await _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
      }
    } catch (e) {
      _purchasePending = false;
      notifyListeners();
      debugPrint('Error purchasing: $e');
      rethrow;
    }
  }

  Future<void> _handlePurchaseUpdate(
      List<PurchaseDetails> purchaseDetailsList) async {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        _purchasePending = true;
        notifyListeners();
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          _purchasePending = false;
          notifyListeners();
          debugPrint('Purchase error: ${purchaseDetails.error}');
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          // Verify purchase
          await _verifyPurchase(purchaseDetails);
        }
        
        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
        
        _purchasePending = false;
        notifyListeners();
      }
    }
  }

  Future<void> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // Verify purchase dengan product ID
    if (purchaseDetails.productID == premiumProductId ||
        purchaseDetails.productID == premiumProductIdIOS) {
      // Set premium status
      await _setPremiumStatus(true, purchaseDetails.purchaseID ?? '');
      debugPrint('Premium activated!');
    }
  }

  Future<void> _setPremiumStatus(bool isPremium, String purchaseId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumStatusKey, isPremium);
    await prefs.setString(_purchaseIdKey, purchaseId);
    
    _isPremium = isPremium;
    notifyListeners();
  }

  Future<void> checkPremiumStatus() async {
    await _loadPremiumStatus();
  }

  String? getPremiumProductPrice() {
    if (_products.isNotEmpty) {
      return _products.first.price;
    }
    return null;
  }
}

