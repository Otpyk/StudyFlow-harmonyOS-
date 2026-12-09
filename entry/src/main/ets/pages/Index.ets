/**
 * StudyFlow（拾光）第一阶段首页。
 *
 * 当前页面是工程初始化用的静态 UI 骨架。
 * 第二阶段会拆分为 Dashboard 页面、可复用卡片组件和底部导航组件。
 */
@Entry
@Component
struct Index {
  build() {
    Scroll() {
      Column() {
        // 顶部品牌区
        Row() {
          Column() {
            Text('STUDYFLOW')
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor('#9BAAC8')

            Text('拾光')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .margin({ top: 3 })
          }

          Blank()

          Text('PHASE 01')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor('#C8C1FF')
            .backgroundColor('#29264D')
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .borderRadius(20)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 欢迎文案
        Column() {
          Text('让每一份专注，')
            .fontSize(29)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')

          Text('都有迹可循。')
            .fontSize(29)
            .fontWeight(FontWeight.Bold)
            .fontColor('#8F83FF')
            .margin({ top: 2 })

          Text('把计划变成行动，把努力沉淀为成长。')
            .fontSize(13)
            .fontColor('#AAB6CF')
            .margin({ top: 14 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 38, bottom: 28 })

        // 今日概览卡片
        Column() {
          Row() {
            Text('TODAY OVERVIEW')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor('#AEBBDD')

            Blank()

            Text('今日概览')
              .fontSize(12)
              .fontColor('#D9E1F4')
          }
          .width('100%')

          Row() {
            Column() {
              Text('0')
                .fontSize(42)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')

              Text('分钟专注')
                .fontSize(12)
                .fontColor('#AAB6CF')
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Column() {
              Text('0%')
                .fontSize(29)
                .fontWeight(FontWeight.Bold)
                .fontColor('#55D8B4')

              Text('目标完成率')
                .fontSize(12)
                .fontColor('#AAB6CF')
                .margin({ top: 7 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .margin({ top: 22, bottom: 18 })

          Row() {
            Row()
              .width('4%')
              .height(7)
              .backgroundColor('#8F83FF')
              .borderRadius(8)
          }
          .width('100%')
          .height(7)
          .backgroundColor('#35415A')
          .borderRadius(8)

          Text('今日目标：120 分钟')
            .fontSize(11)
            .fontColor('#AAB6CF')
            .margin({ top: 12 })
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#18243B')
        .borderRadius(24)

        // 功能模块预览
        Row() {
          Text('EXPLORE')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor('#8F9FBD')

          Blank()

          Text('功能预览')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#E5EAF5')
        }
        .width('100%')
        .margin({ top: 30, bottom: 13 })

        Column() {
          Row() {
            Text('01')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor('#A99FFF')
              .backgroundColor('#302B59')
              .padding(10)
              .borderRadius(12)

            Column() {
              Text('学习计划')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#F4F6FC')

              Text('规划每日任务，记录学习进度')
                .fontSize(11)
                .fontColor('#AAB6CF')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 13 })

            Blank()

            Text('PLAN')
              .fontSize(9)
              .fontColor('#8F9FBD')
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(15)
        .backgroundColor('#141F33')
        .borderRadius(18)

        Column() {
          Row() {
            Text('02')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor('#6BE0C0')
              .backgroundColor('#1D3E3A')
              .padding(10)
              .borderRadius(12)

            Column() {
              Text('专注时刻')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#F4F6FC')

              Text('用番茄钟进入深度学习状态')
                .fontSize(11)
                .fontColor('#AAB6CF')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 13 })

            Blank()

            Text('FOCUS')
              .fontSize(9)
              .fontColor('#8F9FBD')
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(15)
        .backgroundColor('#141F33')
        .borderRadius(18)
        .margin({ top: 10 })

        Column() {
          Row() {
            Text('03')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor('#F1C17D')
              .backgroundColor('#493A2C')
              .padding(10)
              .borderRadius(12)

            Column() {
              Text('知识笔记')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#F4F6FC')

              Text('收集灵感，整理学习成果')
                .fontSize(11)
                .fontColor('#AAB6CF')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 13 })

            Blank()

            Text('NOTES')
              .fontSize(9)
              .fontColor('#8F9FBD')
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(15)
        .backgroundColor('#141F33')
        .borderRadius(18)
        .margin({ top: 10 })

        // 阶段信息
        Column() {
          Text('PROJECT FOUNDATION')
            .fontSize(9)
            .fontWeight(FontWeight.Bold)
            .fontColor('#8F9FBD')

          Text('HarmonyOS 6.0 · API 20 · Stage')
            .fontSize(12)
            .fontColor('#C8D2E6')
            .margin({ top: 8 })

          Text('第一阶段：工程初始化与首页骨架')
            .fontSize(11)
            .fontColor('#8292B0')
            .margin({ top: 5 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 25, bottom: 12 })
      }
      .width('100%')
      .padding({ left: 22, right: 22, top: 28, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0B1020')
  }
}
