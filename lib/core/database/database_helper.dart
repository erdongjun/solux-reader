import 'package:sqflite/sqflite.dart';
import 'app_database.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Future<Database?> get db async {
    if (kIsWeb) return null;
    return await AppDatabase.instance.database;
  }

  Future<int> insert(String table, Map<String, dynamic> data) async {
    if (kIsWeb) return 0;
    final database = await db;
    return await database!.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    if (kIsWeb) return [];
    final database = await db;
    return await database!.query(
      table,
      distinct: distinct,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      groupBy: groupBy,
      having: having,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    if (kIsWeb) return 0;
    final database = await db;
    return await database!.update(
      table,
      values,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    if (kIsWeb) return 0;
    final database = await db;
    return await database!.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<void> execute(String sql, [List<Object?>? arguments]) async {
    if (kIsWeb) return;
    final database = await db;
    await database!.execute(sql, arguments);
  }

  Future<void> close() async {
    if (kIsWeb) return;
    await AppDatabase.instance.close();
  }
}
