// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'obd_dao.dart';

// ignore_for_file: type=lint
mixin _$ObdDaoMixin on DatabaseAccessor<AppDatabase> {
  $VehiclesTable get vehicles => attachedDatabase.vehicles;
  $ObdReadingsTable get obdReadings => attachedDatabase.obdReadings;
  $ObdTroubleCodesTable get obdTroubleCodes => attachedDatabase.obdTroubleCodes;
  ObdDaoManager get managers => ObdDaoManager(this);
}

class ObdDaoManager {
  final _$ObdDaoMixin _db;
  ObdDaoManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db.attachedDatabase, _db.vehicles);
  $$ObdReadingsTableTableManager get obdReadings =>
      $$ObdReadingsTableTableManager(_db.attachedDatabase, _db.obdReadings);
  $$ObdTroubleCodesTableTableManager get obdTroubleCodes =>
      $$ObdTroubleCodesTableTableManager(
        _db.attachedDatabase,
        _db.obdTroubleCodes,
      );
}
