import 'dart:async';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';
import 'home_screen.dart';
import 'offers_screen.dart';
import 'search_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'admin_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _showPs4View = false;
  bool _showAdminView = false;

  int _logoTapCount = 0;
  Timer? _logoTapTimer;

  void _handleSecretLogoTap(StoreProvider store) {
    _logoTapCount++;
    _logoTapTimer?.cancel();
    if (_logoTapCount >= 5) {
      _logoTapCount = 0;
      if (store.isAdminLoggedIn) {
        setState(() => _showAdminView = true);
      } else {
        _showPinDialog(store);
      }
      return;
    }
    _logoTapTimer = Timer(const Duration(milliseconds: 650), () {
      if (_logoTapCount < 5 && mounted) {
        setState(() {
          _showAdminView = false;
          _showPs4View = false;
          _currentIndex = 0;
        });
      }
      _logoTapCount = 0;
    });
  }

  void _showPinDialog(StoreProvider store) {
    final pinCtrl = TextEditingController();
    bool hasError = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Column(
            children: [
              Icon(Icons.shield_outlined, color: Color(0xFF22C55E), size: 36),
              SizedBox(height: 8),
              Text('دخول الإدارة السري', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              SizedBox(height: 4),
              Text('أدخل الرمز السري الخاص بالمالك', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: pinCtrl,
                obscureText: true,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 8,
                style: const TextStyle(fontSize: 20, letterSpacing: 6, color: Color(0xFF22C55E)),
                decoration: InputDecoration(
                  hintText: '••••',
                  counterText: '',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onSubmitted: (_) {
                  if (store.loginAdmin(pinCtrl.text)) {
                    Navigator.pop(ctx);
                    setState(() => _showAdminView = true);
                  } else {
                    setDialogState(() => hasError = true);
                  }
                },
              ),
              if (hasError)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('الرمز غير صحيح', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (store.loginAdmin(pinCtrl.text)) {
                  Navigator.pop(ctx);
                  setState(() => _showAdminView = true);
                } else {
                  setDialogState(() => hasError = true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: const Color(0xFF0F172A),
              ),
              child: const Text('دخول', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _callShop(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: clean.startsWith('963') ? '0${clean.substring(3)}' : clean);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  void dispose() {
    _logoTapTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final isDark = store.isDarkTheme;
    final hasActiveOffers = store.products.any((p) => p.isOfferActive);
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final surfaceColor = isDark ? const Color(0xFF111827) : Colors.white;

    Widget body;
    if (_showAdminView && store.isAdminLoggedIn) {
      body = AdminScreen(onLogout: () {
        store.logoutAdmin();
        setState(() => _showAdminView = false);
      });
    } else {
      switch (_currentIndex) {
        case 0:
          body = HomeScreen(
            showPs4: _showPs4View,
            onTogglePs4: (v) => setState(() => _showPs4View = v),
          );
          break;
        case 1:
          body = OffersScreen(onGoHome: () => setState(() => _currentIndex = 0));
          break;
        case 2:
          body = const SearchScreen();
          break;
        case 3:
          body = CartScreen(onGoHome: () => setState(() => _currentIndex = 0));
          break;
        case 4:
          body = const ProfileScreen();
          break;
        default:
          body = HomeScreen(
            showPs4: _showPs4View,
            onTogglePs4: (v) => setState(() => _showPs4View = v),
          );
      }
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  // Logo (5 taps for secret Admin)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _handleSecretLogoTap(store),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.45)),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.waves, color: Color(0xFF22C55E), size: 20),
                                Text(
                                  'PURE SINE',
                                  style: TextStyle(fontSize: 5.5, color: Color(0xFF22C55E), fontWeight: FontWeight.w900),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                                    ),
                                    children: const [
                                      TextSpan(text: 'TECHNO '),
                                      TextSpan(text: 'E ', style: TextStyle(color: Color(0xFF22C55E))),
                                      TextSpan(text: 'Servis', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        store.syncStatusText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Theme Toggle
                  IconButton(
                    onPressed: store.toggleTheme,
                    icon: Icon(
                      isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round,
                      size: 19,
                      color: isDark ? Colors.amber : const Color(0xFF334155),
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // PS4 quick button
                  InkWell(
                    onTap: () => setState(() {
                      _showAdminView = false;
                      _currentIndex = 0;
                      _showPs4View = true;
                    }),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.withValues(alpha: 0.4)),
                      ),
                      child: const Row(
                        children: [
                          FaIcon(FontAwesomeIcons.playstation, color: Colors.blueAccent, size: 15),
                          SizedBox(width: 4),
                          Text('PS4', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueAccent)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Direct Call
                  IconButton(
                    onPressed: () => _callShop(store.shopPhone),
                    icon: const Icon(Icons.phone, size: 18, color: Color(0xFF22C55E)),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E).withValues(alpha: 0.15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: const Color(0xFF22C55E).withValues(alpha: 0.3)),
                      ),
                    ),
                  ),

                  if (_showAdminView && store.isAdminLoggedIn) ...[
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => setState(() => _showAdminView = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red.shade600,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('خروج', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      body: body,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          border: Border(top: BorderSide(color: borderColor)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (idx) => setState(() {
            _showAdminView = false;
            _currentIndex = idx;
          }),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFF22C55E),
          unselectedItemColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
          unselectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.local_fire_department_rounded),
                  if (hasActiveOffers)
                    Positioned(
                      top: -2,
                      right: -4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle),
                      ),
                    ),
                ],
              ),
              label: 'العروض',
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'البحث'),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_cart_rounded),
                  if (store.cartTotalCount > 0)
                    Positioned(
                      top: -6,
                      right: -8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(color: Colors.red.shade600, borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          '${store.cartTotalCount}',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                ],
              ),
              label: 'السلة',
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'حسابي'),
          ],
        ),
      ),
    );
  }
}
