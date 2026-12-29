import 'package:crypto_app/providers/favorites_provider.dart';
import 'package:crypto_app/providers/market_provider.dart';
import 'package:crypto_app/screens/dashboard_screen.dart';
import 'package:crypto_app/screens/favorites_crypto_app.dart';
import 'package:crypto_app/screens/home_crypto_app.dart';
import 'package:crypto_app/theme/app_theme.dart';
import 'package:crypto_app/widgets/floating_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;

  static const List<FloatingNavItem> _navItems = [
    FloatingNavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      label: 'Overview',
    ),
    FloatingNavItem(
      icon: Icons.candlestick_chart_outlined,
      activeIcon: Icons.candlestick_chart_rounded,
      label: 'Markets',
    ),
    FloatingNavItem(
      icon: Icons.star_outline_rounded,
      activeIcon: Icons.star_rounded,
      label: 'Watchlist',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final marketProvider = context.read<MarketProvider>();
      final favoritesProvider = context.read<FavoritesProvider>();
      marketProvider.loadMarketData().then((_) {
        if (mounted && marketProvider.coins.isNotEmpty) {
          favoritesProvider.syncWithMarkets(marketProvider.coins);
        }
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToTab(int index) {
    if (index == _currentIndex) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            children: [
              DashboardScreen(
                onOpenMarkets: () => _navigateToTab(1),
              ),
              const HomeCryptoApp(),
              FavoritesCryptoApp(
                onExploreMarkets: () => _navigateToTab(1),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingNavBar(
              currentIndex: _currentIndex,
              items: _navItems,
              onTap: _navigateToTab,
            ),
          ),
        ],
      ),
    );
  }
}
