import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN: number = 0x0000;
const TAG: string = 'StudyFlow';

/**
 * StudyFlow 应用入口 Ability。
 *
 * 第一阶段只负责创建主窗口并加载首页。
 * 后续阶段再在 ViewModel / Service 层初始化业务能力，
 * 避免把数据库、网络和页面业务逻辑堆积在 Ability 中。
 */
export default class EntryAbility extends UIAbility {
  onWindowStageCreate(windowStage: window.WindowStage): void {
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
