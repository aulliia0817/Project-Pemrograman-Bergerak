import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/local_db.dart';
import 'features/budgeting/budgeting_routes.dart';
import 'features/budgeting/trip_controller.dart';
import 'features/home/home_routes.dart';
import 'features/split_bill/split_bill_controller.dart';
import 'features/split_bill/split_bill_routes.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDb.init();
  await SplitBillController.instance.restore();
  await TripController.instance.restore();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const SplitMateApp());
}

class SplitMateApp extends StatelessWidget {
  const SplitMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SplitMate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.brandPrimary,
          primary: AppColors.brandPrimary,
          surface: AppColors.white,
        ),
        textTheme: GoogleFonts.interTextTheme(),
        splashColor: AppColors.brandSubtle,
        highlightColor: Colors.transparent,
      ),
      initialRoute: '/',
      routes: {
        ...homeRoutes,
        ...splitBillRoutes,
        ...budgetingRoutes,
      },
    );
  }
}
