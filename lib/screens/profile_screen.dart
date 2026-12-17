import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/store_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final store = context.read<StoreProvider>();
    _nameCtrl.text = store.userName;
    _emailCtrl.text = store.userEmail;
    _phoneCtrl.text = store.userPhone;
    _addressCtrl.text = store.userAddress;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _showSettingsDialog(StoreProvider store) {
    showDialog(
      context: context,
      builder: (ctx) => Consumer<StoreProvider>(
        builder: (ctx, st, _) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.settings_rounded, color: Color(0xFF22C55E)),
              SizedBox(width: 8),
              Text('إعدادات التطبيق', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => st.setTheme(true),
                      icon: const Icon(Icons.nightlight_round, size: 16),
                      label: const Text('داكن', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: st.isDarkTheme ? const Color(0xFF22C55E) : Colors.grey),
                        foregroundColor: st.isDarkTheme ? const Color(0xFF22C55E) : Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => st.setTheme(false),
                      icon: const Icon(Icons.wb_sunny_outlined, size: 16),
                      label: const Text('فاتح', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: !st.isDarkTheme ? const Color(0xFF16A34A) : Colors.grey),
                        foregroundColor: !st.isDarkTheme ? const Color(0xFF16A34A) : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                value: st.soundEnabled,
                onChanged: st.toggleSound,
                activeThumbColor: const Color(0xFF22C55E),
                title: const Text('المؤثرات الصوتية', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                subtitle: const Text('صوت عند الإضافة للسلة', style: TextStyle(fontSize: 11)),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'سياسة الخصوصية - Techno E Servis',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
        ),
        content: const SingleChildScrollView(
          child: Text(
            'نحن في مركز Techno E Servis نحترم خصوصيتك:\n\n'
            '1. البيانات التي تحفظها (الاسم، رقم الهاتف، العنوان) تُستخدم فقط لتسهيل تجهيز طلباتك وإرسالها عبر واتساب بموافقتك.\n'
            '2. لا نشارك بياناتك الشخصية مع أي طرف ثالث.\n'
            '3. تُستخدم صلاحية الكاميرا والمعرض فقط عند إرفاق صورة إشعار تحويل شام كاش أو عند رفع صور المنتجات من قِبل الإدارة.\n'
            '4. تُستخدم صلاحية الإشعارات لإعلامك بالعروض والمنتجات الجديدة فور إضافتها.\n\n'
            'للاستفسار: يمكنك التواصل معنا مباشرة عبر رقم المركز داخل التطبيق.',
            style: TextStyle(fontSize: 12, height: 1.6),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('موافق')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final isDark = store.isDarkTheme;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final subCardColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final favProds = store.products.where((p) => store.wishlist.contains(p.id)).toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Header Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.person_outline, color: Color(0xFF22C55E), size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.userName.isNotEmpty ? store.userName : 'زائر Techno E',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      store.userEmail.isNotEmpty ? store.userEmail : 'اربط إيميلك لحفظ بياناتك',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showSettingsDialog(store),
                icon: const Icon(Icons.settings_rounded, color: Color(0xFF22C55E)),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Personal Info Form
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.badge_outlined, color: Color(0xFF22C55E), size: 18),
                  SizedBox(width: 6),
                  Text('المعلومات الشخصية وربط الإيميل', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: 'الاسم الكامل',
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'البريد الإلكتروني',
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
                  labelText: 'رقم الموبايل',
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _addressCtrl,
                decoration: InputDecoration(
                  labelText: 'العنوان الافتراضي',
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    store.saveProfile(
                      name: _nameCtrl.text.trim(),
                      email: _emailCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                      address: _addressCtrl.text.trim(),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حفظ بياناتك بنجاح')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: const Color(0xFF0F172A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('حفظ البيانات', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Wishlist
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.favorite, color: Colors.red, size: 17),
                  const SizedBox(width: 6),
                  Text('القطع المحفوظة في المفضلة (${favProds.length})', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 8),
              if (favProds.isEmpty)
                const Text('لا توجد قطع محفوظة في المفضلة بعد.', style: TextStyle(fontSize: 11, color: Colors.grey))
              else
                ...favProds.map((p) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: subCardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                Text(store.formatSYP(p.priceSYP), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF22C55E))),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              store.addToCart(id: p.id, name: p.name, brand: p.brand, priceSYP: p.priceSYP);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت إضافة "${p.name}" للسلة')));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF22C55E),
                              foregroundColor: const Color(0xFF0F172A),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                            ),
                            child: const Text('للسلة', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                            onPressed: () => store.toggleWishlist(p.id),
                          ),
                        ],
                      ),
                    )),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Order History
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.history_rounded, color: Color(0xFF22C55E), size: 18),
                  const SizedBox(width: 6),
                  Text('سجل طلباتي السابقة (${store.orderHistory.length})', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 8),
              if (store.orderHistory.isEmpty)
                const Text('لم تقم بأي طلبات سابقة من هذا الجهاز.', style: TextStyle(fontSize: 11, color: Colors.grey))
              else
                ...store.orderHistory.map((o) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: subCardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${o.id} (${o.date})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                              Text('${o.itemsCount} قطع • ${o.payment}', style: const TextStyle(fontSize: 10.5, color: Colors.grey)),
                            ],
                          ),
                          Text(store.formatSYP(o.totalSYP), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF22C55E))),
                        ],
                      ),
                    )),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Privacy Policy Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.privacy_tip_outlined, color: Color(0xFF22C55E)),
            ),
            title: const Text('سياسة الخصوصية', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
            subtitle: const Text('شروط الاستخدام وحماية بياناتك', style: TextStyle(fontSize: 11, color: Colors.grey)),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: Colors.grey),
            onTap: _showPrivacyPolicyDialog,
          ),
        ),
      ],
    );
  }
}
