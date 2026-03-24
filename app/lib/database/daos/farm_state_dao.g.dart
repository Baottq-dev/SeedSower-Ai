// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'farm_state_dao.dart';

// ignore_for_file: type=lint
mixin _$FarmStateDaoMixin on DatabaseAccessor<AppDatabase> {
  $FarmStateTableTable get farmStateTable => attachedDatabase.farmStateTable;
  $CoinTransactionTableTable get coinTransactionTable =>
      attachedDatabase.coinTransactionTable;
  FarmStateDaoManager get managers => FarmStateDaoManager(this);
}

class FarmStateDaoManager {
  final _$FarmStateDaoMixin _db;
  FarmStateDaoManager(this._db);
  $$FarmStateTableTableTableManager get farmStateTable =>
      $$FarmStateTableTableTableManager(
        _db.attachedDatabase,
        _db.farmStateTable,
      );
  $$CoinTransactionTableTableTableManager get coinTransactionTable =>
      $$CoinTransactionTableTableTableManager(
        _db.attachedDatabase,
        _db.coinTransactionTable,
      );
}
