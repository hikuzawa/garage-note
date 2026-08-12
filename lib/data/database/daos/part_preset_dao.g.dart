// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'part_preset_dao.dart';

// ignore_for_file: type=lint
mixin _$PartPresetDaoMixin on DatabaseAccessor<AppDatabase> {
  $VehiclesTable get vehicles => attachedDatabase.vehicles;
  $MaintenanceItemsTable get maintenanceItems =>
      attachedDatabase.maintenanceItems;
  $PartPresetsTable get partPresets => attachedDatabase.partPresets;
  PartPresetDaoManager get managers => PartPresetDaoManager(this);
}

class PartPresetDaoManager {
  final _$PartPresetDaoMixin _db;
  PartPresetDaoManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db.attachedDatabase, _db.vehicles);
  $$MaintenanceItemsTableTableManager get maintenanceItems =>
      $$MaintenanceItemsTableTableManager(
        _db.attachedDatabase,
        _db.maintenanceItems,
      );
  $$PartPresetsTableTableManager get partPresets =>
      $$PartPresetsTableTableManager(_db.attachedDatabase, _db.partPresets);
}
