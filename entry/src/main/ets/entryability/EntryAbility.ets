import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { LifecycleEventStore } from '../common/LifecycleEventStore';
import {
  lifecycleText,
  setLifecycleResourceManager,
  sourceUiAbility,
  sourceWindowStage
} from '../common/LifecycleResources';

const DOMAIN = 0x0000;

/**
 * Main UIAbility for the wearable lifecycle monitor.
 *
 * This class records the local ability lifecycle callbacks that every HarmonyOS
 * developer normally implements: create, foreground, background, destroy, and
 * window-stage creation/destruction. These events are sent to LifecycleEventStore
 * so they appear beside app-level callbacks and AbilityStateData events.
 */
export default class EntryAbility extends UIAbility {
  /**
   * Called when the EntryAbility instance is created.
   *
   * The monitor records this as the first local UIAbility event. The color mode is
   * left unset so the app can use its own dark diagnostic palette consistently on
   * wearable devices.
   */
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    setLifecycleResourceManager(this.context.resourceManager);
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(
        DOMAIN,
        lifecycleText('hilog_tag_lifecycle_monitor'),
        lifecycleText('hilog_failed_color_mode'),
        JSON.stringify(err)
      );
    }
    LifecycleEventStore.add(
      lifecycleText('title_entry_ability_on_create'),
      lifecycleText('detail_ability_created'),
      sourceUiAbility(),
      'create'
    );
  }

  /**
   * Called when the EntryAbility instance is destroyed.
   *
   * This is one of the key lifecycle transitions developers look for when testing
   * app switching, task cleanup, and process shutdown behavior.
   */
  onDestroy(): void {
    LifecycleEventStore.add(
      lifecycleText('title_entry_ability_on_destroy'),
      lifecycleText('detail_ability_destroyed'),
      sourceUiAbility(),
      'destroy'
    );
  }

  /**
   * Called when the ability receives its main WindowStage.
   *
   * The method records the window-stage transition, loads the ArkUI watch overlay,
   * and records either a successful "Overlay ready" event or a load error.
   */
  onWindowStageCreate(windowStage: window.WindowStage): void {
    LifecycleEventStore.add(
      lifecycleText('title_window_stage_create'),
      lifecycleText('detail_main_window_created'),
      sourceUiAbility(),
      'window'
    );

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        LifecycleEventStore.add(
          lifecycleText('title_load_content_failed'),
          JSON.stringify(err),
          sourceWindowStage(),
          'error'
        );
        hilog.error(
          DOMAIN,
          lifecycleText('hilog_tag_lifecycle_monitor'),
          lifecycleText('hilog_failed_load_content'),
          JSON.stringify(err)
        );
        return;
      }
      LifecycleEventStore.add(
        lifecycleText('title_overlay_ready'),
        lifecycleText('detail_circular_overlay_loaded'),
        sourceWindowStage(),
        'window'
      );
    });
  }

  /**
   * Called when the main WindowStage is destroyed.
   *
   * The codelab records this separately from ability destruction because window
   * lifecycle and ability lifecycle can be useful to compare during interruptions.
   */
  onWindowStageDestroy(): void {
    LifecycleEventStore.add(
      lifecycleText('title_window_stage_destroy'),
      lifecycleText('detail_main_window_destroyed'),
      sourceUiAbility(),
      'window'
    );
  }

  /**
   * Called when the ability moves to foreground.
   *
   * On a watch, this is commonly triggered when the app becomes visible after launch,
   * returning from another app, or dismissing an interrupting surface.
   */
  onForeground(): void {
    LifecycleEventStore.add(
      lifecycleText('title_entry_ability_foreground'),
      lifecycleText('detail_watch_app_foreground'),
      sourceUiAbility(),
      'foreground'
    );
  }

  /**
   * Called when the ability moves to background.
   *
   * This event helps developers understand how the watch app behaves when the screen
   * turns off, the launcher/sceneboard takes focus, or another surface covers the app.
   */
  onBackground(): void {
    LifecycleEventStore.add(
      lifecycleText('title_entry_ability_background'),
      lifecycleText('detail_watch_app_background'),
      sourceUiAbility(),
      'background'
    );
  }
}
