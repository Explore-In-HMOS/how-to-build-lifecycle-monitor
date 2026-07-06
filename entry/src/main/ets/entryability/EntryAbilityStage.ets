import { AbilityStage } from '@kit.AbilityKit';
import { LifecycleEventStore } from '../common/LifecycleEventStore';
import { lifecycleText, setLifecycleResourceManager, sourceAbilityStage } from '../common/LifecycleResources';

/**
 * Module-level AbilityStage for the lifecycle monitor sample.
 *
 * AbilityStage starts before the UIAbility page is loaded, which makes it the best
 * place to register process-wide lifecycle observers. Registering here ensures the
 * app captures early creation/foreground transitions and not only events that occur
 * after the ArkUI page appears.
 */
export default class EntryAbilityStage extends AbilityStage {
  /**
   * Registers lifecycle monitor APIs when the module is created.
   *
   * The codelab demonstrates two complementary monitoring paths:
   * - ApplicationContext.on('abilityLifecycle', ...) for UIAbility and WindowStage
   * lifecycle callbacks.
   * - appManager.on('applicationState', ...) for AbilityStateData/AppStateData
   * state changes.
   */
  onCreate(): void {
    setLifecycleResourceManager(this.context.resourceManager);
    LifecycleEventStore.add(
      lifecycleText('title_ability_stage_on_create'),
      lifecycleText('detail_registering_monitors'),
      sourceAbilityStage(),
      'create',
      true
    );
    LifecycleEventStore.registerAbilityLifecycleCallback(this.context.getApplicationContext());
    LifecycleEventStore.registerApplicationStateObserver(this.context.applicationInfo.name);
  }

  /**
   * Removes process-wide observers when the module is destroyed.
   *
   * Keeping cleanup beside registration makes the sample safer to reuse in a real
   * app, where ability stages can be recreated during development or process churn.
   */
  onDestroy(): void {
    LifecycleEventStore.add(
      lifecycleText('title_ability_stage_on_destroy'),
      lifecycleText('detail_removing_monitors'),
      sourceAbilityStage(),
      'destroy',
      true
    );
    LifecycleEventStore.unregisterApplicationStateObserver();
    LifecycleEventStore.unregisterAbilityLifecycleCallback(this.context.getApplicationContext());
  }
}
