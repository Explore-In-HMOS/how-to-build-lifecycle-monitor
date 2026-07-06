import { AbilityLifecycleCallback, abilityManager, appManager, common, UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { abilityStateLabel, EventListener, LifecycleEvent, LifecycleTone } from './LifecycleModel';
import {
  lifecycleText,
  sourceAbilityLifecycleCallback,
  sourceAbilityRunningInfo,
  sourceAbilityStateData,
  sourceApplicationContext,
  sourceOverlay
} from './LifecycleResources';

/**
 * Maximum number of events retained in memory.
 *
 * A watch app should not keep an unlimited diagnostic history in the UI process.
 * The newest event is always placed at index 0, and older events are trimmed.
 */
const MAX_EVENTS = 120;

/**
 * Time window used to suppress duplicate observer callbacks.
 *
 * Some lifecycle transitions can arrive through more than one observer in the same
 * frame. Keeping a short signature cache makes the log readable without hiding
 * meaningful transitions separated by user action.
 */
const DUPLICATE_WINDOW_MS = 500;
const DOMAIN = 0x0000;

function nowText(): string {
  const now = new Date();
  const hh = now.getHours().toString().padStart(2, '0');
  const mm = now.getMinutes().toString().padStart(2, '0');
  const ss = now.getSeconds().toString().padStart(2, '0');
  const ms = now.getMilliseconds().toString().padStart(3, '0');

  return `${hh}:${mm}:${ss}.${ms}`;
}

/**
 * Shared lifecycle event store for the codelab.
 *
 * This class is the bridge between HarmonyOS lifecycle APIs and the wearable UI:
 * - EntryAbilityStage registers process-wide callbacks.
 * - EntryAbility writes local UIAbility/window lifecycle events.
 * - Index.ets subscribes to this store and renders a compact circular overlay.
 * - Every accepted event is also emitted as a structured hilog line using tag
 *   "LifecycleMonitor" and prefix "LM_EVENT".
 *
 * The store intentionally uses static state because the codelab has a single entry
 * ability and one diagnostic overlay. That keeps the sample easier to read while
 * still showing the complete lifecycle monitoring flow.
 */
export class LifecycleEventStore {
  private static events: LifecycleEvent[] = [];
  private static listeners: EventListener[] = [];
  private static nextId: number = 1;
  private static paused: boolean = false;
  private static lifecycleCallbackId: number = -1;
  private static applicationStateObserverId: number = -1;
  private static monitoredBundleName: string = '';
  private static recentSignatures: Map<string, number> = new Map();

  /**
   * Adds a lifecycle event to the overlay and hilog stream.
   *
   * @param title Short summary shown as the main row/card text.
   * @param detail Additional diagnostic data shown in logs or secondary UI text.
   * @param source Producer name, such as UIAbility, AbilityStateData, or Overlay.
   * @param tone Category used for coloring and filtering.
   * @param force When true, records the event even if capture is paused or it looks
   * duplicate. Registration, pause/resume, clear, and manual marker events use this
   * so developers can always see control actions.
   */
  static add(title: string, detail: string, source: string, tone: LifecycleTone, force: boolean = false): void {
    if (LifecycleEventStore.paused && tone !== 'error' && !force) {
      return;
    }
    const signature = `${tone}|${source}|${title}|${detail}`;
    const now = Date.now();
    LifecycleEventStore.pruneRecentSignatures(now);
    const recentTime = LifecycleEventStore.recentSignatures.get(signature);
    if (!force && recentTime !== undefined && now - recentTime < DUPLICATE_WINDOW_MS) {
      return;
    }
    const event: LifecycleEvent = {
      id: LifecycleEventStore.nextId++,
      time: nowText(),
      title,
      detail,
      source,
      tone
    };
    LifecycleEventStore.recentSignatures.set(signature, now);
    LifecycleEventStore.events = [event, ...LifecycleEventStore.events].slice(0, MAX_EVENTS);
    LifecycleEventStore.writeLog(event);
    LifecycleEventStore.notify();
  }

  /**
   * Clears the in-memory overlay timeline and records a forced "Log cleared" event.
   *
   * The forced event confirms to the developer that the clear button worked and
   * gives a fresh starting point for a new lifecycle experiment.
   */
  static clear(): void {
    LifecycleEventStore.events = [];
    LifecycleEventStore.add(
      lifecycleText('title_log_cleared'),
      lifecycleText('detail_developer_cleared'),
      sourceOverlay(),
      'snapshot',
      true
    );
  }

  /**
   * Enables or disables event capture from normal lifecycle sources.
   *
   * Pausing is useful when a developer wants to freeze the overlay after reproducing
   * a lifecycle scenario. Error events and forced control events are still recorded.
   */
  static setPaused(paused: boolean): void {
    LifecycleEventStore.paused = paused;
    LifecycleEventStore.add(
      paused ? lifecycleText('title_paused') : lifecycleText('title_resumed'),
      paused ? lifecycleText('detail_event_capture_paused') : lifecycleText('detail_event_capture_active'),
      sourceOverlay(),
      'snapshot',
      true
    );
  }

  static isPaused(): boolean {
    return LifecycleEventStore.paused;
  }

  static getEvents(): LifecycleEvent[] {
    return [...LifecycleEventStore.events];
  }

  /**
   * Registers a UI listener and immediately pushes the current timeline.
   *
   * Index.ets uses this to keep the watch face reactive without pulling data on a
   * timer. The listener receives a copy of the event list whenever an event changes.
   */
  static subscribe(listener: EventListener): void {
    LifecycleEventStore.listeners.push(listener);
    listener(LifecycleEventStore.getEvents());
  }

  /**
   * Removes a previously registered UI listener.
   *
   * This is called from aboutToDisappear to avoid updating a destroyed page.
   */
  static unsubscribe(listener: EventListener): void {
    LifecycleEventStore.listeners = LifecycleEventStore.listeners.filter((item: EventListener) => item !== listener);
  }

  /**
   * Queries AbilityRunningInfo and records a manual snapshot of running abilities.
   *
   * This demonstrates the AbilityRunningInfo API in a developer-friendly way:
   * pressing Snapshot captures the system's current view of running abilities,
   * converts abilityState numbers to labels, and writes the result into the same
   * timeline as lifecycle callbacks.
   */
  static async captureRunningAbilities(): Promise<void> {
    LifecycleEventStore.add(
      lifecycleText('title_snapshot_requested'),
      lifecycleText('detail_query_running_abilities'),
      sourceAbilityRunningInfo(),
      'snapshot'
    );
    try {
      const infos = await abilityManager.getAbilityRunningInfos();
      if (infos.length === 0) {
        LifecycleEventStore.add(
          lifecycleText('title_no_running_ability_data'),
          lifecycleText('detail_system_empty_ability_list'),
          sourceAbilityRunningInfo(),
          'snapshot'
        );
        return;
      }
      infos.slice(0, 4).forEach((info: abilityManager.AbilityRunningInfo) => {
        const abilityName = info.ability?.abilityName ?? lifecycleText('fallback_ability');
        const moduleName = info.ability?.moduleName ?? lifecycleText('fallback_module');
        LifecycleEventStore.add(
          lifecycleText('title_ability_state', abilityName, abilityStateLabel(info.abilityState)),
          lifecycleText('detail_running_ability', moduleName, info.pid, info.uid),
          sourceAbilityRunningInfo(),
          'snapshot'
        );
      });
    } catch (error) {
      const err = error as BusinessError;
      LifecycleEventStore.add(
        lifecycleText('title_snapshot_unavailable'),
        lifecycleText(
          'detail_code_message',
          err.code ?? lifecycleText('fallback_error_code'),
          err.message ?? JSON.stringify(error)
        ),
        sourceAbilityRunningInfo(),
        'error'
      );
    }
  }

  /**
   * Registers ApplicationContext ability lifecycle callbacks.
   *
   * AbilityLifecycleCallback observes UIAbility and WindowStage transitions at the
   * application-context level. In this codelab it is registered once from
   * AbilityStage so the monitor starts before the main page appears.
   *
   * @param appContext Application context used by the abilityLifecycle registration
   * API.
   */
  static registerAbilityLifecycleCallback(appContext: common.ApplicationContext): void {
    if (LifecycleEventStore.lifecycleCallbackId >= 0) {
      return;
    }
    const callback: AbilityLifecycleCallback = {
      onAbilityCreate(ability: UIAbility): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_ability_create'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'create'
        );
      },
      onAbilityForeground(ability: UIAbility): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_ability_foreground'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'foreground'
        );
      },
      onAbilityBackground(ability: UIAbility): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_ability_background'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'background'
        );
      },
      onAbilityContinue(ability: UIAbility): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_ability_continue'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'window'
        );
      },
      onAbilityDestroy(ability: UIAbility): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_ability_destroy'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'destroy'
        );
      },
      onWindowStageCreate(ability: UIAbility, stage: window.WindowStage): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_window_stage_create'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'window'
        );
      },
      onWindowStageActive(ability: UIAbility, stage: window.WindowStage): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_window_stage_active'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'foreground'
        );
      },
      onWindowStageInactive(ability: UIAbility, stage: window.WindowStage): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_window_stage_inactive'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'background'
        );
      },
      onWindowStageDestroy(ability: UIAbility, stage: window.WindowStage): void {
        LifecycleEventStore.add(
          lifecycleText('title_callback_on_window_stage_destroy'),
          ability.context.abilityInfo.name,
          sourceAbilityLifecycleCallback(),
          'window'
        );
      }
    };

    try {
      LifecycleEventStore.lifecycleCallbackId = appContext.on('abilityLifecycle', callback);
      LifecycleEventStore.add(
        lifecycleText('title_lifecycle_callback_registered'),
        lifecycleText('detail_callback_id', LifecycleEventStore.lifecycleCallbackId),
        sourceApplicationContext(),
        'create',
        true
      );
    } catch (error) {
      const err = error as BusinessError;
      LifecycleEventStore.add(
        lifecycleText('title_lifecycle_callback_failed'),
        lifecycleText(
          'detail_code_message',
          err.code ?? lifecycleText('fallback_error_code'),
          err.message ?? JSON.stringify(error)
        ),
        sourceApplicationContext(),
        'error',
        true
      );
    }
  }

  /**
   * Unregisters the ApplicationContext ability lifecycle callback.
   *
   * Cleanup is important for long-running processes and codelabs because stale
   * callbacks can create duplicate events after ability restarts.
   */
  static unregisterAbilityLifecycleCallback(appContext: common.ApplicationContext): void {
    if (LifecycleEventStore.lifecycleCallbackId < 0) {
      return;
    }
    const callbackId = LifecycleEventStore.lifecycleCallbackId;
    appContext.off('abilityLifecycle', callbackId).then(() => {
      LifecycleEventStore.add(
        lifecycleText('title_lifecycle_callback_removed'),
        lifecycleText('detail_callback_id', callbackId),
        sourceApplicationContext(),
        'destroy',
        true
      );
      if (LifecycleEventStore.lifecycleCallbackId === callbackId) {
        LifecycleEventStore.lifecycleCallbackId = -1;
      }
    }).catch((error: BusinessError) => {
      LifecycleEventStore.add(
        lifecycleText('title_lifecycle_remove_failed'),
        lifecycleText('detail_code_message', error.code ?? lifecycleText('fallback_error_code'), error.message),
        sourceApplicationContext(),
        'error',
        true
      );
    });
  }

  /**
   * Registers ApplicationStateObserver callbacks for AbilityStateData events.
   *
   * AbilityStateData provides process/app-level state transitions that complement
   * UIAbility callbacks. The optional bundleName narrows ability/process events to
   * this sample app so unrelated system apps do not flood the small watch UI.
   *
   * Foreground-app changes are still logged because app switching and screen
   * interruptions are part of the wearable lifecycle story.
   *
   * @param bundleName Bundle name to monitor for app-specific ability/process state.
   */
  static registerApplicationStateObserver(bundleName?: string): void {
    if (bundleName !== undefined && bundleName.length > 0) {
      LifecycleEventStore.monitoredBundleName = bundleName;
    }
    if (LifecycleEventStore.applicationStateObserverId >= 0) {
      return;
    }
    const observer: appManager.ApplicationStateObserver = {
      onForegroundApplicationChanged(appStateData: appManager.AppStateData): void {
        LifecycleEventStore.add(
          lifecycleText('title_foreground_app_changed'),
          appStateData.bundleName ?? lifecycleText('fallback_bundle'),
          sourceAbilityStateData(),
          'foreground'
        );
      },
      onAbilityStateChanged(abilityStateData: appManager.AbilityStateData): void {
        if (!LifecycleEventStore.isMonitoredBundle(abilityStateData.bundleName)) {
          return;
        }
        LifecycleEventStore.add(
          lifecycleText(
            'title_ability_state',
            abilityStateData.abilityName,
            abilityStateLabel(abilityStateData.state)
          ),
          lifecycleText(
            'detail_running_ability',
            abilityStateData.moduleName,
            abilityStateData.pid,
            abilityStateData.uid
          ),
          sourceAbilityStateData(),
          abilityStateData.state === 4 ? 'background' : abilityStateData.state === 5 ? 'destroy' : 'foreground'
        );
      },
      onProcessCreated(processData: appManager.ProcessData): void {
        if (!LifecycleEventStore.isMonitoredBundle(processData.bundleName)) {
          return;
        }
        LifecycleEventStore.add(
          lifecycleText('title_process_created'),
          lifecycleText(
            'detail_pid_uid',
            processData.bundleName ?? lifecycleText('fallback_process_bundle'),
            processData.pid
          ),
          sourceAbilityStateData(),
          'create'
        );
      },
      onProcessDied(processData: appManager.ProcessData): void {
        if (!LifecycleEventStore.isMonitoredBundle(processData.bundleName)) {
          return;
        }
        LifecycleEventStore.add(
          lifecycleText('title_process_died'),
          lifecycleText(
            'detail_pid_uid',
            processData.bundleName ?? lifecycleText('fallback_process_bundle'),
            processData.pid
          ),
          sourceAbilityStateData(),
          'destroy'
        );
      },
      onProcessStateChanged(processData: appManager.ProcessData): void {
        if (!LifecycleEventStore.isMonitoredBundle(processData.bundleName)) {
          return;
        }
        LifecycleEventStore.add(
          lifecycleText('title_process_state_changed'),
          lifecycleText(
            'detail_pid_uid',
            processData.bundleName ?? lifecycleText('fallback_process_bundle'),
            processData.pid
          ),
          sourceAbilityStateData(),
          'snapshot'
        );
      },
      onAppStarted(appStateData: appManager.AppStateData): void {
        if (!LifecycleEventStore.isMonitoredBundle(appStateData.bundleName ?? '')) {
          return;
        }
        LifecycleEventStore.add(
          lifecycleText('title_app_started'),
          appStateData.bundleName ?? lifecycleText('fallback_bundle'),
          sourceAbilityStateData(),
          'create'
        );
      },
      onAppStopped(appStateData: appManager.AppStateData): void {
        if (!LifecycleEventStore.isMonitoredBundle(appStateData.bundleName ?? '')) {
          return;
        }
        LifecycleEventStore.add(
          lifecycleText('title_app_stopped'),
          appStateData.bundleName ?? lifecycleText('fallback_bundle'),
          sourceAbilityStateData(),
          'destroy'
        );
      }
    };
    try {
      LifecycleEventStore.applicationStateObserverId = appManager.on('applicationState', observer);
      LifecycleEventStore.add(
        lifecycleText('title_state_observer_registered'),
        lifecycleText('detail_observer_id', LifecycleEventStore.applicationStateObserverId),
        sourceAbilityStateData(),
        'create',
        true
      );
    } catch (error) {
      const err = error as BusinessError;
      LifecycleEventStore.add(
        lifecycleText('title_state_observer_unavailable'),
        lifecycleText(
          'detail_code_message',
          err.code ?? lifecycleText('fallback_error_code'),
          err.message ?? JSON.stringify(error)
        ),
        sourceAbilityStateData(),
        'error',
        true
      );
    }
  }

  /**
   * Unregisters the ApplicationStateObserver.
   *
   * The observer id returned by appManager.on('applicationState', ...) is retained
   * so the monitor can call the matching off API during AbilityStage destruction.
   */
  static unregisterApplicationStateObserver(): void {
    if (LifecycleEventStore.applicationStateObserverId < 0) {
      return;
    }
    const observerId = LifecycleEventStore.applicationStateObserverId;
    appManager.off('applicationState', observerId).then(() => {
      LifecycleEventStore.add(
        lifecycleText('title_state_observer_removed'),
        lifecycleText('detail_observer_id', observerId),
        sourceAbilityStateData(),
        'destroy',
        true
      );
      if (LifecycleEventStore.applicationStateObserverId === observerId) {
        LifecycleEventStore.applicationStateObserverId = -1;
      }
    }).catch((error: BusinessError) => {
      LifecycleEventStore.add(
        lifecycleText('title_state_observer_remove_failed'),
        lifecycleText('detail_code_message', error.code ?? lifecycleText('fallback_error_code'), error.message),
        sourceAbilityStateData(),
        'error',
        true
      );
    });
  }

  private static notify(): void {
    const current = LifecycleEventStore.getEvents();
    LifecycleEventStore.listeners.forEach((listener: EventListener) => listener(current));
  }

  /**
   * Checks whether an app/process event belongs to the monitored bundle.
   *
   * @param bundleName Bundle name from AbilityStateData, AppStateData, or
   * ProcessData.
   * @returns True when no bundle filter is set or the event belongs to this app.
   */
  private static isMonitoredBundle(bundleName: string): boolean {
    return LifecycleEventStore.monitoredBundleName.length === 0 ||
      bundleName === LifecycleEventStore.monitoredBundleName;
  }

  /**
   * Removes old duplicate signatures from the short-term de-duplication cache.
   */
  private static pruneRecentSignatures(now: number): void {
    LifecycleEventStore.recentSignatures.forEach((seenAt: number, signature: string) => {
      if (now - seenAt > DUPLICATE_WINDOW_MS) {
        LifecycleEventStore.recentSignatures.delete(signature);
      }
    });
  }

  /**
   * Writes a structured event to hilog.
   *
   * Developers can search for "LifecycleMonitor" or "LM_EVENT" to follow the same
   * lifecycle stream shown on the watch face. The fields are intentionally flat so
   * they are easy to filter with DevEco Studio Log or command-line tools.
   */
  private static writeLog(event: LifecycleEvent): void {
    const line = lifecycleText(
      'event_log_line',
      event.id,
      event.time,
      event.tone,
      event.source,
      event.title,
      event.detail
    );
    if (event.tone === 'error') {
      hilog.error(DOMAIN, lifecycleText('hilog_tag_lifecycle_monitor'), '%{public}s', line);
      return;
    }
    hilog.info(DOMAIN, lifecycleText('hilog_tag_lifecycle_monitor'), '%{public}s', line);
  }
}
