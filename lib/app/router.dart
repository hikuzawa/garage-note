import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/app_l10n.dart';
import '../features/costs/cost_screen.dart';
import '../features/costs/expense_form_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/fuel/fuel_chart_screen.dart';
import '../features/fuel/fuel_form_screen.dart';
import '../features/fuel/fuel_list_screen.dart';
import '../features/maintenance/maintenance_items_screen.dart';
import '../features/maintenance/maintenance_record_form_screen.dart';
import '../features/maintenance/maintenance_screen.dart';
import '../features/obd/obd_screen.dart';
import '../features/reminders/reminders_screen.dart';
import '../features/settings/data_settings_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/synergy/kuruma_karte_screen.dart';
import '../features/vehicles/part_spec_screen.dart';
import '../features/vehicles/vehicle_detail_screen.dart';
import '../features/vehicles/vehicle_form_screen.dart';
import '../features/vehicles/vehicle_icon_studio_screen.dart';
import '../features/vehicles/vehicle_list_screen.dart';
import 'providers.dart';
import 'routes.dart';
import 'shell.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// 車両 id を必要とする画面のための、現在選択中の車両を渡すラッパー。
///
/// 車両が無い状態でこれらの画面に来ることは通常ないが、
/// ディープリンクや車両削除直後に起こりうるので明示的に処理する。
class _WithCurrentVehicle extends ConsumerWidget {
  const _WithCurrentVehicle({required this.builder});

  final Widget Function(String vehicleId) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(currentVehicleIdProvider);
    if (id == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(context.l10n.t('先に車両を登録してください', 'Please register a vehicle first')),
        ),
      );
    }
    return builder(id);
  }
}

GoRouter createRouter() => GoRouter(
  navigatorKey: _rootKey,
  initialLocation: Routes.dashboard,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.dashboard,
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.fuel,
              builder: (context, state) => const FuelListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.maintenance,
              builder: (context, state) => const MaintenanceScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.costs,
              builder: (context, state) => const CostScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),

    // 以下はシェルの上に全画面で重なる。ボトムナビは隠れる。
    GoRoute(
      path: Routes.vehicles,
      builder: (context, state) => const VehicleListScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => VehicleFormScreen(
            initialKarteSlug: state.uri.queryParameters['karte'],
          ),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              VehicleDetailScreen(vehicleId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  VehicleFormScreen(vehicleId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'parts',
              builder: (context, state) =>
                  PartSpecScreen(vehicleId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'karte',
              builder: (context, state) =>
                  KurumaKarteScreen(vehicleId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'icon',
              builder: (context, state) => VehicleIconStudioScreen(
                vehicleId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: Routes.vehicleImport,
      redirect: (context, state) {
        final slug = state.uri.queryParameters['slug'];
        if (slug == null || slug.isEmpty) return Routes.vehicleNew;
        return '${Routes.vehicleNew}?karte=${Uri.encodeQueryComponent(slug)}';
      },
    ),
    GoRoute(
      path: Routes.fuelNew,
      builder: (context, state) => _WithCurrentVehicle(
        builder: (id) => FuelFormScreen(vehicleId: id),
      ),
    ),
    GoRoute(
      path: '/fuel/edit/:id',
      builder: (context, state) => _WithCurrentVehicle(
        builder: (vehicleId) => FuelFormScreen(
          vehicleId: vehicleId,
          recordId: state.pathParameters['id'],
        ),
      ),
    ),
    GoRoute(
      path: Routes.fuelChart,
      builder: (context, state) => _WithCurrentVehicle(
        builder: (id) => FuelChartScreen(vehicleId: id),
      ),
    ),
    GoRoute(
      path: Routes.maintenanceItems,
      builder: (context, state) => _WithCurrentVehicle(
        builder: (id) => MaintenanceItemsScreen(vehicleId: id),
      ),
    ),
    GoRoute(
      path: Routes.maintenanceRecordNew,
      builder: (context, state) => _WithCurrentVehicle(
        builder: (id) => MaintenanceRecordFormScreen(vehicleId: id),
      ),
    ),
    GoRoute(
      path: '/maintenance/records/:id',
      builder: (context, state) => _WithCurrentVehicle(
        builder: (vehicleId) => MaintenanceRecordFormScreen(
          vehicleId: vehicleId,
          recordId: state.pathParameters['id'],
        ),
      ),
    ),
    GoRoute(
      path: Routes.reminders,
      builder: (context, state) => const RemindersScreen(),
    ),
    GoRoute(
      path: Routes.expenseNew,
      builder: (context, state) => _WithCurrentVehicle(
        builder: (id) => ExpenseFormScreen(vehicleId: id),
      ),
    ),
    GoRoute(
      path: '/costs/expenses/:id',
      builder: (context, state) => _WithCurrentVehicle(
        builder: (vehicleId) => ExpenseFormScreen(
          vehicleId: vehicleId,
          expenseId: state.pathParameters['id'],
        ),
      ),
    ),
    GoRoute(
      path: Routes.dataSettings,
      builder: (context, state) => const DataSettingsScreen(),
    ),
    GoRoute(
      path: Routes.obd,
      builder: (context, state) => _WithCurrentVehicle(
        builder: (id) => ObdScreen(vehicleId: id),
      ),
    ),
  ],
);
