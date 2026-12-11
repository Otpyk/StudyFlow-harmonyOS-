import { UIAbility } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DatabaseManager } from '../data/database/DatabaseManager';
import { SettingsRepository } from '../data/repositories/SettingsRepository';
import { focusTimer } from '../services/FocusTimerService';

const DOMAIN: number = 0x0000;
const TAG: string = 'StudyFlow';

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(windowStage: window.WindowStage): void {
    try {
      SettingsRepository.initialize(this.context);
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Preferences initialization failed.');
    }

    DatabaseManager.initialize(this.context)
      .then(() => {
        hilog.info(DOMAIN, TAG, 'RDB database initialized.');
        this.loadMainPage(windowStage);
      })
      .catch((error: BusinessError) => {
        hilog.error(
          DOMAIN,
          TAG,
          'RDB initialization failed: %{public}s',
          error.message
        );
        // 数据库初始化失败时仍然加载界面，让页面显示可理解的错误提示，而不是白屏。
        this.loadMainPage(windowStage);
      });
  }

  onForeground(): void {
    focusTimer.refresh();
  }

  private loadMainPage(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (error) => {
      if (error.code) {
        hilog.error(
          DOMAIN,
          TAG,
          'Failed to load the entry page: %{public}s',
          JSON.stringify(error)
        );
        return;
      }
      hilog.info(DOMAIN, TAG, 'StudyFlow entry page loaded.');
    });
  }
}
