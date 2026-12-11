import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';

/**
 * RDB 单例管理器。
 *
 * 每次初始化检查表结构；已有业务数据不会被重置。
 * 任务、笔记、专注记录和每日目标统一使用同一个本地数据库。
 */
export class DatabaseManager {
  private static store: relationalStore.RdbStore | null = null;
  private static initPromise: Promise<void> | null = null;

  static initialize(context: common.UIAbilityContext): Promise<void> {
    if (DatabaseManager.initPromise !== null) {
      return DatabaseManager.initPromise;
    }
    DatabaseManager.initPromise = DatabaseManager.openAndPrepare(context);
    return DatabaseManager.initPromise;
  }

  private static async openAndPrepare(context: common.UIAbilityContext): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: 'studyflow.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };

    const db = await relationalStore.getRdbStore(context, config);
    DatabaseManager.store = db;

    await db.executeSql(
      'CREATE TABLE IF NOT EXISTS tasks (' +
      'id TEXT PRIMARY KEY NOT NULL, ' +
      'title TEXT NOT NULL, ' +
      'subject TEXT NOT NULL DEFAULT \'\', ' +
      'priority TEXT NOT NULL DEFAULT \'普通\', ' +
      'status TEXT NOT NULL DEFAULT \'待完成\', ' +
      'due_at TEXT NOT NULL DEFAULT \'\', ' +
      'description TEXT NOT NULL DEFAULT \'\', ' +
      'created_at INTEGER NOT NULL, ' +
      'updated_at INTEGER NOT NULL)'
    );

    await db.executeSql(
      'CREATE INDEX IF NOT EXISTS idx_tasks_status ON tasks(status)'
    );

    await db.executeSql(
      'CREATE TABLE IF NOT EXISTS notes (' +
      'id TEXT PRIMARY KEY NOT NULL, ' +
      'title TEXT NOT NULL, ' +
      'content TEXT NOT NULL DEFAULT \'\', ' +
      'category TEXT NOT NULL DEFAULT \'未分类\', ' +
      'tags TEXT NOT NULL DEFAULT \'\', ' +
      'created_at INTEGER NOT NULL, ' +
      'updated_at INTEGER NOT NULL)'
    );

    await db.executeSql(
      'CREATE INDEX IF NOT EXISTS idx_notes_updated_at ON notes(updated_at)'
    );

    await db.executeSql(
      'CREATE TABLE IF NOT EXISTS focus_sessions (' +
      'id TEXT PRIMARY KEY NOT NULL, ' +
      'task_id TEXT NOT NULL DEFAULT \'\', ' +
      'start_at INTEGER NOT NULL, ' +
      'end_at INTEGER NOT NULL, ' +
      'duration_minutes INTEGER NOT NULL, ' +
      'mode TEXT NOT NULL DEFAULT \'focus\', ' +
      'completed INTEGER NOT NULL DEFAULT 0)'
    );

    await db.executeSql(
      'CREATE TABLE IF NOT EXISTS study_goals (' +
      'id TEXT PRIMARY KEY NOT NULL, ' +
      'goal_date TEXT NOT NULL UNIQUE, ' +
      'target_minutes INTEGER NOT NULL)'
    );

    // Do not reinsert demo data when users intentionally empty a table.
  }

  static async getStore(): Promise<relationalStore.RdbStore> {
    const init = DatabaseManager.initPromise;
    if (init === null) {
      throw new Error('DatabaseManager has not been initialized.');
    }

    await init;

    const db = DatabaseManager.store;
    if (db === null) {
      throw new Error('RDB store is unavailable.');
    }
    return db;
  }
}
