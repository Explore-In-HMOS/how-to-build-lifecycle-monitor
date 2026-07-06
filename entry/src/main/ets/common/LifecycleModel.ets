import { lifecycleText } from './LifecycleResources';

/**
 * Visual category assigned to each lifecycle event.
 *
 * The watch UI uses this value to choose colors and short labels, while hilog uses
 * the same value as a searchable field in the structured LM_EVENT log line.
 */
export type LifecycleTone = 'create' | 'foreground' | 'background' | 'destroy' | 'window' | 'snapshot' | 'error';

/**
 * Normalized lifecycle event displayed by the wearable overlay and written to hilog.
 *
 * The app receives lifecycle information from several HarmonyOS APIs whose payload
 * shapes differ. This interface gives the UI one compact model to render.
 */
export interface LifecycleEvent {
  id: number;
  time: string;
  title: string;
  detail: string;
  source: string;
  tone: LifecycleTone;
}

/**
 * Listener signature used by the shared event store.
 */
export type EventListener = (events: LifecycleEvent[]) => void;

/**
 * Converts HarmonyOS numeric ability states to readable labels for the watch UI
 * and structured log stream.
 */
export function abilityStateLabel(state: number): string {
  switch (state) {
    case 0:
      return lifecycleText('ability_state_create');
    case 1:
      return lifecycleText('ability_state_ready');
    case 2:
      return lifecycleText('ability_state_foreground');
    case 3:
      return lifecycleText('ability_state_focus');
    case 4:
      return lifecycleText('ability_state_background');
    case 5:
      return lifecycleText('ability_state_terminated');
    case 9:
      return lifecycleText('ability_state_foreground');
    case 10:
      return lifecycleText('ability_state_background');
    case 11:
      return lifecycleText('ability_state_foregrounding');
    case 12:
      return lifecycleText('ability_state_backgrounding');
    default:
      return lifecycleText('ability_state_unknown', state);
  }
}
