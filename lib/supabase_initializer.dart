import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseInitializer {
  static const String supabaseUrl = 'https://qimbvoumoddcaaudajik.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFpbWJ2b3Vtb2RkY2FhdWRhamlrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTczNzcxNTUsImV4cCI6MjA3Mjk1MzE1NX0.jk514xli5iHsZFRbBgU7ThfsxJ5K26AQQYjj6L3rJ-g';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }
}

// Global Supabase client instance
SupabaseClient get supabase => Supabase.instance.client;
