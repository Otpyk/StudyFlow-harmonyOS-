import { DatabaseManager } from '../database/DatabaseManager';
import { StudyNote } from '../../models/StudyNote';

/**
 * 笔记数据访问层。
 */
export class NoteRepository {
  static async getAll(): Promise<StudyNote[]> {
    const db = await DatabaseManager.getStore();
    const result = await db.querySql(
      'SELECT id, title, content, category, tags, created_at, updated_at ' +
      'FROM notes ORDER BY updated_at DESC'
    );

    const notes: StudyNote[] = [];
    try {
      while (result.goToNextRow()) {
        notes.push(new StudyNote(
          result.getString(result.getColumnIndex('id')),
          result.getString(result.getColumnIndex('title')),
          result.getString(result.getColumnIndex('content')),
          result.getString(result.getColumnIndex('category')),
          result.getString(result.getColumnIndex('tags')),
          result.getLong(result.getColumnIndex('created_at')),
          result.getLong(result.getColumnIndex('updated_at'))
        ));
      }
    } finally {
      result.close();
    }
    return notes;
  }

  static async create(note: StudyNote): Promise<void> {
    const db = await DatabaseManager.getStore();
    await db.executeSql(
      'INSERT INTO notes (id, title, content, category, tags, created_at, updated_at) ' +
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        note.id,
        note.title,
        note.content,
        note.category,
        note.tags,
        note.createdAt,
        note.updatedAt
      ]
    );
  }

  static async update(note: StudyNote): Promise<void> {
    const db = await DatabaseManager.getStore();
    await db.executeSql(
      'UPDATE notes SET title = ?, content = ?, category = ?, tags = ?, updated_at = ? WHERE id = ?',
      [
        note.title,
        note.content,
        note.category,
        note.tags,
        note.updatedAt,
        note.id
      ]
    );
  }

  static async delete(id: string): Promise<void> {
    const db = await DatabaseManager.getStore();
    await db.executeSql('DELETE FROM notes WHERE id = ?', [id]);
  }
}
