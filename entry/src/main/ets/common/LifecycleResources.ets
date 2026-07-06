import resourceManager from '@ohos.resourceManager';

let lifecycleResourceManager: resourceManager.ResourceManager | undefined = undefined;

export function setLifecycleResourceManager(manager: resourceManager.ResourceManager): void {
  lifecycleResourceManager = manager;
}

export function lifecycleText(resourceName: string, ...args: Array<string | number>): string {
  try {
    if (lifecycleResourceManager !== undefined) {
      return lifecycleResourceManager.getStringByNameSync(resourceName, ...args);
    }
  } catch (error) {
    return resourceName;
  }
  return resourceName;
}

export function sourceAbilityLifecycleCallback(): string {
  return lifecycleText('source_ability_lifecycle_callback');
}

export function sourceAbilityRunningInfo(): string {
  return lifecycleText('source_ability_running_info');
}

export function sourceAbilityStage(): string {
  return lifecycleText('source_ability_stage');
}

export function sourceAbilityStateData(): string {
  return lifecycleText('source_ability_state_data');
}

export function sourceApplicationContext(): string {
  return lifecycleText('source_application_context');
}

export function sourceOverlay(): string {
  return lifecycleText('source_overlay');
}

export function sourceUiAbility(): string {
  return lifecycleText('source_ui_ability');
}

export function sourceWindowStage(): string {
  return lifecycleText('source_window_stage');
}
