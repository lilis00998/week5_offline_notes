import '../local/note.dart';
import '../local/db.dart';

class NoteRepository {
  final DatabaseHelper _databaseHelper;

  NoteRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  Future<List<Note>> fetchNotes() async {
    final db = await _databaseHelper.database;
    final rows = await db.query('notes', orderBy: 'updated_at DESC');

    return rows.map((row) {
      final dirtyValue = row['dirty'];
      final dirty = dirtyValue is bool
          ? dirtyValue
          : dirtyValue is num
              ? dirtyValue != 0
              : int.tryParse(dirtyValue?.toString() ?? '0') != 0;

      return Note(
        id: (row['id'] as num?)?.toInt(),
        title: row['title']?.toString() ?? '',
        body: row['body']?.toString() ?? '',
        updatedAt: DateTime.tryParse(row['updated_at']?.toString() ?? '') ??
            DateTime.now(),
        dirty: dirty,
      );
    }).toList();
  }

  Future<int> addNote(Note note) async {
    final db = await _databaseHelper.database;

    return db.insert('notes', {
      'title': note.title,
      'body': note.body,
      'updated_at': note.updatedAt.toIso8601String(),
      'dirty': note.dirty ? 1 : 0,
    });
  }

  Future<int> deleteNote(int id) async {
    final db = await _databaseHelper.database;

    return db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countDirty() async {
    final db = await _databaseHelper.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM notes WHERE dirty = 1',
    );

    return (result.first['count'] as num).toInt();
  }

  Future<int> markAllSync() async {
    final db = await _databaseHelper.database;

    return db.update('notes', {'dirty': 0});
  }
}