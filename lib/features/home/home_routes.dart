import 'package:flutter/material.dart';

import '../../routes.dart';
import 'home_shell.dart';
import 'riwayat_page.dart';

final Map<String, WidgetBuilder> homeRoutes = {
  Routes.home: (_) => const HomeShell(),
  Routes.billHistory: (_) => const BillHistoryScreen(),
};
