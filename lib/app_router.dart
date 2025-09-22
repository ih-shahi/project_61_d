import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:attendance_manager/supabase_initializer.dart';
import 'package:attendance_manager/pages/auth/sign_in_page.dart';
import 'package:attendance_manager/pages/home/home_page.dart';
import 'package:attendance_manager/pages/manage/batch_section_page.dart';
import 'package:attendance_manager/pages/manage/students_page.dart';
import 'package:attendance_manager/pages/attendance/attendance_page.dart';
import 'package:attendance_manager/pages/attendance/attendance_flow_page.dart';
import 'package:attendance_manager/pages/attendance/attendance_history_page.dart';
import 'package:attendance_manager/pages/marks/marks_page.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/signin',
      builder: (context, state) => const SignInPage(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/manage',
      builder: (context, state) => const BatchSectionPage(),
    ),
    GoRoute(
      path: '/students',
      builder: (context, state) {
        final sectionId = state.uri.queryParameters['sectionId'] ?? '';
        return StudentsPage(sectionId: sectionId);
      },
    ),
    GoRoute(
      path: '/attendance',
      builder: (context, state) => const AttendancePage(),
    ),
    GoRoute(
      path: '/attendance/flow',
      builder: (context, state) {
        final sectionId = state.uri.queryParameters['sectionId'] ?? '';
        return AttendanceFlowPage(sectionId: sectionId);
      },
    ),
    GoRoute(
      path: '/attendance/history',
      builder: (context, state) => const AttendanceHistoryPage(),
    ),
    GoRoute(
      path: '/marks',
      builder: (context, state) => const MarksPage(),
    ),
  ],
  redirect: (context, state) {
    final isLoggedIn = supabase.auth.currentSession != null;
    final isSignInRoute = state.uri.path == '/signin';

    // If not logged in and not on sign in page, redirect to sign in
    if (!isLoggedIn && !isSignInRoute) {
      return '/signin';
    }

    // If logged in and on sign in page, redirect to home
    if (isLoggedIn && isSignInRoute) {
      return '/';
    }

    // No redirect needed
    return null;
  },
);

