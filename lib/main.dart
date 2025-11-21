import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/add_plan_screen.dart';
import 'screens/view_plan_screen.dart';
import 'screens/manage_food_screen.dart';

void main() {
  runApp(const Assignment3App());
}

class Assignment3App extends StatelessWidget {
  const Assignment3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Ordering App',
      debugShowCheckedModeBanner: false,

      // Global theme for entire app
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          elevation: 4,
          centerTitle: true,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
      ),

      // Main starting screen
      home: const HomeScreen(),

      // Named routes (optional but clean)
      routes: {
        '/addPlan': (context) => const AddPlanScreen(),
        '/viewPlan': (context) => const ViewPlanScreen(),
        '/manageFood': (context) => const ManageFoodScreen(),
      },
    );
  }
}
