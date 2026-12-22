import 'package:flutter/material.dart';

import '../../routes.dart';
import 'add_expense_screen.dart';
import 'balances_screen.dart';
import 'category_detail_screen.dart';
import 'create_trip_screen.dart';
import 'end_trip_done_screen.dart';
import 'end_trip_screen.dart';
import 'trip_detail_screen.dart';
import 'trips_screen.dart';

/// Route alur Split Budgeting / Perjalanan (12–18b).
final Map<String, WidgetBuilder> budgetingRoutes = {
  Routes.trips: (_) => const TripsScreen(),
  Routes.createTrip: (_) => const CreateTripScreen(),
  Routes.tripDetail: (_) => const TripDetailScreen(),
  Routes.categoryDetail: (_) => const CategoryDetailScreen(),
  Routes.addExpense: (_) => const AddExpenseScreen(),
  Routes.balances: (_) => const BalancesScreen(),
  Routes.endTrip: (_) => const EndTripScreen(),
  Routes.endTripDone: (_) => const EndTripDoneScreen(),
};
