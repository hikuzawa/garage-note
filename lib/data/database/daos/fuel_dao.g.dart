// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fuel_dao.dart';

// ignore_for_file: type=lint
mixin _$FuelDaoMixin on DatabaseAccessor<AppDatabase> {
  $VehiclesTable get vehicles => attachedDatabase.vehicles;
  $FuelRecordsTable get fuelRecords => attachedDatabase.fuelRecords;
  FuelDaoManager get managers => FuelDaoManager(this);
}

class FuelDaoManager {
  final _$FuelDaoMixin _db;
  FuelDaoManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db.attachedDatabase, _db.vehicles);
  $$FuelRecordsTableTableManager get fuelRecords =>
      $$FuelRecordsTableTableManager(_db.attachedDatabase, _db.fuelRecords);
}
