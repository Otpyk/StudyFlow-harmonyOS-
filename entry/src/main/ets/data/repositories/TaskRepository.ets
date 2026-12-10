import { DatabaseManager } from '../database/DatabaseManager';
import { StudyTask } from '../../models/StudyTask';

/**
 * 任务数据访问层。
 * 所有 SQL 均使用参数占位符，避免将用户输入拼接进 SQL。
 */
export class TaskRepository {
  static async getAll(): Promise<StudyTask[]> {
    const db = await DatabaseManager.getStore();
    const result = await db.querySql(
      'SELECT id, title, subject, priority, status, due_at, description, created_at, updated_at ' +
      'FROM tasks ORDER BY updated_at DESC'
    );

    const tasks: StudyTask[] = [];
    try {
      while (result.goToNextRow()) {
        tasks.push(new StudyTask(
          result.getString(result.getColumnIndex('id')),
          result.getString(result.getColumnIndex('title')),
          result.getString(result.getColumnIndex('subject')),
          result.getString(result.getColumnIndex('priority')),
          result.getString(result.getColumnIndex('status')),
          result.getString(result.getColumnIndex('due_at')),
          result.getString(result.getColumnIndex('description')),
          result.getLong(result.getColumnIndex('created_at')),
          result.getLong(result.getColumnIndex('updated_at'))
        ));
      }
    } finally {
      result.close();
    }
    return tasks;
  }

  static async create(task: StudyTask): Promise<void> {
    const db = await DatabaseManager.getStore();
    await db.executeSql(
      'INSERT INTO tasks ' +
      '(id, title, subject, priority, status, due_at, description, created_at, updated_at) ' +
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        task.id,
        task.title,
        task.subject,
        task.priority,
        task.status,
        task.dueAt,
        task.description,
        task.createdAt,
        task.updatedAt
      ]
    );
  }

  static async update(task: StudyTask): Promise<void> {
    const db = await DatabaseManager.getStore();
    await db.executeSql(
      'UPDATE tasks SET title = ?, subject = ?, priority = ?, status = ?, ' +
      'due_at = ?, description = ?, updated_at = ? WHERE id = ?',
      [
        task.title,
        task.subject,
        task.priority,
        task.status,
        task.dueAt,
        task.description,
        task.updatedAt,
        task.id
      ]
    );
  }

  static async delete(id: string): Promise<void> {
    const db = await DatabaseManager.getStore();
    await db.executeSql('DELETE FROM tasks WHERE id = ?', [id]);
  }

  static async updateStatus(id: string, status: string): Promise<void> {
    const db = await DatabaseManager.getStore();
    await db.executeSql(
      'UPDATE tasks SET status = ?, updated_at = ? WHERE id = ?',
      [status, Date.now(), id]
    );
  }
}
