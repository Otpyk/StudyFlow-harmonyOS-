import { DatabaseManager } from '../database/DatabaseManager';
import { FocusSession } from '../../models/FocusSession';

export class FocusRepository {
  /** Idempotent retry: the same session ID must never create a second record. */
  static async save(session: FocusSession): Promise<void> {
    const db = await DatabaseManager.getStore();
    await db.executeSql(
      'INSERT OR IGNORE INTO focus_sessions (id, task_id, start_at, end_at, duration_minutes, mode, completed) ' +
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [session.id, session.taskId, session.startAt, session.endAt, session.durationMinutes,
        'focus', session.completed ? 1 : 0]
    );
  }

  static async getRecent(): Promise<FocusSession[]> {
    const db = await DatabaseManager.getStore();
    const result = await db.querySql(
      'SELECT f.id, f.task_id, f.start_at, f.end_at, f.duration_minutes, f.completed, ' +
      'COALESCE(t.title, \'\') AS task_title FROM focus_sessions f ' +
      'LEFT JOIN tasks t ON f.task_id = t.id WHERE f.mode = ? ORDER BY f.end_at DESC LIMIT 20', ['focus']);
    const sessions: FocusSession[] = [];
    try {
      while (result.goToNextRow()) {
        sessions.push(new FocusSession(
          result.getString(result.getColumnIndex('id')),
          result.getString(result.getColumnIndex('task_id')),
          result.getString(result.getColumnIndex('task_title')),
          result.getLong(result.getColumnIndex('start_at')),
          result.getLong(result.getColumnIndex('end_at')),
          result.getLong(result.getColumnIndex('duration_minutes')),
          result.getLong(result.getColumnIndex('completed')) === 1
        ));
      }
    } finally {
      result.close();
    }
    return sessions;
  }

  /** Minutes of sessions ending within the half-open interval [startAt, endAt). */
  static async totalMinutes(startAt: number, endAt: number): Promise<number> {
    const db = await DatabaseManager.getStore();
    const result = await db.querySql(
      'SELECT COALESCE(SUM(duration_minutes), 0) AS total FROM focus_sessions ' +
      'WHERE mode = ? AND end_at >= ? AND end_at < ?', ['focus', startAt, endAt]);
    try {
      if (result.goToNextRow()) {
        return result.getLong(result.getColumnIndex('total'));
      }
      return 0;
    } finally {
      result.close();
    }
  }

  static async todayMinutes(): Promise<number> {
    const today = new Date();
    const start = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    const end = new Date(today.getFullYear(), today.getMonth(), today.getDate() + 1);
    return await FocusRepository.totalMinutes(start.getTime(), end.getTime());
  }
}
