import 'dart:convert';

import 'package:checkly/core/error/exceptions.dart';
import 'package:checkly/features/entries/data/models/entry_model.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

abstract class EntryLocalDataSource {
  Future<List<EntryModel>> getAll();
  Future<void> upsert(EntryModel entry);
  Future<void> delete(String id);
}

/// SQLite. Everything stays on the device (100% offline).
class EntryLocalDataSourceImpl implements EntryLocalDataSource {
  Database? _db;

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'checklists.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE entries(
          id TEXT PRIMARY KEY,
          status TEXT NOT NULL,
          updated_at INTEGER NOT NULL,
          data TEXT NOT NULL
        )'''),
    );
  }

  Future<Database> get _database async => _db ??= await _open();

  @override
  Future<List<EntryModel>> getAll() async {
    try {
      final db = await _database;
      final rows = await db.query('entries', orderBy: 'updated_at DESC');
      return rows
          .map((r) => EntryModel.fromJson(jsonDecode(r['data'] as String) as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw StorageException('Lecture impossible : $e');
    }
  }

  @override
  Future<void> upsert(EntryModel entry) async {
    try {
      final db = await _database;
      await db.insert(
        'entries',
        {
          'id': entry.id,
          'status': entry.status.name,
          'updated_at': entry.updatedAt.millisecondsSinceEpoch,
          'data': jsonEncode(entry.toJson()),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw StorageException('Enregistrement impossible : $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final db = await _database;
      await db.delete('entries', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw StorageException('Suppression impossible : $e');
    }
  }
}
