/// 画面パス。文字列の直書きを避けるためここに集約する。
abstract final class Routes {
  static const dashboard = '/';
  static const fuel = '/fuel';
  static const maintenance = '/maintenance';
  static const costs = '/costs';
  static const settings = '/settings';

  static const vehicles = '/vehicles';
  static const vehicleNew = '/vehicles/new';
  static String vehicleDetail(String id) => '/vehicles/$id';
  static String vehicleEdit(String id) => '/vehicles/$id/edit';
  static String vehiclePartSpec(String id) => '/vehicles/$id/parts';
  static String vehicleKarte(String id) => '/vehicles/$id/karte';
  static String vehicleIconStudio(String id) => '/vehicles/$id/icon';
  static const vehicleImport = '/import';

  static const fuelNew = '/fuel/new';
  static String fuelEdit(String id) => '/fuel/edit/$id';
  static const fuelChart = '/fuel/chart';

  static const maintenanceItems = '/maintenance/items';
  static String maintenanceItemEdit(String id) => '/maintenance/items/$id';
  static const maintenanceRecords = '/maintenance/records';
  static const maintenanceRecordNew = '/maintenance/records/new';
  static String maintenanceRecordEdit(String id) =>
      '/maintenance/records/$id';

  static const reminders = '/reminders';
  static String reminderEdit(String id) => '/reminders/$id';

  static const expenseNew = '/costs/expenses/new';
  static String expenseEdit(String id) => '/costs/expenses/$id';

  static const parts = '/parts';
  static const obd = '/obd';
  static const notificationSettings = '/settings/notifications';
  static const dataSettings = '/settings/data';
  static const about = '/settings/about';
}
