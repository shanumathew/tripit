import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripit/database/hive_database.dart';
import 'package:tripit/services/trip_provider.dart';
import 'package:tripit/utils/index.dart';
import 'package:tripit/screens/home_screen.dart';
import 'package:tripit/screens/sample_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveDatabase.init();

  // Load sample data if no trips exist
  if (HiveDatabase.getTripsBox().isEmpty) {
    await loadSampleData();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TripProvider(),
      child: MaterialApp(
        title: 'TripIT',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          primaryColor: AppColors.primary,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          scaffoldBackgroundColor: AppColors.background,
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: AppColors.primary,
          ),
          textTheme: const TextTheme(
            headlineSmall: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            titleLarge: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            bodyMedium: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
