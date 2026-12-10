import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';

/**
 * RDB 单例管理器。
 *
 * 所有表结构只在应用首次初始化时创建。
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

    await DatabaseManager.seedDemoData(db);
  }

  private static async countRows(
    db: relationalStore.RdbStore,
    tableName: string
  ): Promise<number> {
    const result = await db.querySql('SELECT COUNT(*) AS total FROM ' + tableName);
    try {
      if (result.goToNextRow()) {
        return result.getLong(result.getColumnIndex('total'));
      }
      return 0;
    } finally {
      result.close();
    }
  }

  private static async seedDemoData(db: relationalStore.RdbStore): Promise<void> {
    const taskCount = await DatabaseManager.countRows(db, 'tasks');
    if (taskCount === 0) {
      const now = Date.now();
      await db.executeSql(
        'INSERT INTO tasks ' +
        '(id, title, subject, priority, status, due_at, description, created_at, updated_at) ' +
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          'TASK-001',
          '机器学习基础复习',
          '专业课程',
          '高优先级',
          '待完成',
          '今天 20:00',
          '复习监督学习、无监督学习、模型训练与评估的基础知识。',
          now,
          now
        ]
      );
      await db.executeSql(
        'INSERT INTO tasks ' +
        '(id, title, subject, priority, status, due_at, description, created_at, updated_at) ' +
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          'TASK-002',
          '鸿蒙开发实验整理',
          '移动互联网开发',
          '中优先级',
          '进行中',
          '今天 21:00',
          '整理 Stage 模型、ArkTS 页面路由和组件状态管理相关内容。',
          now,
          now
        ]
      );
      await db.executeSql(
        'INSERT INTO tasks ' +
        '(id, title, subject, priority, status, due_at, description, created_at, updated_at) ' +
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          'TASK-003',
          '数据结构算法回顾',
          '专业基础课',
          '普通',
          '待完成',
          '明天 10:00',
          '回顾图的遍历、最短路径以及最小生成树算法。',
          now,
          now
        ]
      );
    }

    const noteCount = await DatabaseManager.countRows(db, 'notes');
    if (noteCount === 0) {
      const now = Date.now();
      await db.executeSql(
        'INSERT INTO notes (id, title, content, category, tags, created_at, updated_at) ' +
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          'NOTE-001',
          '神经网络基础概念',
          '神经网络由输入层、隐藏层和输出层构成，通过前向传播计算结果，并利用反向传播更新权重。',
          '机器学习',
          '神经网络,机器学习',
          now,
          now
        ]
      );
      await db.executeSql(
        'INSERT INTO notes (id, title, content, category, tags, created_at, updated_at) ' +
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          'NOTE-002',
          'HarmonyOS Stage 模型',
          'Stage 模型以 AbilityStage、UIAbility、WindowStage 等组件组织应用，适合现代多设备应用开发。',
          '鸿蒙开发',
          'HarmonyOS,Stage,ArkTS',
          now,
          now
        ]
      );
    }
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
