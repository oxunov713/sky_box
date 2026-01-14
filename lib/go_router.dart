import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skybox/ui/landing_page.dart';
import 'package:skybox/ui/orders_page.dart';

import 'ui/home_page.dart';
import 'ui/all_lockers_page.dart';
import 'ui/occupied_lockers_page.dart';
import 'ui/premium_lockers_page.dart';
import 'ui/help_page.dart';
import 'ui/locker_page.dart';
import 'ui/support_messages_page.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return HomePage(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          name: 'landing',
          builder: (context, state) => const LandingPage(),
        ),

        // GoRoute(
        //   path: '/statistika',
        //   name: 'statistika',
        //   builder: (context, state) => const DashboardPage(),
        // ),
        GoRoute(
          path: '/all-lockers',
          name: 'allLockers',
          builder: (context, state) => const AllLockersPage(),
        ),
        GoRoute(
          path: '/occupied-lockers',
          name: 'occupiedLockers',
          builder: (context, state) => const OccupiedLockersPage(),
        ),
        GoRoute(
          path: '/premium-lockers',
          name: 'premiumLockers',
          builder: (context, state) => const PremiumLockersPage(),
        ),
        GoRoute(
          path: '/orders_page',
          name: 'ordersPage',
          builder: (context, state) => const OrdersPage(),
        ),
        // GoRoute(
        //   path: '/subscription_page',
        //   name: 'subscriptionPage',
        //   builder: (context, state) => const SubscriptionPage(),
        // ),
        // GoRoute(
        //   path: '/settings',
        //   name: 'settings',
        //   builder: (context, state) => const SettingsPage(),
        // ),
        GoRoute(
          path: '/help',
          name: 'help',
          builder: (context, state) => const HelpPage(),
        ),
        GoRoute(
          path: '/support',
          name: 'support',
          builder: (context, state) => const SendMessagePage(),
        ),
      ],
    ),
    GoRoute(
      path: '/locker/:lockerId',
      name: 'locker',
      builder: (context, state) {
        final lockerId = state.pathParameters['lockerId'] ?? '';
        return LockerPage(lockerId: lockerId);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Sahifa topilmadi',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Route: ${state.uri.path}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  ),
);
