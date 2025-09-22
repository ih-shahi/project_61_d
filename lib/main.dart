import 'package:flutter/material.dart';
import 'package:attendance_manager/supabase_initializer.dart';
import 'package:attendance_manager/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseInitializer.initialize();
  
  runApp(const AttendanceManagerApp());
}

class AttendanceManagerApp extends StatelessWidget {
  const AttendanceManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Attendance Manager',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      routerConfig: appRouter,
    );
  }
}