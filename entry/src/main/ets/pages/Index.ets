
import { RoutePayload } from '../models/RoutePayload';
import { HomePage } from './HomePage';
import { PlanPage } from './PlanPage';
import { FocusPage } from './FocusPage';
import { NotesPage } from './NotesPage';
import { InsightsPage } from './InsightsPage';
import { FeatureDetailPage } from './FeatureDetailPage';

/** 主导航由 selectedIndex 管理；二级页面由 Navigation/NavPathStack 管理。 */
@Entry
@Component
struct Index {
  @Provide('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  @State selectedIndex: number = 0;

  @Builder
  tabItem(index: number, title: string, symbol: string) {
    Column() {
      Text(symbol)
        .fontSize(21)
        .fontColor(this.selectedIndex === index ? '#A99FFF' : '#8291AD')
        .fontWeight(FontWeight.Medium)
      Text(title)
        .fontSize(10)
        .fontColor(this.selectedIndex === index ? '#E7E3FF' : '#8795AF')
        .fontWeight(this.selectedIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .margin({ top: 4 })
      Row()
        .width(16)
        .height(3)
        .backgroundColor(this.selectedIndex === index ? '#8F83FF' : '#111A2B')
        .borderRadius(3)
        .margin({ top: 4 })
    }
    .width('20%')
    .height(68)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => { this.selectedIndex = index; })
  }

  @Builder
  pageMap(name: string, param: Object) {
    if (name === 'TaskDetail') {
      FeatureDetailPage({
        pageType: '学习任务',
        recordId: (param as RoutePayload).id,
        title: (param as RoutePayload).title,
        subtitle: (param as RoutePayload).subtitle,
        description: (param as RoutePayload).description
      });
    } else if (name === 'NoteDetail') {
      FeatureDetailPage({
        pageType: '知识笔记',
        recordId: (param as RoutePayload).id,
        title: (param as RoutePayload).title,
        subtitle: (param as RoutePayload).subtitle,
        description: (param as RoutePayload).description
      });
    } else if (name === 'Settings') {
      FeatureDetailPage({
        pageType: '个人设置',
        recordId: 'SETTINGS',
        title: '个人设置',
        subtitle: 'StudyFlow 偏好设置',
        description: '设置页面路由已正常打开。后续阶段将加入每日目标、专注时长、主题和提醒配置。'
      });
    } else {
      FeatureDetailPage({
        pageType: '页面',
        recordId: 'UNKNOWN',
        title: '页面不存在',
        subtitle: name,
        description: '当前路由没有对应的页面映射，请检查路由名称。'
      });
    }
  }

  build() {
    Navigation(this.navPathStack) {
      Column() {
        Stack() {
          if (this.selectedIndex === 0) {
            HomePage({ onSwitchTab: (index: number) => { this.selectedIndex = index; } });
          } else if (this.selectedIndex === 1) {
            PlanPage();
          } else if (this.selectedIndex === 2) {
            FocusPage({ onSwitchTab: (index: number) => { this.selectedIndex = index; } });
          } else if (this.selectedIndex === 3) {
            NotesPage();
          } else {
            InsightsPage();
          }
        }
        .layoutWeight(1)
        .width('100%')

        Row() {
          this.tabItem(0, '首页', '⌂');
          this.tabItem(1, '计划', '▤');
          this.tabItem(2, '专注', '◉');
          this.tabItem(3, '笔记', '▧');
          this.tabItem(4, '分析', '⌁');
        }
        .width('100%')
        .height(72)
        .backgroundColor('#111A2B')
        .border({ width: { top: 1 }, color: '#26334B' })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#0B1020')
    }
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .navDestination(this.pageMap)
    .width('100%')
    .height('100%')
  }
}
