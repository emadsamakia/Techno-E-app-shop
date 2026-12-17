import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../providers/store_provider.dart';

class AdminScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const AdminScreen({super.key, required this.onLogout});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _usdCtrl = TextEditingController();
  final _fbUrlCtrl = TextEditingController();
  final _shamCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _newPinCtrl = TextEditingController();
  final _newCatCtrl = TextEditingController();
  final _newZoneNameCtrl = TextEditingController();
  final _newZoneFeeCtrl = TextEditingController();
  final _newPs4SubCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final store = context.read<StoreProvider>();
    _usdCtrl.text = store.usdRate.toString();
    _fbUrlCtrl.text = store.firebaseDbUrl;
    _shamCtrl.text = store.shamCashAccount;
    _phoneCtrl.text = store.shopPhone;
  }

  @override
  void dispose() {
    _usdCtrl.dispose();
    _fbUrlCtrl.dispose();
    _shamCtrl.dispose();
    _phoneCtrl.dispose();
    _newPinCtrl.dispose();
    _newCatCtrl.dispose();
    _newZoneNameCtrl.dispose();
    _newZoneFeeCtrl.dispose();
    _newPs4SubCtrl.dispose();
    super.dispose();
  }

  Future<String> _pickImageBase64(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, maxWidth: 480, imageQuality: 68);
    if (file == null) return '';
    final bytes = await file.readAsBytes();
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  void _showProductDialog(StoreProvider store, {ProductModel? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final brandCtrl = TextEditingController(text: existing?.brand ?? '');
    String category = existing?.category ?? (store.categories.isNotEmpty ? store.categories.first : 'إنفرترات');
    final usdCtrl = TextEditingController(text: existing?.priceUSD?.toString() ?? '');
    final sypCtrl = TextEditingController(text: existing?.priceSYP.toString() ?? '');
    final oldSypCtrl = TextEditingController(text: existing?.oldPriceSYP?.toString() ?? '');
    final voltCtrl = TextEditingController(text: existing?.voltage ?? '');
    final powerCtrl = TextEditingController(text: existing?.power ?? '');
    final warrantyCtrl = TextEditingController(text: existing?.warranty ?? 'كفالة تجربة');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    bool isOffer = existing?.isOffer ?? false;
    bool inStock = existing?.inStock ?? true;
    int? offerEndsAt = existing?.offerEndsAt;
    String imageBase64 = existing?.image ?? '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            existing == null ? 'إضافة قطعة أو عرض جديد' : 'تعديل القطعة',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم القطعة *', isDense: true)),
                  TextField(controller: brandCtrl, decoration: const InputDecoration(labelText: 'الشركة / الماركة *', isDense: true)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: store.categories.contains(category) ? category : store.categories.first,
                    isDense: true,
                    decoration: const InputDecoration(labelText: 'الصنف *'),
                    items: store.categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12)))).toList(),
                    onChanged: (v) => setDlg(() => category = v ?? category),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: usdCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'السعر ($)', isDense: true),
                          onChanged: (val) {
                            final usd = double.tryParse(val);
                            if (usd != null && store.usdRate > 0) {
                              sypCtrl.text = (usd * store.usdRate).round().toString();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: sypCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'السعر (ل.س) *', isDense: true),
                        ),
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    value: isOffer,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('تفعيل كعرض حصري مؤقت', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber)),
                    onChanged: (v) => setDlg(() => isOffer = v ?? false),
                  ),
                  if (isOffer) ...[
                    TextField(
                      controller: oldSypCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'السعر القديم قبل الخصم (ل.س)', isDense: true),
                    ),
                    const SizedBox(height: 6),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: ctx,
                          initialDate: DateTime.now().add(const Duration(days: 2)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (pickedDate != null) {
                          setDlg(() {
                            offerEndsAt = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, 23, 59).millisecondsSinceEpoch;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today, size: 14),
                      label: Text(
                        offerEndsAt != null ? 'تاريخ الانتهاء محدد ✓' : 'تحديد تاريخ انتهاء العرض',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final img = await _pickImageBase64(ImageSource.camera);
                          if (img.isNotEmpty) setDlg(() => imageBase64 = img);
                        },
                        icon: const Icon(Icons.camera_alt, size: 15),
                        label: const Text('كاميرا', style: TextStyle(fontSize: 11)),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E), foregroundColor: Colors.black),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final img = await _pickImageBase64(ImageSource.gallery);
                          if (img.isNotEmpty) setDlg(() => imageBase64 = img);
                        },
                        icon: const Icon(Icons.photo_library, size: 15),
                        label: const Text('استوديو', style: TextStyle(fontSize: 11)),
                      ),
                      if (imageBase64.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                          onPressed: () => setDlg(() => imageBase64 = ''),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: voltCtrl, decoration: const InputDecoration(labelText: 'الجهد (24V DC)', isDense: true))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: powerCtrl, decoration: const InputDecoration(labelText: 'الاستطاعة (4500W)', isDense: true))),
                    ],
                  ),
                  TextField(controller: warrantyCtrl, decoration: const InputDecoration(labelText: 'الضمان', isDense: true)),
                  TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'وصف القطعة', isDense: true)),
                  SwitchListTile(
                    value: inStock,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('متوفر في المحل', style: TextStyle(fontSize: 12)),
                    onChanged: (v) => setDlg(() => inStock = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final syp = double.tryParse(sypCtrl.text.trim());
                if (name.isEmpty || syp == null) return;
                final prod = ProductModel(
                  id: existing?.id ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  brand: brandCtrl.text.trim(),
                  category: category,
                  priceUSD: double.tryParse(usdCtrl.text.trim()),
                  priceSYP: syp,
                  isOffer: isOffer,
                  oldPriceSYP: isOffer ? double.tryParse(oldSypCtrl.text.trim()) : null,
                  offerEndsAt: isOffer ? offerEndsAt : null,
                  inStock: inStock,
                  image: imageBase64,
                  voltage: voltCtrl.text.trim(),
                  power: powerCtrl.text.trim(),
                  warranty: warrantyCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                );
                if (existing != null) {
                  final idx = store.products.indexWhere((x) => x.id == existing.id);
                  if (idx != -1) store.products[idx] = prod;
                } else {
                  store.products.insert(0, prod);
                }
                await store.saveAndSync();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E), foregroundColor: const Color(0xFF0F172A)),
              child: const Text('حفظ ونشر', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }

  void _showPs4ItemDialog(StoreProvider store) {
    final nameCtrl = TextEditingController();
    final usdCtrl = TextEditingController();
    final sypCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String sub = store.ps4SubCategories.isNotEmpty ? store.ps4SubCategories.first : 'صيانة أجهزة PS4';
    String imageBase64 = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('إضافة لعبة / خدمة PS4', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم اللعبة أو الخدمة *', isDense: true)),
                DropdownButtonFormField<String>(
                  initialValue: sub,
                  isDense: true,
                  decoration: const InputDecoration(labelText: 'القسم الفرعي'),
                  items: store.ps4SubCategories.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (v) => setDlg(() => sub = v ?? sub),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: usdCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'السعر ($)', isDense: true),
                        onChanged: (val) {
                          final usd = double.tryParse(val);
                          if (usd != null && store.usdRate > 0) {
                            sypCtrl.text = (usd * store.usdRate).round().toString();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: sypCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'السعر (ل.س) *', isDense: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () async {
                    final img = await _pickImageBase64(ImageSource.gallery);
                    if (img.isNotEmpty) setDlg(() => imageBase64 = img);
                  },
                  icon: const Icon(Icons.image, size: 15),
                  label: Text(imageBase64.isNotEmpty ? 'تم اختيار الصورة ✓' : 'اختيار صورة'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
                ),
                TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'وصف الخدمة أو اللعبة', isDense: true)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final syp = double.tryParse(sypCtrl.text.trim());
                if (name.isEmpty || syp == null) return;
                store.ps4Items.insert(
                  0,
                  Ps4ItemModel(
                    id: 'aps4_${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    subCategory: sub,
                    priceUSD: double.tryParse(usdCtrl.text.trim()),
                    priceSYP: syp,
                    description: descCtrl.text.trim(),
                    image: imageBase64,
                  ),
                );
                await store.saveAndSync();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
              child: const Text('حفظ', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final isDark = store.isDarkTheme;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final subCardColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Admin Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF162032)]),
            border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('وضع الإدارة السري', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF22C55E))),
              const SizedBox(height: 4),
              const Text('لوحة تحكم Techno E Servis', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showProductDialog(store),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('إضافة منتج / عرض', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E), foregroundColor: const Color(0xFF0F172A)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: widget.onLogout,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600, foregroundColor: Colors.white),
                    child: const Text('قفل الإدارة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Secret USD Rate
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('سعر صرف الدولار السري (مخفي عن الزبائن)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.amber)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _usdCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: subCardColor,
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final rate = double.tryParse(_usdCtrl.text.trim());
                      if (rate == null || rate <= 0) return
