/**
 * Index 页面
 * 展示 Kotlin Multiplatform 与 HarmonyOS 的集成
 */
import { kmpNative } from '../ffi/KmpNative';
import hilog from '@ohos.hilog';

@Entry
@Component
struct Index {
  @State message: string = 'Loading...';
  @State platformName: string = '';
  @State statusMessage: string = 'Initializing...';
  @State isSuccess: boolean = false;

  aboutToAppear() {
    // 页面即将出现时调用 Kotlin Native 函数
    this.callKotlinNative();
  }

  /**
   * 调用 Kotlin Native 库中的函数
   * 真实的 FFI 调用，不再是模拟数据！
   */
  callKotlinNative() {
    try {
      hilog.info(0x0001, 'Index', 'Calling Kotlin Native functions...');

      // 1. 获取问候消息（调用 Kotlin: getGreeting()）
      const greeting = kmpNative.getGreeting();
      if (greeting && greeting.length > 0 && !greeting.startsWith('Error')) {
        this.message = greeting;
        hilog.info(0x0001, 'Index', `Greeting: ${greeting}`);
      } else {
        this.message = 'Failed to get greeting';
        hilog.error(0x0001, 'Index', `Failed to get greeting: ${greeting}`);
      }

      // 2. 获取平台名称（调用 Kotlin: getPlatformName()）
      const platform = kmpNative.getPlatformName();
      if (platform && platform.length > 0 && !platform.startsWith('Error')) {
        this.platformName = platform;
        hilog.info(0x0001, 'Index', `Platform: ${platform}`);
      } else {
        this.platformName = 'Failed to get platform name';
        hilog.error(0x0001, 'Index', `Failed to get platform: ${platform}`);
      }

      // 3. 更新状态
      this.isSuccess = true;
      this.statusMessage = '✓ Successfully called Kotlin Native!';

      hilog.info(0x0001, 'Index', 'Kotlin Native functions called successfully');
    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      this.message = `Error: ${errorMsg}`;
      this.platformName = 'N/A';
      this.statusMessage = `✗ Failed: ${errorMsg}`;
      this.isSuccess = false;
      hilog.error(0x0001, 'Index', `Error calling Kotlin Native: ${errorMsg}`);
    }
  }

  build() {
    Column() {
      // 标题
      Text('KMP HarmonyOS MVP')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 40, bottom: 10 })

      // 状态指示器
      Row() {
        Text(this.statusMessage)
          .fontSize(14)
          .fontColor(this.isSuccess ? '#52C41A' : '#FF4D4F')
          .fontWeight(FontWeight.Medium)
      }
      .margin({ bottom: 30 })

      // Kotlin Native 返回的数据卡片
      Column() {
        Row() {
          Text('📱 ')
            .fontSize(24)
          Column({ space: 8 }) {
            Text('Message from Kotlin:')
              .fontSize(14)
              .fontColor('#8C8C8C')
            Text(this.message)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        Divider()
          .margin({ top: 16, bottom: 16 })

        Row() {
          Text('🖥️ ')
            .fontSize(24)
          Column({ space: 8 }) {
            Text('Platform Info:')
              .fontSize(14)
              .fontColor('#8C8C8C')
            Text(this.platformName)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
      }
      .backgroundColor(Color.White)
      .borderRadius(12)
      .padding(20)
      .width('90%')
      .shadow({ radius: 8, color: '#00000010', offsetX: 0, offsetY: 2 })

      Divider()
        .margin({ top: 30, bottom: 20 })

      // 技术栈说明
      Text('Technology Stack:')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 15 })
        .alignSelf(ItemAlign.Start)
        .margin({ left: '5%' })

      Column({ space: 10 }) {
        this.techItem('Kotlin Multiplatform', '2.3.0')
        this.techItem('Kotlin Native (linuxArm64)', 'ARM64 Target')
        this.techItem('HarmonyOS FFI', 'C Interop')
        this.techItem('ArkTS UI', 'HarmonyOS Next')
      }
      .alignItems(HorizontalAlign.Start)
      .width('90%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding(20)
  }

  @Builder
  techItem(name: string, value: string) {
    Row() {
      Text('▸')
        .fontSize(16)
        .fontColor('#1890FF')
        .margin({ right: 10 })
      Column({ space: 4 }) {
        Text(name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
        Text(value)
          .fontSize(12)
          .fontColor('#8C8C8C')
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
  }
}
