// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_event_dao.dart';

// ignore_for_file: type=lint
mixin _$LegalEventDaoMixin on DatabaseAccessor<AppDatabase> {
  $VehiclesTable get vehicles => attachedDatabase.vehicles;
  $LegalEventsTable get legalEvents => attachedDatabase.legalEvents;
  LegalEventDaoManager get managers => LegalEventDaoManager(this);
}

class LegalEventDaoManager {
  final _$LegalEventDaoMixin _db;
  LegalEventDaoManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db.attachedDatabase, _db.vehicles);
  $$LegalEventsTableTableManager get legalEvents =>
      $$LegalEventsTableTableManager(_db.attachedDatabase, _db.legalEvents);
}
