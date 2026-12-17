import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  final bool showPs4;
  final ValueChanged<bool> onTogglePs4;

  const HomeScreen({
    super.key,
    required this.showPs4,
    required this.onTogglePs4,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _activeCat = 'all';
  bool _onlyInStock = false;
  String _activePs4Sub = 'all';
  String _ps4SearchQuery = '';

  Future<void> _openWhatsApp(String phone, String msg) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$clean?text=${Uri.encodeComponent(msg)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showCalcModal(StoreProvider store) {
    bool loadLight = true;
    bool loadFridge = true;
    bool loadFan = false;
    bool loadPump = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          int w = 0;
          if (loadLight) w += 250;
          if (loadFridge) w += 400;
          if (loadFan) w += 600;
          if (loadPump) w += 800;

          String recInv;
          String recBat;
          if (w > 1200) {
            recInv = 'إنفرتر هجين 5.5kW (48V) بيور ساين';
            recBat = 'بطارية ليثيوم 48V 100Ah أو 4 بطاريات جل 200Ah';
          } else if (w <= 300) {
            recInv = 'إنفرتر 1.5kW إلى 2.2kW (12V أو 24V)';
            recBat = 'بطارية تيوبلر أو جل 150Ah إلى 200Ah';
          } else {
            recInv = 'إنفرتر هجين 3.2kW (24V) بيور ساين';
            recBat = '2x بطارية 150Ah أو ليثيوم 24V 100Ah';
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Text('حاسبة حجم الإنفرتر والبطارية', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CheckboxListTile(
                    value: loadLight,
                    onChanged: (v) => setDlg(() => loadLight = v ?? false),
                    title: const Text('💡 إنارة LED وراوتر وشاشة (250W)', style: TextStyle(fontSize: 12)),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: loadFridge,
                    onChanged: (v) => setDlg(() => loadFridge = v ?? false),
                    title: const Text('❄️ براد منزلي إنفرتر (350W)', style: TextStyle(fontSize: 12)),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: loadFan,
                    onChanged: (v) => setDlg(() => loadFan = v ?? false),
                    title: const Text('💨 مروحة أو مكيف طاقة صغير (600W)', style: TextStyle(fontSize: 12)),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: loadPump,
                    onChanged: (v) => setDlg(() => loadPump = v ?? false),
                    title: const Text('🚰 مضخة ماء نصف حصان (750W)', style: TextStyle(fontSize: 12)),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('التوصية الهندسية:', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(recInv, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF22C55E), fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(recBat, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  final msg = '⚡ *طلب عرض سعر منظومة من التطبيق:*\n🔹 الإنفرتر: $recInv\n🔹 البطاريات: $recBat';
                  _openWhatsApp(store.shopPhone, msg);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  foregroundColor: const Color(0xFF0F172A),
                ),
                child: const Text('طلب عرض سعر واتساب', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showMaintModal(StoreProvider store) {
    final devCtrl = TextEditingController();
    final faultCtrl = TextEditingController();
    final clientCtrl = TextEditingController(
      text: store.userName.isNotEmpty ? '${store.userName} - ${store.userPhone}' : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('حجز صيانة إنفرتر - ورشة المزة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: devCtrl,
                decoration: InputDecoration(
                  hintText: 'نوع الإنفرتر وقدرته (مثلاً غروات 5kW)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: faultCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'وصف المشكلة أو كود العطل بالتفصيل *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: clientCtrl,
                decoration: InputDecoration(
                  hintText: 'الاسم ورقم الهاتف *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final dev = devCtrl.text.trim().isEmpty ? 'إنفرتر' : devCtrl.text.trim();
              final fault = faultCtrl.text.trim();
              final client = clientCtrl.text.trim();
              if (fault.isEmpty || client.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('يرجى إكمال بيانات العطل والاسم')),
                );
                return;
              }
              Navigator.pop(ctx);
              final msg = '🛠️ *حجز صيانة إنفرتر (من التطبيق):*\n⚡ الجهاز: $dev\n⚠️ العطل: $fault\n👤 العميل: $client';
              _openWhatsApp(store.shopPhone, msg);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: const Color(0xFF0F172A),
            ),
            child: const Text('إرسال طلب الصيانة', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final isDark = store.isDarkTheme;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);

    return RefreshIndicator(
      onRefresh: store.pullFromCloud,
      color: const Color(0xFF22C55E),
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF0F172A), Color(0xFF162032), Color(0xFF020617)],
              ),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.35)),
                  ),
                  child: const Text(
                    '● المركز المتخصص للطاقة البديلة وصيانة الإنفرترات',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF22C55E)),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'المركز التخصصي لصيانة الانفيرترات والاجهزة المنزلية',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white, height: 1.3),
                ),
                const SizedBox(height: 6),
                const Text(
                  'إنفرترات هجينة، بطاريات ليثيوم وجل، لمبات إنارة DC/AC، كابلات نحاسية، وقواطع حماية مع كفالة وفحص أحمال.',
                  style: TextStyle(fontSize: 11.5, color: Colors.white70, height: 1.5),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showCalcModal(store),
                        icon: const Icon(Icons.calculate_rounded, size: 16),
                        label: const Text('احسب منظومتك', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                          foregroundColor: const Color(0xFF0F172A),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showMaintModal(store),
                        icon: const Icon(Icons.build_rounded, size: 16),
                        label: const Text('حجز صيانة إنفرتر', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: const Color(0xFF0F172A),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => widget.onTogglePs4(!widget.showPs4),
                    icon: const FaIcon(FontAwesomeIcons.playstation, size: 16),
                    label: Text(
                      widget.showPs4
                          ? 'العودة لقسم المنتجات الرئيسية'
                          : 'قسم PlayStation 4 (صيانة • ألعاب • تعديلات • يدّات)',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (widget.showPs4) _buildPs4Section(store, borderColor) else _buildProductsSection(store, borderColor),
        ],
      ),
    );
  }

  Widget _buildProductsSection(StoreProvider store, Color borderColor) {
    final filtered = store.products.where((p) {
      final catOk = _activeCat == 'all' || p.category == _activeCat;
      final stockOk = !_onlyInStock || p.inStock;
      return catOk && stockOk;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Categories horizontal list
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _catChip('all', 'الكل (${store.products.length})', _activeCat == 'all', () {
                setState(() => _activeCat = 'all');
              }, borderColor),
              ...store.categories.map((cat) {
                final cnt = store.products.where((p) => p.category == cat).length;
                return _catChip(cat, '$cat ($cnt)', _activeCat == cat, () {
                  setState(() => _activeCat = cat);
                }, borderColor);
              }),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Checkbox(
                  value: _onlyInStock,
                  activeColor: const Color(0xFF22C55E),
                  onChanged: (v) => setState(() => _onlyInStock = v ?? false),
                ),
                const Text('عرض القطع المتوفرة حالياً فقط', style: TextStyle(fontSize: 11)),
              ],
            ),
            Text('${filtered.length} قطعة', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 8),
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 42),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor),
            ),
            child: const Column(
              children: [
                Icon(Icons.inventory_2_outlined, size: 38, color: Colors.grey),
                SizedBox(height: 8),
                Text('لا توجد منتجات في هذا القسم حالياً', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        else
          ...filtered.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProductCard(product: p),
              )),
      ],
    );
  }

  Widget _buildPs4Section(StoreProvider store, Color borderColor) {
    final list = store.ps4Items.where((item) {
      final subOk = _activePs4Sub == 'all' || item.subCategory == _activePs4Sub;
      final q = _ps4SearchQuery.trim().toLowerCase();
      final txtOk = q.isEmpty || item.name.toLowerCase().contains(q) || item.description.toLowerCase().contains(q);
      return subOk && txtOk;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF172554), Color(0xFF0F172A), Color(0xFF1E1B4B)]),
            border: Border.all(color: Colors.blue.withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(child: FaIcon(FontAwesomeIcons.playstation, color: Colors.blueAccent, size: 22)),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('قسم PlayStation 4', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
                        Text('صيانة • ألعاب • تعديلات • يدّات • تنظيف', style: TextStyle(fontSize: 10.5, color: Colors.lightBlueAccent)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onTogglePs4(false),
                    style: TextButton.styleFrom(backgroundColor: Colors.white12, foregroundColor: Colors.white),
                    child: const Text('المنتجات', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _ps4SubChip('all', 'الكل (${store.ps4Items.length})'),
                    ...store.ps4SubCategories.map((s) => _ps4SubChip(s, s)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _ps4SearchQuery = v),
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'ابحث عن لعبة، يدّة، صيانة أو تعديل PS4...',
                  hintStyle: const TextStyle(color: Colors.white54, fontSize: 11),
                  prefixIcon: const Icon(Icons.search, color: Colors.lightBlueAccent, size: 18),
                  filled: true,
                  fillColor: Colors.black38,
                  isDense: true,
