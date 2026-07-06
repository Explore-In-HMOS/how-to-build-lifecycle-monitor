import { LifecycleEvent, LifecycleTone } from '../common/LifecycleModel';
import {
  lifecycleText,
  sourceAbilityLifecycleCallback,
  sourceAbilityRunningInfo,
  sourceAbilityStage,
  sourceAbilityStateData,
  sourceUiAbility
} from '../common/LifecycleResources';

export const EMPTY_EVENTS: LifecycleEvent[] = [];
export type FilterMode = 'ALL' | 'LIFE' | 'STATE' | 'ERR';

/**
 * Maps a lifecycle tone to the high-contrast watch palette.
 */
export function toneColor(tone: LifecycleTone): ResourceColor {
  switch (tone) {
    case 'create':
      return $r('app.color.tone_create');
    case 'foreground':
      return $r('app.color.tone_foreground');
    case 'background':
      return $r('app.color.tone_background');
    case 'destroy':
      return $r('app.color.tone_destroy');
    case 'window':
      return $r('app.color.tone_window');
    case 'snapshot':
      return $r('app.color.tone_snapshot');
    case 'error':
      return $r('app.color.tone_error');
    default:
      return $r('app.color.tone_default');
  }
}

/**
 * Converts lifecycle tones into compact labels that fit a round watch face.
 */
export function toneLabel(tone: LifecycleTone): string {
  switch (tone) {
    case 'create':
      return lifecycleText('tone_label_create');
    case 'foreground':
      return lifecycleText('tone_label_foreground');
    case 'background':
      return lifecycleText('tone_label_background');
    case 'destroy':
      return lifecycleText('tone_label_destroy');
    case 'window':
      return lifecycleText('tone_label_window');
    case 'snapshot':
      return lifecycleText('tone_label_snapshot');
    case 'error':
      return lifecycleText('tone_label_error');
    default:
      return lifecycleText('tone_label_default');
  }
}

export function statusText(paused: boolean): string {
  return paused ? lifecycleText('status_paused') : lifecycleText('status_live');
}

export function statusColor(paused: boolean): ResourceColor {
  return paused ? $r('app.color.tone_background') : $r('app.color.tone_foreground');
}

export function filterLabel(filter: FilterMode): string {
  switch (filter) {
    case 'LIFE':
      return lifecycleText('filter_life');
    case 'STATE':
      return lifecycleText('filter_state');
    case 'ERR':
      return lifecycleText('filter_error');
    default:
      return lifecycleText('filter_all');
  }
}

/**
 * Advances the single-button log filter.
 *
 * A cycling filter keeps the log screen readable; four horizontal buttons were too
 * cramped for the circular wearable viewport.
 */
export function nextFilter(filter: FilterMode): FilterMode {
  switch (filter) {
    case 'ALL':
      return 'LIFE';
    case 'LIFE':
      return 'STATE';
    case 'STATE':
      return 'ERR';
    default:
      return 'ALL';
  }
}

/**
 * Filters events for the Event Log page.
 */
export function filteredEvents(events: LifecycleEvent[], filter: FilterMode): LifecycleEvent[] {
  if (filter === 'LIFE') {
    return events.filter((event: LifecycleEvent) =>
      event.source === sourceAbilityLifecycleCallback() ||
      event.source === sourceUiAbility() ||
      event.source === sourceAbilityStage() ||
      event.tone === 'window');
  }
  if (filter === 'STATE') {
    return events.filter((event: LifecycleEvent) =>
      event.source === sourceAbilityStateData() ||
      event.source === sourceAbilityRunningInfo());
  }
  if (filter === 'ERR') {
    return events.filter((event: LifecycleEvent) => event.tone === 'error');
  }
  return events;
}

export function latestEvent(events: LifecycleEvent[]): LifecycleEvent | undefined {
  return events.length > 0 ? events[0] : undefined;
}

export function latestTitle(events: LifecycleEvent[]): string {
  return latestEvent(events)?.title ?? lifecycleText('fallback_latest_title');
}

export function latestDetail(events: LifecycleEvent[]): string {
  return latestEvent(events)?.detail ?? lifecycleText('detail_no_lifecycle_events');
}

export function latestSource(events: LifecycleEvent[]): string {
  return latestEvent(events)?.source ?? lifecycleText('fallback_latest_source');
}

export function latestTone(events: LifecycleEvent[]): LifecycleTone {
  return latestEvent(events)?.tone ?? 'snapshot';
}
