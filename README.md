> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/how-to-build-lifecycle-monitor/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# How To Build Ability Lifecycle Monitor

Project name: how-to-build-lifecycle-monitor

Ability Lifecycle Monitor is a HarmonyOS wearable sample built with ArkTS and ArkUI. The app demonstrates how a watch app can observe ability lifecycle transitions in real time, display them in a compact circular diagnostic overlay, and write searchable structured lifecycle logs for developers.

# Preview

<div>
  <img src="screenshots/ss1.png" width="24%"/>
  <img src="screenshots/ss2.png" width="24%"/>
  <img src="screenshots/ss3.png" width="24%"/>
  <img src="screenshots/ss4.png" width="24%"/>
</div>

# Use Cases

- Monitor UIAbility creation, foreground, background, window-stage, and destruction events on a wearable app
- Register module-level lifecycle observers from `AbilityStage`
- Observe app and ability state changes through `AbilityStateData`
- Query currently running abilities with `AbilityRunningInfo`
- Add manual checkpoints while reproducing lifecycle scenarios
- Pause and resume lifecycle capture while inspecting the watch overlay
- Search structured runtime logs with the `LifecycleMonitor` tag and `LM_EVENT` prefix

- **Lifecycle**: latest lifecycle transition with state color, source, title, and short detail.
- **Event Log**: compact event list with a single cycling filter for All, Life, State, and Error events.
- **Snapshot**: manual `AbilityRunningInfo` query for currently running abilities.
- **Test Marker**: developer checkpoint and clear-log controls for repeatable test scenarios.
- **Capture**: pause or resume normal lifecycle capture and show the current event count.
- **Structured Logging**: lifecycle events are written to hilog with the `LifecycleMonitor` tag and `LM_EVENT` prefix.

Work Conditions
- The app is designed for HarmonyOS wearable devices with round screens.
- The sample focuses on developer diagnostics. It does not provide end-user watch features.
- `AbilityLifecycleCallback` is registered from `AbilityStage` through the application context.
- `AbilityStateData` and app/process state observer events are registered through `appManager.on('applicationState', ...)`.
- `AbilityRunningInfo` snapshots are triggered manually from the Snapshot page.
- The event store keeps the newest lifecycle events in memory and suppresses short-window duplicate observer callbacks.
- The watch UI uses five swipe pages because a round display cannot comfortably show logs, filters, and controls on one screen.
- Logs can be filtered with `LifecycleMonitor` or `LM_EVENT` to inspect event id, time, tone, source, title, and detail.

# Technology

## Stack

- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS Stage Model, Ability lifecycle callbacks, Application state observer
- **Tools**: DevEco Studio, Hvigor, ohpm
- **Libraries**:
	- `@kit.AbilityKit`
	- `@kit.ArkUI`
	- `@kit.BasicServicesKit`
	- `@kit.PerformanceAnalysisKit`

## Required Permissions

- `ohos.permission.GET_RUNNING_INFO`
- `ohos.permission.RUNNING_STATE_OBSERVER`
- These permissions are used only for developer monitoring APIs in this sample.

# Directory Structure

```
entry/
|   src/
|       main/
|       |   module.json5
|       |
|       |---ets
|       |   |---common
|       |   |       LifecycleEventStore.ets
|       |   |       LifecycleModel.ets
|       |   |
|       |   |---entryability
|       |   |       EntryAbility.ets
|       |   |       EntryAbilityStage.ets
|       |   |
|       |   |---entrybackupability
|       |   |       EntryBackupAbility.ets
|       |   |
|       |   |---pages
|       |   |       Index.ets
|       |   |       LifecycleUiParts.ets
|       |   |       LifecycleUiSupport.ets
|       |   |       LifecycleWatchPages.ets
|       |
|       |---resources
|               base/
|               dark/
|
|       test/
|           LocalUnit.test.ets
```

# Constraints and Restrictions

## Supported Device

- Huawei Watch 5
- Ability lifecycle callback and application state observer APIs require compatible HarmonyOS API support.
- `GET_RUNNING_INFO` and `RUNNING_STATE_OBSERVER` may require device, signing, or system capability support depending on the target environment.

# License

**How To Build Ability Lifecycle Monitor** is distributed under the terms of the MIT License. See the [LICENSE](LICENSE) for more information
