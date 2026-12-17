import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/store_models.dart';
import '../providers/store_provider.dart';

class AdminScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const AdminScreen({super.key, required this.onLogout});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isAuthenticated = false;
  bool _obscurePass = true;

  String _adminPassword = '808080';

  final _usdCtrl = TextEditingController();
  final _fbUrlCtrl = TextEditingController();
  final _shamCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _newPs4SubCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final store = context.read<StoreProvider>();
    _usdCtrl.text = store.usdRate.toString();
    _fbUrlCtrl.text = store.firebaseDbUrl;
    _shamCtrl.text = store.shamCashAccount;
    _phoneCtrl.text = store.shopPhone;
    _loadSavedAdminPass();
  }

  Future<void> _loadSavedAdminPass() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('techno_admin_custom_pass');
    if (saved != null && saved.isNotEmpty && mounted) {
      setState(() => _adminPassword = saved);
    }
  }

  Future<void> _saveNewAdminPass() async {
    final newPass = _newPassCtrl.text.trim();
    if (newPass.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('كلمة السر الجديدة يجب أن تكون 4 أحرف/أرقام على الأقل'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('techno_admin_custom_pass', newPass);
    setState(() {
      _adminPassword = newPass;
      _newPassCtrl.clear();
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تغيير كلمة سر الإدارة بنجاح ✓'),
          backgroundColor: Color(0xFF16A34A),
        ),
      );
    }
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _usdCtrl.dispose();
    _fbUrlCtrl.dispose();
    _shamCtrl.dispose();
    _phoneCtrl.dispose();
    _newPassCtrl.dispose();
    _newPs4SubCtrl.dispose();
    super.dispose();
  }

  void _attemptLogin() {
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text.trim();

    if (user.toLowerCase() == 'emadsam' && pass == _adminPassword) {
      setState(() => _isAuthenticated = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اسم المستخدم أو كلمة المرور غير صحيحة'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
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
                    value: store.categories.contains(category) ? category : store.categories.first,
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
                          decoration: const InputDecoration(labelText: 'السعر (\$)', isDense: true),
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

  void _showPs4ItemDialog(StoreProvider store, {Ps4ItemModel? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final usdCtrl = TextEditingController(text: existing?.priceUSD?.toString() ?? '');
    final sypCtrl = TextEditingController(text: existing?.priceSYP.toString() ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final subs = store.ps4SubCategories.isNotEmpty
        ? store.ps4SubCategories
        : ['صيانة أجهزة PS4', 'تثبيت ألعاب', 'تعديلات', 'يدّات أصلية وكوبي'];
    String sub = existing != null && subs.contains(existing.subCategory) ? existing.subCategory : subs.first;
    String imageBase64 = existing?.image ?? '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            existing == null ? 'إضافة لعبة / خدمة PS4' : 'تعديل عنصر PS4',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم اللعبة أو الخدمة *', isDense: true)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: sub,
                    isDense: true,
                    decoration: const InputDecoration(labelText: 'القسم الفرعي'),
                    items: subs.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                    onChanged: (v) => setDlg(() => sub = v ?? sub),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: usdCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'السعر (\$)', isDense: true),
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
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final img = await _pickImageBase64(ImageSource.gallery);
                          if (img.isNotEmpty) setDlg(() => imageBase64 = img);
                        },
                        icon: const Icon(Icons.image, size: 15),
                        label: Text(imageBase64.isNotEmpty ? 'تم اختيار الصورة ✓' : 'اختيار صورة'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
                      ),
                      if (imageBase64.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                          onPressed: () => setDlg(() => imageBase64 = ''),
                        ),
                    ],
                  ),
                  TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'وصف الخدمة أو اللعبة', isDense: true)),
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
                final item = Ps4ItemModel(
                  id: existing?.id ?? 'aps4_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  subCategory: sub,
                  priceUSD: double.tryParse(usdCtrl.text.trim()),
                  priceSYP: syp,
                  description: descCtrl.text.trim(),
                  image: imageBase64,
                );
                if (existing != null) {
                  final idx = store.ps4Items.indexWhere((x) => x.id == existing.id);
                  if (idx != -1) store.ps4Items[idx] = item;
                } else {
                  store.ps4Items.insert(0, item);
                }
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

  Widget _buildLoginView(BuildContext context, bool isDark, Color subCardColor) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.45)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.admin_panel_settings_rounded, size: 32, color: Color(0xFF22C55E)),
              ),
              const SizedBox(height: 12),
              const Text(
                'تسجيل دخول الإدارة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              const Text(
                'أدخل اسم المستخدم وكلمة المرور للمتابعة',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _userCtrl,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'Username',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  filled: true,
                  fillColor: subCardColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                obscureText: _obscurePass,
                textDirection: TextDirection.ltr,
                onSubmitted: (_) => _attemptLogin(),
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                  ),
                  filled: true,
                  fillColor: subCardColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _attemptLogin,
                  icon: const Icon(Icons.login_rounded, size: 18),
                  label: const Text('دخول إلى لوحة التحكم', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: const Color(0xFF0F172A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: widget.onLogout,
                child: const Text('إلغاء والعودة للمتجر', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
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

    if (!_isAuthenticated) {
      return _buildLoginView(context, isDark, subCardColor);
    }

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
                    onPressed: () {
                      setState(() {
                        _isAuthenticated = false;
                        _passCtrl.clear();
                      });
                      widget.onLogout();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600, foregroundColor: Colors.white),
                    child: const Text('قفل الإدارة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Change Admin Password Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('تغيير كلمة سر لوحة الإدارة', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Colors.redAccent)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newPassCtrl,
                      obscureText: true,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        hintText: 'كلمة السر الجديدة...',
                        filled: true,
                        fillColor: subCardColor,
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveNewAdminPass,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                    child: const Text('حفظ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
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
                      if (rate == null || rate <= 0) return;
                      store.usdRate = rate;
                      for (final p in store.products) {
                        if (p.priceUSD != null && p.priceUSD! > 0) {
                          p.priceSYP = (p.priceUSD! * rate).roundToDouble();
                        }
                      }
                      for (final item in store.ps4Items) {
                        if (item.priceUSD != null && item.priceUSD! > 0) {
                          item.priceSYP = (item.priceUSD! * rate).roundToDouble();
                        }
                      }
                      await store.saveAndSync();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('تم تحديث سعر الصرف إلى $rate وتحديث الأسعار')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                    child: const Text('تحديث', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Quick Store Settings
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('إعدادات المتجر والمزامنة', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneCtrl,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: 'رقم واتساب المتجر', filled: true, fillColor: subCardColor, isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _shamCtrl,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: 'حساب ShamCash', filled: true, fillColor: subCardColor, isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _fbUrlCtrl,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: 'رابط Firebase Realtime DB', filled: true, fillColor: subCardColor, isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    store.shopPhone = _phoneCtrl.text.trim();
                    store.shamCashAccount = _shamCtrl.text.trim();
                    store.firebaseDbUrl = _fbUrlCtrl.text.trim();
                    await store.saveAndSync();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الإعدادات والمزامنة ✓')));
                    }
                  },
                  icon: const Icon(Icons.save_rounded, size: 16),
                  label: const Text('حفظ ومزامنة مع السحابة', style: TextStyle(fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E), foregroundColor: const Color(0xFF0F172A)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // PS4 Management Section (Add, Edit, Delete Items & Sub-categories)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const FaIcon(FontAwesomeIcons.playstation, color: Colors.blueAccent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'إدارة ألعاب وخدمات PS4 (${store.ps4Items.length})',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.blueAccent),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showPs4ItemDialog(store),
                    icon: const Icon(Icons.add, size: 15),
                    label: const Text('إضافة', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (store.ps4Items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Center(
                    child: Text('لا توجد ألعاب أو خدمات PS4 مضافة بعد', style: TextStyle(fontSize: 11.5, color: Colors.grey)),
                  ),
                )
              else
                ...store.ps4Items.map((item) => Card(
                      color: subCardColor,
                      margin: const EdgeInsets.only(bottom: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: borderColor)),
                      child: ListTile(
                        dense: true,
                        title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                        subtitle: Text('${item.subCategory} • ${store.formatSYP(item.priceSYP)}', style: const TextStyle(fontSize: 10.5, color: Colors.blueAccent)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_rounded, size: 17, color: Colors.amber),
                              onPressed: () => _showPs4ItemDialog(store, existing: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_rounded, size: 17, color: Colors.redAccent),
                              onPressed: () async {
                                store.ps4Items.removeWhere((x) => x.id == item.id);
                                await store.saveAndSync();
                              },
                            ),
                          ],
                        ),
                      ),
                    )),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Products List
        Text('المنتجات الحالية (${store.products.length})', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        ...store.products.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: borderColor)),
              child: ListTile(
                dense: true,
                title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5)),
                subtitle: Text('${p.category} • ${store.formatSYP(p.priceSYP)}', style: const TextStyle(fontSize: 11, color: Color(0xFF22C55E))),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_rounded, size: 18, color: Colors.amber),
                      onPressed: () => _showProductDialog(store, existing: p),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_rounded, size: 18, color: Colors.redAccent),
                      onPressed: () async {
                        store.products.removeWhere((x) => x.id == p.id);
                        await store.saveAndSync();
                      },
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
