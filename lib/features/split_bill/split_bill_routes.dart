import 'package:flutter/material.dart';

import '../../routes.dart';
import 'assign_items_screen.dart';
import 'bill_summary_screen.dart';
import 'manual_input_screen.dart';
import 'payment_status_screen.dart';
import 'pick_friends_screen.dart';
import 'review_items_screen.dart';
import 'scan_receipt_screen.dart';
import 'split_bill_screen.dart';

/// Route alur Split Bill (03–09, 11). Riwayat tagihan (10) ada di home_routes.
final Map<String, WidgetBuilder> splitBillRoutes = {
  Routes.splitBill: (_) => const SplitBillScreen(),
  Routes.scanReceipt: (_) => const ScanReceiptScreen(),
  Routes.reviewItems: (_) => const ReviewItemsScreen(),
  Routes.pickFriends: (_) => const PickFriendsScreen(),
  Routes.assignItems: (_) => const AssignItemsScreen(),
  Routes.billSummary: (_) => const BillSummaryScreen(),
  Routes.paymentStatus: (_) => const PaymentStatusScreen(),
  Routes.manualInput: (_) => const ManualInputScreen(),
};
