import 'package:ironlog/data/database_helper.dart';
import 'package:ironlog/data/models/tag.dart';

class TagRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insert(Tag tag) async {
    final db = await dbHelper.database;
    return await db.insert('tags', {'name': tag.name});
  }

  Future<List<Tag>> getAll() async {
    final db = await dbHelper.database;
    final result = await db.query('tags');
    return result.map((json) => Tag(
      id: json['id'] as int,
      name: json['name'] as String,
    )).toList();
  }

  Future<int> update(Tag tag) async {
    final db = await dbHelper.database;
    return await db.update(
      'tags',
      {'name': tag.name},
      where: 'id = ?',
      whereArgs: [tag.id],
    );
  }

  Future<int> delete(Tag tag) async {
    final db = await dbHelper.database;
    return await db.delete('tags', where: 'id = ?', whereArgs: [tag.id]);
  }
}