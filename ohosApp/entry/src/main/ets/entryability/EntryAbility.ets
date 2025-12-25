import UIAbility from '@ohos.app.ability.UIAbility';
import hilog from '@ohos.hilog';
import window from '@ohos.window';
import { AbilityConstant, Want } from '@kit.AbilityKit';
import { kmpNative } from '../ffi/KmpNative';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, 'KMPOHOSMVP', '%{public}s', 'Ability onCreate');

    // 加载 Kotlin Native 库
    try {
      hilog.info(0x0000, 'KMPOHOSMVP', 'Loading Kotlin Native library...');

      // 1. 加载动态库
      const loaded = kmpNative.load();
      if (!loaded) {
        hilog.error(0x0000, 'KMPOHOSMVP', 'Failed to load libcomposeApp.so');
        return;
      }

      // 2. 初始化 KMP 模块
      const initialized = kmpNative.initialize();
      if (initialized) {
        hilog.info(0x0000, 'KMPOHOSMVP', 'Kotlin Native library loaded and initialized successfully');
      } else {
        hilog.error(0x0000, 'KMPOHOSMVP', 'Failed to initialize KMP module');
      }
    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      hilog.error(0x0000, 'KMPOHOSMVP', `Failed to load native library: ${errorMsg}`);
    }
  }

  onDestroy() {
    hilog.info(0x0000, 'KMPOHOSMVP', '%{public}s', 'Ability onDestroy');

    // 卸载 Kotlin Native 库，释放资源
    try {
      kmpNative.unload();
      hilog.info(0x0000, 'KMPOHOSMVP', 'Kotlin Native library unloaded');
    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      hilog.error(0x0000, 'KMPOHOSMVP', `Failed to unload library: ${errorMsg}`);
    }
  }

  onWindowStageCreate(windowStage: window.WindowStage) {
    hilog.info(0x0000, 'KMPOHOSMVP', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err, data) => {
      if (err.code) {
        hilog.error(0x0000, 'KMPOHOSMVP', 'Failed to load content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      hilog.info(0x0000, 'KMPOHOSMVP', 'Succeeded in loading content. Data: %{public}s', JSON.stringify(data) ?? '');
    });
  }

  onWindowStageDestroy() {
    hilog.info(0x0000, 'KMPOHOSMVP', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground() {
    hilog.info(0x0000, 'KMPOHOSMVP', '%{public}s', 'Ability onForeground');
  }

  onBackground() {
    hilog.info(0x0000, 'KMPOHOSMVP', '%{public}s', 'Ability onBackground');
  }
}
