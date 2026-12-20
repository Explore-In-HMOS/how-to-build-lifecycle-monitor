# How To Build Ability Lifecycle Monitor

HarmonyOS smart watch codelab: a developer diagnostics app that records its own ability lifecycle in real time. `AbilityStage` registers an `AbilityLifecycleCallback` and an application state observer, events land in an in-memory store, and five swipe pages on a round screen show the latest transition, a filterable event log, an `AbilityRunningInfo` snapshot, test markers and a pause/resume capture switch. Every event is also written to hilog with tag `LifecycleMonitor` and prefix `LM_EVENT`. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model, custom `AbilityStage` (`srcEntry` in `module.json5`) |
| SDK | HarmonyOS 6.0.1(21), target and compatible (`build-profile.json5`); hvigor model 6.0.1 |
| Kits | Ability Kit (`AbilityLifecycleCallback`, `appManager`, `abilityManager`), ArkUI, Basic Services Kit, Performance Analysis Kit, `@ohos.resourceManager` |
| Permissions | `ohos.permission.GET_RUNNING_INFO`, `ohos.permission.RUNNING_STATE_OBSERVER` |
| Tested on | Huawei Watch 5 |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/entryability/EntryAbilityStage.ets` | Registers both monitors in `onCreate`, removes them in `onDestroy` |
| `entry/src/main/ets/entryability/EntryAbility.ets` | Logs its own lifecycle callbacks into the store |
| `entry/src/main/ets/common/LifecycleEventStore.ets` | Static store: newest 120 events, 500 ms duplicate suppression, pause, subscribe/notify, running-info snapshot, `LM_EVENT` log lines |
| `entry/src/main/ets/common/LifecycleModel.ets` | `LifecycleEvent`, tones |
| `entry/src/main/ets/common/LifecycleResources.ets` | Resource-backed labels and source names |
| `entry/src/main/ets/pages/Index.ets` | Round background rings and a `Swiper` of the five pages |
| `entry/src/main/ets/pages/LifecycleWatchPages.ets` | `LifecycleFacePage`, `EventLogPage` (All/Life/State/Error filter), `SnapshotPage`, `TestMarkerPage`, `CapturePage` |
| `entry/src/main/ets/pages/LifecycleUiParts.ets`, `LifecycleUiSupport.ets` | Header, page dots, badges, buttons, event rows, filter helpers |

## Gotchas

- Register observers in `AbilityStage`, not in the page, so early create/foreground events are captured; keep each register next to its unregister.
- `appManager.on('applicationState')` and `abilityManager.getAbilityRunningInfos()` depend on the two declared permissions; when they are not granted those paths log errors and only the lifecycle callback path works.
- Filter device logs with `LifecycleMonitor` or `LM_EVENT`.

## Build and run

1. Open the repository root in DevEco Studio 6.0.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature, or a manual profile with the watch UDID.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch or the emulator. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
