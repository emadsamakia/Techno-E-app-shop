import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/store_models.dart';
import '../providers/store_provider.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback onGoHome;

  const CartScreen({super.key, required this.onGoHome});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _txIdCtrl = TextEditingController();

  double _deliveryFee = 0;
  String _deliveryLabel = 'استلام مباشر من مركز المزة (مجاناً)';
  String _paymentMethod = 'cod';
  bool _shamReceiptAttached = false;

  @override
  void initState() {
    super.initState();
    final store = context.read<StoreProvider>();
    _nameCtrl.text = store.userName;
    _phoneCtrl.text = store.userPhone;
    _addressCtrl.text = store.userAddress;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _txIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file != null && mounted) {
      setState(() => _shamReceiptAttached = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرفاق صورة إشعار التحويل')),
      );
    }
  }

  Future<void> _submitOrder(StoreProvider store) async {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    final txId = _txIdCtrl.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال الاسم ورقم الموبايل لإتمام الطلب')),
      );
      return;
    }

    final sub = store.cartSubtotal;
    final grand = sub + _deliveryFee;

    store.saveProfile(
      name: name,
      email: store.userEmail,
      phone: phone,
      address: address.isNotEmpty ? address : store.userAddress,
    );

    final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    store.recordOrder(OrderRecord(
      id: orderId,
      date: DateFormat('yyyy/MM/dd').format(DateTime.now()),
      itemsCount: store.cartTotalCount,
      totalSYP: grand,
      payment: _paymentMethod == 'shamcash' ? 'شام كاش' : 'عند الاستلام',
    ));

    final buffer = StringBuffer();
    buffer.writeln('⚡ *طلب جديد من تطبيق TECHNO E Servis*');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('👤 *الزبون:* $name');
    buffer.writeln('📞 *الهاتف:* $phone');
    buffer.writeln('🚚 *التوصيل:* $_deliveryLabel');
    if (address.isNotEmpty) buffer.writeln('📍 *العنوان:* $address');
    buffer.writeln(
      '💳 *طريقة الدفع:* ${_paymentMethod == 'shamcash' ? 'تحويل عبر شام كاش (Sham Cash)' : 'الدفع نقداً عند الاستلام'}',
    );
    if (_paymentMethod == 'shamcash') {
      if (txId.isNotEmpty) buffer.writeln('🧾 *رقم عملية شام كاش:* $txId');
      if (_shamReceiptAttached) {
        buffer.writeln('📸 *مرفق:* تم تجهيز صورة إشعار التحويل (سأرسلها في المحادثة)');
      }
    }
    buffer.writeln('━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('📦 *القطع المطلوبة:*');
    for (int i = 0; i < store.cart.length; i++) {
      final item = store.cart[i];
      buffer.writeln('${i + 1}. ${item.name} (${item.qty}x) = ${store.formatSYP(item.priceSYP * item.qty)}');
    }
    buffer.writeln('━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('💰 *المجموع النهائي:* *${store.formatSYP(grand)}*');

    store.clearCart();
    setState(() {
      _shamReceiptAttached = false;
      _txIdCtrl.clear();
    });

    final cleanPhone = store.shopPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$cleanPhone?text=${Uri.encodeComponent(buffer.toString())}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final isDark = store.isDarkTheme;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final subCardColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final accentGreen = isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A);

    if (store.cart.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: subCardColor, shape: BoxShape.circle),
                  child: const Icon(Icons.shopping_cart_outlined, size: 30, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                const Text('سلة المشتريات فارغة حالياً', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                const Text('أضف القطع التي تحتاجها لحساب التكلفة الإجمالية', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: widget.onGoHome,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: const Color(0xFF0F172A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text('تصفح المنتجات الآن', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final sub = store.cartSubtotal;
    final grand = sub + _deliveryFee;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.shopping_cart_rounded, color: Color(0xFF22C55E), size: 20),
                SizedBox(width: 6),
                Text('سلة المشتريات والدفع', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              ],
            ),
            TextButton.icon(
              onPressed: store.clearCart,
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
              label: const Text('إفراغ السلة', style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Cart Items
        ...store.cart.map((item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 3),
                        Text(
                          '${store.formatSYP(item.priceSYP)} × ${item.qty} = ${store.formatSYP(item.priceSYP * item.qty)}',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: accentGreen),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: subCardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.remove, size: 16),
                          onPressed: () => store.changeCartQty(item.id, -1),
                        ),
                        Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                        IconButton(
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.add, size: 16),
                          onPressed: () => store.changeCartQty(item.id, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),

        const SizedBox(height: 12),

        // Delivery Section
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.local_shipping_outlined, color: Color(0xFF22C55E), size: 18),
                  SizedBox(width: 6),
                  Text('خيارات التوصيل والشحن', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<double>(
                initialValue: _deliveryFee,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: [
                  const DropdownMenuItem<double>(
                    value: 0,
                    child: Text('استلام مباشر من مركز المزة (مجاناً)', style: TextStyle(fontSize: 12)),
                  ),
                  ...store.deliveryZones.map((z) => DropdownMenuItem<double>(
                        value: z.fee,
                        child: Text('${z.name} (+ ${store.formatSYP(z.fee)})', style: const TextStyle(fontSize: 12)),
                      )),
                ],
                onChanged: (v) {
                  setState(() {
                    _deliveryFee = v ?? 0;
                    if (_deliveryFee == 0) {
                      _deliveryLabel = 'استلام مباشر من مركز المزة (مجاناً)';
                    } else {
                      final zone = store.deliveryZones.firstWhere(
                        (z) => z.fee == _deliveryFee,
                        orElse: () => DeliveryZone(id: '', name: 'توصيل', fee: _deliveryFee),
                      );
                      _deliveryLabel = '${zone.name} (+ ${store.formatSYP(zone.fee)})';
                    }
                  });
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: 'الاسم الكامل للزبون *',
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'رقم الموبايل (واتساب / اتصال) *',
                  hintText: '09xxxxxxxx',
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _addressCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'العنوان التفصيلي للتوصيل',
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Payment Methods
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF22C55E), size: 18),
                  SizedBox(width: 6),
                  Text('طريقة الدفع', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _paymentMethod = 'cod'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _paymentMethod == 'cod' ? const Color(0xFF22C55E).withValues(alpha: 0.12) : subCardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _paymentMethod == 'cod' ? const Color(0xFF22C55E) : borderColor),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.payments_outlined, color: Color(0xFF22C55E)),
                            SizedBox(height: 4),
                            Text('الدفع عند الاستلام', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900)),
                            Text('نقداً بالليرة السورية', style: TextStyle(fontSize: 9.5, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _paymentMethod = 'shamcash'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _paymentMethod == 'shamcash' ? Colors.amber.withValues(alpha: 0.12) : subCardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _paymentMethod == 'shamcash' ? Colors.amber : borderColor),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.phone_android_rounded, color: Colors.amber),
                            SizedBox(height: 4),
                            Text('عبر شام كاش', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900)),
                            Text('تحويل إلكتروني فوري', style: TextStyle(fontSize: 9.5, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_paymentMethod == 'shamcash') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'بيانات التحويل عبر شام كاش (Sham Cash):',
                        style: TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 11.5),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('رقم حساب / محفظة المركز:', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                Text(
                                  store.shamCashAccount,
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, fontFamily: 'monospace'),
                                ),
                              ],
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: store.shamCashAccount));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('تم نسخ رقم حساب شام كاش بنجاح')),
                                );
                              },
                              icon: const Icon(Icons.copy, size: 14),
                              label: const Text('نسخ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: const Color(0xFF0F172A),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _txIdCtrl,
                        decoration: InputDecoration(
                          hintText: 'رقم عملية التحويل (Transaction ID) إن وجد...',
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                          isDense: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _pickReceipt,
                            icon: const Icon(Icons.receipt_long, size: 15, color: Colors.amber),
                            label: const Text('إرفاق صورة الإشعار', style: TextStyle(fontSize: 11)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              foregroundColor: Colors.white,
                            ),
                          ),
                          if (_shamReceiptAttached) ...[
                            const SizedBox(width: 8),
                            const Text('تم التجهيز ✓', style: TextStyle(color: Color(0xFF22C55E), fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Summary & Submit
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('مجموع القطع:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(store.formatSYP(sub), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('أجرة التوصيل:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(_deliveryFee == 0 ? 'مجاناً' : store.formatSYP(_deliveryFee), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('التكلفة الإجمالية النهائية:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                  Text(store.formatSYP(grand), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: accentGreen)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _submitOrder(store),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('تأكيد وإرسال الطلب الآن (واتساب)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
