import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/store_provider.dart';
import '../widgets/product_card.dart';

class OffersScreen extends StatelessWidget {
  final VoidCallback onGoHome;

  const OffersScreen({super.key, required this.onGoHome});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final activeOffers = store.products.where((p) => p.isOfferActive).toList();
    final isDark = store.isDarkTheme;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);

    return RefreshIndicator(
      onRefresh: store.pullFromCloud,
      color: Colors.amber,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Header Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  Colors.amber.withValues(alpha: 0.2),
                  Colors.red.withValues(alpha: 0.12),
                  const Color(0xFF22C55E).withValues(alpha: 0.15),
                ],
              ),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.local_fire_department, color: Colors.amber, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'عروض لفترة محدودة',
                            style: TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 12),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        'أقوى العروض والخصومات الحالية',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'اغتنم الفرصة قبل انتهاء المؤقت الزمني للعرض',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(Icons.percent_rounded, color: Colors.amber, size: 24),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (activeOffers.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  const Icon(Icons.local_offer_outlined, size: 44, color: Colors.grey),
                  const SizedBox(height: 10),
                  const Text(
                    'لا توجد عروض نشطة في هذه اللحظة',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'تصفح جميع القطع المتوفرة في تبويب الرئيسية',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: onGoHome,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: const Color(0xFF0F172A),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('الذهاب للرئيسية', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeOffers.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 365,
              ),
              itemBuilder: (ctx, idx) => ProductCard(
                product: activeOffers[idx],
                showCountdown: true,
              ),
            ),
        ],
      ),
    );
  }
}
