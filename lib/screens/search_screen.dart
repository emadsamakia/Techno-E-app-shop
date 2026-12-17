import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/store_provider.dart';
import '../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'all';
  String _sortBy = 'default';
  bool _stockOnly = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final isDark = store.isDarkTheme;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final subCardColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

    final query = _searchCtrl.text.trim().toLowerCase();
    final results = store.products.where((p) {
      final catOk = _selectedCategory == 'all' || p.category == _selectedCategory;
      final stockOk = !_stockOnly || p.inStock;
      final textOk = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query);
      return catOk && stockOk && textOk;
    }).toList();

    if (_sortBy == 'price_asc') {
      results.sort((a, b) => a.priceSYP.compareTo(b.priceSYP));
    } else if (_sortBy == 'price_desc') {
      results.sort((a, b) => b.priceSYP.compareTo(a.priceSYP));
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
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
                  Icon(Icons.search_rounded, color: Color(0xFF22C55E), size: 18),
                  SizedBox(width: 6),
                  Text('البحث الذكي وتصفية المنتجات', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'ابحث بالاسم، الماركة (Philips, Bison)، أو المواصفات...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: subCardColor,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: ['all', ...store.categories].contains(_selectedCategory)
                          ? _selectedCategory
                          : 'all',
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: 'تصفية حسب الفئة',
                        labelStyle: const TextStyle(fontSize: 11),
                        filled: true,
                        fillColor: subCardColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: [
                        const DropdownMenuItem(value: 'all', child: Text('جميع الفئات', style: TextStyle(fontSize: 12))),
                        ...store.categories.map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, style: const TextStyle(fontSize: 12)),
                            )),
                      ],
                      onChanged: (v) => setState(() => _selectedCategory = v ?? 'all'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _sortBy,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: 'الترتيب حسب السعر',
                        labelStyle: const TextStyle(fontSize: 11),
                        filled: true,
                        fillColor: subCardColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'default', child: Text('الافتراضي', style: TextStyle(fontSize: 12))),
                        DropdownMenuItem(value: 'price_asc', child: Text('الأقل للأعلى', style: TextStyle(fontSize: 12))),
                        DropdownMenuItem(value: 'price_desc', child: Text('الأعلى للأقل', style: TextStyle(fontSize: 12))),
                      ],
                      onChanged: (v) => setState(() => _sortBy = v ?? 'default'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: _stockOnly,
                        activeColor: const Color(0xFF22C55E),
                        onChanged: (v) => setState(() => _stockOnly = v ?? false),
                      ),
                      const Text('المتوفر في المحل فقط', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                  Text(
                    '${results.length} نتيجة',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF22C55E)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (results.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 42),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor),
            ),
            child: const Column(
              children: [
                Icon(Icons.filter_alt_off_outlined, size: 38, color: Colors.grey),
                SizedBox(height: 8),
                Text('لم يتم العثور على نتائج مطابقة', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                SizedBox(height: 2),
                Text('جرب تغيير الفئة أو كلمات البحث', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          )
        else
          ...results.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProductCard(product: p),
              )),
      ],
    );
  }
}
