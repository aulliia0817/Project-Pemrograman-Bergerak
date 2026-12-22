import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/widgets.dart';
import 'beranda_page.dart';
import 'riwayat_page.dart';

/// Route '/': tab Beranda (0) dan Riwayat (1), dikendalikan oleh [homeTab].
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  @override
  void initState() {
    super.initState();
    homeTab.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    homeTab.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final int tab = homeTab.value == 1 ? 1 : 0;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: IndexedStack(
        index: tab,
        children: const [
          BerandaPage(),
          RiwayatPage(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: tab,
        onTap: (i) => homeTab.value = i,
      ),
    );
  }
}
