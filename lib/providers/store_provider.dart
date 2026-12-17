import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/store_models.dart';
import '../services/notification_service.dart';

class StoreProvider extends ChangeNotifier {
  static const String defaultFirebaseUrl = 'https://techno-e-default-rtdb.firebaseio.com';

  String firebaseDbUrl = defaultFirebaseUrl;
  List<String> categories = [
    'إنفرترات',
    'بطاريات',
    'لمبات إنارة',
    'وصلات وكابلات',
    'قواطع وحماية',
    'صيانة وتجهيز'
  ];
  List<ProductModel> products = [];
  List<String> ps4SubCategories = [
    'صيانة أجهزة PS4',
    'تثبيت ألعاب',
    'تعديلات',
    'يدّات أصلية وكوبي',
    'تنظيف',
    'قطع تبديل'
  ];
  List<Ps4ItemModel> ps4Items = [];
  List<DeliveryZone> deliveryZones = [
    DeliveryZone(id: 'z_damascus', name: 'توصيل داخل دمشق', fee: 35000),
    DeliveryZone(id: 'z_gov', name: 'شحن للمحافظات بولمان', fee: 90000),
  ];

  String shopPhone = '963992668807';
  String shamCashAccount = '0992668807';
  String adminPin = '7788';
  double usdRate = 15000;

  List<CartItem> cart = [];
  List<String> wishlist = [];
  List<OrderRecord> orderHistory = [];

  String userName = '';
  String userEmail = '';
  String userPhone = '';
  String userAddress = '';

  bool isDarkTheme = true;
  bool soundEnabled = true;
  bool isAdminLoggedIn = false;
  bool isSyncing = false;
  String syncStatusText = 'دمشق - المزة • الأسعار بالليرة السورية';

  // لتتبع المنتجات والعروض التي تم إرسال إشعار بها مسبقاً
  List<String> _knownProductIds = [];
  List<String> _knownOfferIds = [];

  Timer? _offerTimer;

  StoreProvider() {
    _init();
  }

  Future<void> _init() async {
    await _loadFromLocal();
    expireOffersIfNeeded(syncToCloud: false);
    notifyListeners();
    await pullFromCloud();
    _offerTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (expireOffersIfNeeded(syncToCloud: true)) {
        notifyListeners();
      } else if (products.any((p) => p.isOfferActive && p.offerEndsAt != null)) {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _offerTimer?.cancel();
    super.dispose();
  }

  String formatSYP(double amount) {
    final formatter = NumberFormat('#,##0.##', 'en_US');
    return '${formatter.format(amount)} ل.س';
  }

  void playFeedbackSound() {
    if (!soundEnabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  void toggleTheme() {
    isDarkTheme = !isDarkTheme;
    _saveLocal();
    notifyListeners();
  }

  void setTheme(bool dark) {
    isDarkTheme = dark;
    _saveLocal();
    notifyListeners();
  }

  void toggleSound(bool enabled) {
    soundEnabled = enabled;
    if (enabled) playFeedbackSound();
    _saveLocal();
    notifyListeners();
  }

  bool loginAdmin(String pin) {
    if (pin.trim() == adminPin) {
      isAdminLoggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logoutAdmin() {
    isAdminLoggedIn = false;
    notifyListeners();
  }

  void _checkAndNotifyNewItems(List<ProductModel> fetchedProducts) {
    // في أول تشغيل للمستخدم نحفظ القائمة الحالية بدون إزعاجه بإشعارات قديمة
    if (_knownProductIds.isEmpty) {
      _knownProductIds = fetchedProducts.map((e) => e.id).toList();
      _knownOfferIds = fetchedProducts
          .where((e) => e.isOfferActive)
          .map((e) => e.id)
          .toList();
      return;
    }

    for (final p in fetchedProducts) {
      if (!_knownProductIds.contains(p.id)) {
        _knownProductIds.add(p.id);
        NotificationService.show(
          title: 'منتج جديد في Techno E',
          body: '${p.name} — بسعر ${formatSYP(p.priceSYP)}',
        );
      } else if (p.isOfferActive && !_knownOfferIds.contains(p.id)) {
        _knownOfferIds.add(p.id);
        NotificationService.show(
          title: 'عرض خاص جديد! 🔥',
          body: '${p.name} — الآن بسعر ${formatSYP(p.priceSYP)}',
        );
      }
    }
    _knownOfferIds = fetchedProducts
        .where((e) => e.isOfferActive)
        .map((e) => e.id)
        .toList();
  }

  Future<void> pullFromCloud() async {
    final cleanUrl = firebaseDbUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleanUrl.isEmpty) return;
    isSyncing = true;
    notifyListeners();
    try {
      final res = await http.get(Uri.parse('$cleanUrl/techno_store_data.json'));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (data is Map<String, dynamic>) {
          if (data['categories'] is List && (data['categories'] as List).isNotEmpty) {
            categories = List<String>.from(data['categories']);
          }
          if (data['products'] is List) {
            final fetchedProducts = (data['products'] as List)
                .whereType>()
                .map((e) => ProductModel.fromJson(e))
                .toList();
            _checkAndNotifyNewItems(fetchedProducts);
            products = fetchedProducts;
            expireOffersIfNeeded(syncToCloud: false);
          }
          if (data['deliveryZones'] is List) {
            deliveryZones = (data['deliveryZones'] as List)
                .whereType>()
                .map((e) => DeliveryZone.fromJson(e))
                .toList();
          }
          if (data['ps4SubCategories'] is List && (data['ps4SubCategories'] as List).isNotEmpty) {
            ps4SubCategories = List<String>.from(data['ps4SubCategories']);
          }
          if (data['ps4Items'] is List) {
            ps4Items = (data['ps4Items'] as List)
                .whereType>()
                .map((e) => Ps4ItemModel.fromJson(e))
                .toList();
          }
          if (data['shopPhone'] != null) shopPhone = data['shopPhone'].toString();
          if (data['shamCashAccount'] != null) shamCashAccount = data['shamCashAccount'].toString();
          if (data['usdRate'] != null) {
            usdRate = double.tryParse(data['usdRate'].toString()) ?? usdRate;
          }
          syncStatusText = 'محدّث لحظياً • الأسعار بالليرة السورية';
          await _saveLocal();
        }
      }
    } catch (_) {}
    isSyncing = false;
    notifyListeners();
  }

  Future<bool> pushToCloud() async {
    final cleanUrl = firebaseDbUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleanUrl.isEmpty || !isAdminLoggedIn) return false;
    try {
      final payload = {
        'categories': categories,
        'products': products.map((e) => e.toJson()).toList(),
        'ps4SubCategories': ps4SubCategories,
        'ps4Items': ps4Items.map((e) => e.toJson()).toList(),
        'deliveryZones': deliveryZones.map((e) => e.toJson()).toList(),
        'shopPhone': shopPhone,
        'shamCashAccount': shamCashAccount,
        'usdRate': usdRate,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };
      final res = await http.put(
        Uri.parse('$cleanUrl/techno_store_data.json'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveAndSync() async {
    _knownProductIds = products.map((e) => e.id).toList();
    _knownOfferIds = products.where((e) => e.isOfferActive).map((e) => e.id).toList();
    await _saveLocal();
    await pushToCloud();
    notifyListeners();
  }

  bool expireOffersIfNeeded({bool syncToCloud = true}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    bool changed = false;
    for (final p in products) {
      if (p.isOffer && p.offerEndsAt != null && p.offerEndsAt! <= now) {
        if (p.oldPriceSYP != null && p.oldPriceSYP! > p.priceSYP) {
          p.priceSYP = p.oldPriceSYP!;
        }
        p.isOffer = false;
        p.oldPriceSYP = null;
        p.offerEndsAt = null;
        changed = true;
      }
    }
    if (changed) {
      _saveLocal();
      if (syncToCloud) pushToCloud();
    }
    return changed;
  }

  int get cartTotalCount => cart.fold(0, (sum, item) => sum + item.qty);
  double get cartSubtotal => cart.fold(0, (sum, item) => sum + (item.priceSYP * item.qty));

  void addToCart({required String id, required String name, String brand = '', required double priceSYP}) {
    final idx = cart.indexWhere((e) => e.id == id);
    if (idx != -1) {
      cart[idx].qty += 1;
    } else {
      cart.add(CartItem(id: id, name: name, brand: brand, priceSYP: priceSYP, qty: 1));
    }
    playFeedbackSound();
    _saveLocal();
    notifyListeners();
  }

  void changeCartQty(String id, int delta) {
    final idx = cart.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    cart[idx].qty += delta;
    if (cart[idx].qty <= 0) {
      cart.removeAt(idx);
    }
    _saveLocal();
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    _saveLocal();
    notifyListeners();
  }

  void toggleWishlist(String prodId) {
    if (wishlist.contains(prodId)) {
      wishlist.remove(prodId);
    } else {
      wishlist.add(prodId);
      playFeedbackSound();
    }
    _saveLocal();
    notifyListeners();
  }

  void saveProfile({required String name, required String email, required String phone, required String address}) {
    userName = name;
    userEmail = email;
    userPhone = phone;
    userAddress = address;
    playFeedbackSound();
    _saveLocal();
    notifyListeners();
  }

  void recordOrder(OrderRecord order) {
    orderHistory.insert(0, order);
    _saveLocal();
    notifyListeners();
  }

  Future<int> updateGlobalUsdRate(double newRate) async {
    if (newRate <= 0) return 0;
    usdRate = newRate;
    int count = 0;
    for (final p in products) {
      if (p.priceUSD != null) {
        p.priceSYP = (p.priceUSD! * usdRate).roundToDouble();
        count++;
      }
    }
    for (final item in ps4Items) {
      if (item.priceUSD != null) {
        item.priceSYP = (item.priceUSD! * usdRate).roundToDouble();
      }
    }
    await saveAndSync();
    return count;
  }

  Future<void> _saveLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fb_url', firebaseDbUrl);
    await prefs.setStringList('cats', categories);
    await prefs.setString('prods', jsonEncode(products.map((e) => e.toJson()).toList()));
    await prefs.setStringList('ps4_subs', ps4SubCategories);
    await prefs.setString('ps4_items', jsonEncode(ps4Items.map((e) => e.toJson()).toList()));
    await prefs.setString('zones', jsonEncode(deliveryZones.map((e) => e.toJson()).toList()));
    await prefs.setString('shop_phone', shopPhone);
    await prefs.setString('sham_cash', shamCashAccount);
    await prefs.setString('admin_pin', adminPin);
    await prefs.setDouble('usd_rate', usdRate);
    await prefs.setString('cart', jsonEncode(cart.map((e) => e.toJson()).toList()));
    await prefs.setStringList('wishlist', wishlist);
    await prefs.setString('orders', jsonEncode(orderHistory.map((e) => e.toJson()).toList()));
    await prefs.setString('user_name', userName);
    await prefs.setString('user_email', userEmail);
    await prefs.setString('user_phone', userPhone);
    await prefs.setString('user_address', userAddress);
    await prefs.setBool('dark_theme', isDarkTheme);
    await prefs.setBool('sound_enabled', soundEnabled);
    await prefs.setStringList('known_prod_ids', _knownProductIds);
    await prefs.setStringList('known_offer_ids', _knownOfferIds);
  }

  Future<void> _loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    firebaseDbUrl = prefs.getString('fb_url') ?? defaultFirebaseUrl;
    categories = prefs.getStringList('cats') ?? categories;
    final prodsStr = prefs.getString('prods');
    if (prodsStr != null) {
      products = (jsonDecode(prodsStr) as List).map((e) => ProductModel.fromJson(e)).toList();
    }
    ps4SubCategories = prefs.getStringList('ps4_subs') ?? ps4SubCategories;
    final ps4Str = prefs.getString('ps4_items');
    if (ps4Str != null) {
      ps4Items = (jsonDecode(ps4Str) as List).map((e) => Ps4ItemModel.fromJson(e)).toList();
    }
    final zonesStr = prefs.getString('zones');
    if (zonesStr != null) {
      deliveryZones = (jsonDecode(zonesStr) as List).map((e) => DeliveryZone.fromJson(e)).toList();
    }
    shopPhone = prefs.getString('shop_phone') ?? shopPhone;
    shamCashAccount = prefs.getString('sham_cash') ?? shamCashAccount;
    adminPin = prefs.getString('admin_pin') ?? adminPin;
    usdRate = prefs.getDouble('usd_rate') ?? usdRate;
    final cartStr = prefs.getString('cart');
    if (cartStr != null) {
      cart = (jsonDecode(cartStr) as List).map((e) => CartItem.fromJson(e)).toList();
    }
    wishlist = prefs.getStringList('wishlist') ?? [];
    final ordersStr = prefs.getString('orders');
    if (ordersStr != null) {
      orderHistory = (jsonDecode(ordersStr) as List).map((e) => OrderRecord.fromJson(e)).toList();
    }
    userName = prefs.getString('user_name') ?? '';
    userEmail = prefs.getString('user_email') ?? '';
    userPhone = prefs.getString('user_phone') ?? '';
    userAddress = prefs.getString('user_address') ?? '';
    isDarkTheme = prefs.getBool('dark_theme') ?? true;
    soundEnabled = prefs.getBool('sound_enabled') ?? true;
    _knownProductIds = prefs.getStringList('known_prod_ids') ?? [];
    _knownOfferIds = prefs.getStringList('known_offer_ids') ?? [];
  }
}
