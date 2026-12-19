import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenSearch;
  final VoidCallback? onOpenCart;
  final bool showPs4;
  final dynamic onTogglePs4;

  const HomeScreen({
    super.key,
    this.onOpenSearch,
    this.onOpenCart,
    this.showPs4 = false,
    this.onTogglePs4,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _activeCat = 'all';
  String _activePs4Sub = 'all';
  final TextEditingController _ps4SearchCtrl = TextEditingController();
  String _ps4Query = '';

  @override
  void dispose() {
    _ps4SearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp(String phone, String msg) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$cleanPhone?text=${Uri.encodeComponent(msg)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _callShop(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final isDark = store.isDarkTheme;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final subCardColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final accentGreen = isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A);

    // إذا تم الضغط على زر PS4 في الشريط العلوي، اعرض قسم PS4 مباشرة
    if (widget.showPs4) {
      return RefreshIndicator(
        onRefresh: store.pullFromCloud,
        color: Colors.blueAccent,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  if (widget.onTogglePs4 != null) {
                    widget.onTogglePs4(false);
                  }
                },
                icon: const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.blueAccent),
                label: const Text(
                  'العودة إلى المتجر الرئيسي',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Colors.blueAccent),
                ),
              ),
            ),
            const SizedBox(height: 6),
            _buildPs4Section(store, borderColor, subCardColor),
          ],
        ),
      );
    }

    final filtered = store.products.where((p) {
      if (_activeCat == 'all') return true;
      return p.category == _activeCat;
    }).toList();

    final activeOffers = store.products.where((p) => p.isOfferActive).toList();

    return RefreshIndicator(
      onRefresh: store.pullFromCloud,
      color: accentGreen,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          // Hero Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: isDark
                    ? [const Color(0xFF0F172A), const Color(0xFF162032)]
                    : [const Color(0xFFECFDF5), const Color(0xFFE2E8F0)],
              ),
              border: Border.all(color: accentGreen.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: accentGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'دمشق - المزة • فيلات متصلة',
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: accentGreen),
                      ),
                    ),
                    const Spacer(),
                    if (store.isSyncing)
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: accentGreen),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'مركز Techno E Servis',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'الطاقة البديلة، صيانة وبرمجة الإنفرترات والبطاريات، وخدمات وألعاب PS4',
                  style: TextStyle(fontSize: 11.5, color: isDark ? Colors.white70 : Colors.black87, height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _openWhatsApp(store.shopPhone, 'مرحباً مركز Techno E Servis، أود الاستفسار عن:'),
                        icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 15),
                        label: const Text('واتساب المركز', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                          foregroundColor: const Color(0xFF0F172A),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _callShop(store.shopPhone),
                        icon: Icon(Icons.phone_rounded, size: 16, color: accentGreen),
                        label: Text('اتصال مباشر', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: accentGreen)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: accentGreen.withValues(alpha: 0.6)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Quick Search Bar
          InkWell(
            onTap: widget.onOpenSearch,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: accentGreen, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'ابحث عن إنفرتر، بطارية، قطعة تبديل، أو لعبة...',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Exclusive Offers Banner
          if (activeOffers.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.local_fire_department_rounded, color: Colors.amber, size: 20),
                const SizedBox(width: 6),
                Text(
                  'العروض الحصرية (${activeOffers.length})',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.amber),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 315,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: activeOffers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (ctx, i) => SizedBox(
                  width: 185,
                  child: ProductCard(product: activeOffers[i]),
                ),
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Categories Chips
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _catChip('all', 'الكل (${store.products.length})', _activeCat == 'all', () {
                  setState(() => _activeCat = 'all');
                }),
                ...store.categories.map((cat) {
                  final cnt = store.products.where((p) => p.category == cat).length;
                  return _catChip(cat, '$cat ($cnt)', _activeCat == cat, () {
                    setState(() => _activeCat = cat);
                  });
                }),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Products Grid (fixed height so Add to Cart button is ALWAYS visible)
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: const Column(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 36, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('لا توجد منتجات في هذا القسم حالياً', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey)),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 340,
              ),
              itemBuilder: (ctx, idx) => ProductCard(product: filtered[idx]),
            ),

          const SizedBox(height: 20),

          // PS4 Dedicated Section
          _buildPs4Section(store, borderColor, subCardColor),
        ],
      ),
    );
  }

  Widget _catChip(String id, String label, bool selected, VoidCallback onTap) {
    final store = context.read<StoreProvider>();
    final isDark = store.isDarkTheme;
    final accentGreen = isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A);
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? accentGreen : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? accentGreen : borderColor),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: selected ? const Color(0xFF0F172A) : (isDark ? Colors.white70 : Colors.black87),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ps4SubChip(String id, String label) {
    final store = context.read<StoreProvider>();
    final isDark = store.isDarkTheme;
    final selected = _activePs4Sub == id;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: InkWell(
        onTap: () => setState(() => _activePs4Sub = id),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? Colors.blueAccent : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? Colors.blueAccent : borderColor),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: selected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPs4Section(StoreProvider store, Color borderColor, Color subCardColor) {
    final q = _ps4Query.trim().toLowerCase();
    final ps4Filtered = store.ps4Items.where((item) {
      final matchesSub = _activePs4Sub == 'all' || item.subCategory == _activePs4Sub;
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          item.subCategory.toLowerCase().contains(q);
      return matchesSub && matchesQuery;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: FaIcon(FontAwesomeIcons.playstation, color: Colors.blueAccent, size: 20),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('قسم PlayStation 4', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Colors.blueAccent)),
                        Text('تعديل، تثبيت ألعاب، صيانة وتنظيف احترافي', style: TextStyle(fontSize: 10.5, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
                controller: _ps4SearchCtrl,
                onChanged: (val) => setState(() => _ps4Query = val),
                decoration: InputDecoration(
                  hintText: 'ابحث في ألعاب وخدمات PS4...',
                  prefixIcon: const Icon(Icons.search, size: 18, color: Colors.blueAccent),
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (ps4Filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('لا توجد عناصر مطابقة في قسم PS4 حالياً', style: TextStyle(fontSize: 11.5, color: Colors.grey)),
                  ),
                )
              else
                ...ps4Filtered.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: subCardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          if (item.image.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 54,
                                height: 54,
                                child: item.image.startsWith('data:image')
                                    ? Image.memory(
                                        base64Decode(item.image.split(',').last),
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(Icons.videogame_asset, color: Colors.blueAccent),
                                      )
                                    : Image.network(
                                        item.image,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(Icons.videogame_asset, color: Colors.blueAccent),
                                      ),
                              ),
                            )
                          else
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.blueAccent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.sports_esports_rounded, color: Colors.blueAccent),
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
                                Text(item.subCategory, style: const TextStyle(fontSize: 10, color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                                if (item.description.isNotEmpty)
                                  Text(item.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                Text(store.formatSYP(item.priceSYP), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF22C55E))),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              store.addToCart(id: item.id, name: item.name, brand: 'PS4', priceSYP: item.priceSYP);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت إضافة "${item.name}" للسلة')));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('إضافة', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                          ),
                        ],
                      ),
                    )),
            ],
          ),
        ),
      ],
    );
  }
}
