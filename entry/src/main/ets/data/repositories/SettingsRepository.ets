import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';

/**
 * 轻量配置持久化。
 * Preferences 用于每日目标和主题等 KV 设置，不替代 RDB 业务数据。
 */
export class SettingsRepository {
  private static settings: preferences.Preferences | null = null;

  static initialize(context: common.UIAbilityContext): void {
    if (SettingsRepository.settings !== null) {
      return;
    }
    const options: preferences.Options = {
      name: 'studyflow_settings'
    };
    SettingsRepository.settings = preferences.getPreferencesSync(context, options);
  }

  private static getStore(): preferences.Preferences {
    const store = SettingsRepository.settings;
    if (store === null) {
      throw new Error('SettingsRepository has not been initialized.');
    }
    return store;
  }

  static getDailyGoalMinutes(): number {
    const value = SettingsRepository.getStore().getSync('dailyGoalMinutes', 120);
    return value as number;
  }

  static async setDailyGoalMinutes(minutes: number): Promise<void> {
    const store = SettingsRepository.getStore();
    store.putSync('dailyGoalMinutes', minutes);
    await store.flush();
  }

  static getTheme(): string {
    const value = SettingsRepository.getStore().getSync('theme', 'dark');
    return value as string;
  }

  static async setTheme(theme: string): Promise<void> {
    const store = SettingsRepository.getStore();
    store.putSync('theme', theme);
    await store.flush();
  }
}
