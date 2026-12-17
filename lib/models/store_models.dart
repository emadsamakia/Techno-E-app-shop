class ProductModel {
  String id;
  String name;
  String brand;
  String category;
  double priceSYP;
  double? oldPriceSYP;
  double? priceUSD;
  bool isOffer;
  int? offerEndsAt;
  bool inStock;
  String image;
  String voltage;
  String power;
  String warranty;
  String description;

  ProductModel({
    required this.id,
    required this.name,
    this.brand = '',
    required this.category,
    required this.priceSYP,
    this.oldPriceSYP,
    this.priceUSD,
    this.isOffer = false,
    this.offerEndsAt,
    this.inStock = true,
    this.image = '',
    this.voltage = '',
    this.power = '',
    this.warranty = '',
    this.description = '',
  });

  bool get isOfferActive {
    if (!isOffer) return false;
    if (offerEndsAt == null) return true;
    return offerEndsAt! > DateTime.now().millisecondsSinceEpoch;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: json['name']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      category: json['category']?.toString() ?? 'إنفرترات',
      priceSYP: double.tryParse(json['priceSYP']?.toString() ?? '0') ?? 0,
      oldPriceSYP: json['oldPriceSYP'] != null ? double.tryParse(json['oldPriceSYP'].toString()) : null,
      priceUSD: json['priceUSD'] != null ? double.tryParse(json['priceUSD'].toString()) : null,
      isOffer: json['isOffer'] == true,
      offerEndsAt: json['offerEndsAt'] != null ? int.tryParse(json['offerEndsAt'].toString()) : null,
      inStock: json['inStock'] != false,
      image: json['image']?.toString() ?? '',
      voltage: json['voltage']?.toString() ?? '',
      power: json['power']?.toString() ?? '',
      warranty: json['warranty']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'category': category,
        'priceSYP': priceSYP,
        'oldPriceSYP': oldPriceSYP,
        'priceUSD': priceUSD,
        'isOffer': isOffer,
        'offerEndsAt': offerEndsAt,
        'inStock': inStock,
        'image': image,
        'voltage': voltage,
        'power': power,
        'warranty': warranty,
        'description': description,
      };
}

class Ps4ItemModel {
  String id;
  String name;
  String subCategory;
  double? priceUSD;
  double priceSYP;
  String description;
  String image;

  Ps4ItemModel({
    required this.id,
    required this.name,
    required this.subCategory,
    this.priceUSD,
    required this.priceSYP,
    this.description = '',
    this.image = '',
  });

  factory Ps4ItemModel.fromJson(Map<String, dynamic> json) {
    return Ps4ItemModel(
      id: json['id']?.toString() ?? 'ps4_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name']?.toString() ?? '',
      subCategory: json['subCategory']?.toString() ?? 'صيانة أجهزة PS4',
      priceUSD: json['priceUSD'] != null ? double.tryParse(json['priceUSD'].toString()) : null,
      priceSYP: double.tryParse(json['priceSYP']?.toString() ?? '0') ?? 0,
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subCategory': subCategory,
        'priceUSD': priceUSD,
        'priceSYP': priceSYP,
        'description': description,
        'image': image,
      };
}

class DeliveryZone {
  String id;
  String name;
  double fee;

  DeliveryZone({required this.id, required this.name, required this.fee});

  factory DeliveryZone.fromJson(Map<String, dynamic> json) {
    return DeliveryZone(
      id: json['id']?.toString() ?? 'z_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name']?.toString() ?? '',
      fee: double.tryParse(json['fee']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'fee': fee};
}

class CartItem {
  final String id;
  final String name;
  final String brand;
  final double priceSYP;
  int qty;

  CartItem({
    required this.id,
    required this.name,
    this.brand = '',
    required this.priceSYP,
    this.qty = 1,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'priceSYP': priceSYP,
        'qty': qty,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        brand: json['brand'] ?? '',
        priceSYP: (json['priceSYP'] as num?)?.toDouble() ?? 0,
        qty: json['qty'] ?? 1,
      );
}

class OrderRecord {
  final String id;
  final String date;
  final int itemsCount;
  final double totalSYP;
  final String payment;

  OrderRecord({
    required this.id,
    required this.date,
    required this.itemsCount,
    required this.totalSYP,
    required this.payment,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'itemsCount': itemsCount,
        'totalSYP': totalSYP,
        'payment': payment,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) => OrderRecord(
        id: json['id'] ?? '',
        date: json['date'] ?? '',
        itemsCount: json['itemsCount'] ?? 0,
        totalSYP: (json['totalSYP'] as num?)?.toDouble() ?? 0,
        payment: json['payment'] ?? '',
      );
}
