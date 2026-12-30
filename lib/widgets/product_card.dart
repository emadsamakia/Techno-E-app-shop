import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../providers/store_provider.dart';

class ProductCard extends StatefulWidget {
  final ProductModel product;
  final bool showCountdown;

  const ProductCard({
    super.key,
    required this.product,
    this.showCountdown = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> with SingleTickerProviderStateMixin {
  bool _justAdded = false;
  Timer? _resetTimer;
  Timer? _countdownTimer;
  String _countdownText = '';
  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.92), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.92, end: 1.06), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.06, end: 1.0), weight: 20),
    ]).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

    _startCountdownIfNeeded();
  }

  @override
  void didUpdateWidget(covariant ProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.offerEndsAt != widget.product.offerEndsAt ||
        oldWidget.product.isOffer != widget.product.isOffer) {
      _startCountdownIfNeeded();
    }
  }

  void _startCountdownIfNeeded() {
    _countdownTimer?.cancel();
    final p = widget.product;
    if (p.isOfferActive && p.offerEndsAt != null) {
      _updateCountdown();
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) _updateCountdown();
      });
    } else {
      if (mounted) setState(() => _countdownText = '');
    }
  }

  void _updateCountdown() {
    final endsAt = widget.product.offerEndsAt;
    if (endsAt == null) return;
    final remainingMs = endsAt - DateTime.now().millisecondsSinceEpoch;
    if (remainingMs <= 0) {
      _countdownTimer?.cancel();
      setState(() => _countdownText = '');
      return;
    }
    final duration = Duration(milliseconds: remainingMs);
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final seconds = duration.inSeconds.remainder(60);
    setState(() {
      _countdownText = 'ساري العرض لمدة $days يوم $hours ساعة $seconds ثانية';
    });
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _countdownTimer?.cancel();
    _animCtrl.dispose();
    super.dispose();
  }

  void _handleAddToCart(StoreProvider store) {
    final p = widget.product;
    if (!p.inStock) return;

    store.addToCart(
      id: p.id,
      name: p.name,
      brand: p.brand,
      priceSYP: p.priceSYP,
    );
    HapticFeedback.lightImpact();
    _animCtrl.forward(from: 0);

    setState(() => _justAdded = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _justAdded = false);
    });
  }

  void _showProductDetails(BuildContext context, StoreProvider store) {
    final p = widget.product;
    final isDark = store.isDarkTheme;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final accentGreen = isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (p.image.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    child: _buildImage(p.image, fit: BoxFit.contain),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor),
                    ),
                    child: Text(p.category, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  if (p.brand.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(p.brand, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber)),
                    ),
                  ],
                ],
              ),
              if (_countdownText.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined, size: 15, color: Colors.redAccent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _countdownText,
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                p.description.isNotEmpty ? p.description : 'قطعة أصلية مفحوصة ومكفولة في مركز Techno E.',
                style: const TextStyle(fontSize: 12.5, color: Colors.grey, height: 1.45),
              ),
              const SizedBox(height: 12),
              if (p.voltage.isNotEmpty || p.power.isNotEmpty || p.warranty.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: [
                      if (p.voltage.isNotEmpty) _specRow('الجهد:', p.voltage),
                      if (p.power.isNotEmpty) _specRow('الاستطاعة:', p.power),
                      if (p.warranty.isNotEmpty) _specRow('الكفالة:', p.warranty, valueColor: accentGreen),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (p.isOfferActive && p.oldPriceSYP != null && p.oldPriceSYP! > p.priceSYP)
                        Text(
                          store.formatSYP(p.oldPriceSYP!),
                          style: const TextStyle(fontSize: 11.5, decoration: TextDecoration.lineThrough, color: Colors.grey),
                        ),
                      Text(
                        store.formatSYP(p.priceSYP),
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: accentGreen),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: p.inStock
                        ? () {
                            _handleAddToCart(store);
                            Navigator.pop(ctx);
                          }
                        : null,
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    label: Text(p.inStock ? 'إضافة إلى السلة' : 'غير متوفر', style: const TextStyle(fontWeight: FontWeight.w900)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: const Color(0xFF0F172A),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _specRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
          Text(value, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }

  Widget _buildImage(String src, {BoxFit fit = BoxFit.cover}) {
    if (src.startsWith('data:image')) {
      return Image.memory(
        base64Decode(src.split(',').last),
        fit: fit,
        errorBuilder: (_, __, ___) => const Icon(Icons.bolt_rounded, size: 40, color: Color(0xFF22C55E)),
      );
    }
    return Image.network(
      src,
      fit: fit,
      errorBuilder: (_, __, ___) => const Icon(Icons.bolt_rounded, size: 40, color: Color(0xFF22C55E)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final p = widget.product;
    final isDark = store.isDarkTheme;
    final borderColor = p.isOfferActive
        ? Colors.amber.withValues(alpha: 0.55)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0));
    final accentGreen = isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A);
    final isFav = store.wishlist.contains(p.id);

    return InkWell(
      onTap: () => _showProductDetails(context, store),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top badges + Favorite button
            Row(
              children: [
                Expanded(
                  child: Text(
                    p.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ),
                InkWell(
                  onTap: () => store.toggleWishlist(p.id),
                  child: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: 18,
                    color: isFav ? Colors.redAccent : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Product Image
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (p.image.isNotEmpty)
                        _buildImage(p.image, fit: BoxFit.contain)
                      else
                        const Icon(Icons.bolt_rounded, size: 38, color: Color(0xFF22C55E)),
                      if (p.brand.isNotEmpty)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              p.brand,
                              style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                            ),
                          ),
                        ),
                      if (p.isOfferActive)
                        Positioned(
                          bottom: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'عرض خاص',
                              style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Countdown Timer Banner
            if (_countdownText.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 12, color: Colors.amber),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _countdownText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 8.8, fontWeight: FontWeight.w900, color: Colors.amber, height: 1.2),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 6),

            // Name & Price
            Text(
              p.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, height: 1.25),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    store.formatSYP(p.priceSYP),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: accentGreen),
                  ),
                ),
                Text(
                  p.inStock ? 'متوفر' : 'نفذ',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: p.inStock ? accentGreen : Colors.redAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Animated Add to Cart Button (Always Visible)
            ScaleTransition(
              scale: _scaleAnim,
              child: SizedBox(
                width: double.infinity,
                height: 36,
                child: ElevatedButton.icon(
                  onPressed: p.inStock ? () => _handleAddToCart(store) : null,
                  icon: Icon(
                    _justAdded ? Icons.check_circle_rounded : Icons.add_shopping_cart_rounded,
                    size: 15,
                  ),
                  label: Text(
                    !p.inStock
                        ? 'غير متوفر'
                        : (_justAdded ? 'تمت الإضافة ✓' : 'إضافة إلى السلة'),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _justAdded ? const Color(0xFF16A34A) : const Color(0xFF22C55E),
                    foregroundColor: _justAdded ? Colors.white : const Color(0xFF0F172A),
                    disabledBackgroundColor: Colors.grey.withValues(alpha: 0.25),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: _justAdded ? 0 : 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
