import { LifecycleEvent } from '../common/LifecycleModel';
import { LifecycleEventStore } from '../common/LifecycleEventStore';
import {
  CapturePage,
  EventLogPage,
  LifecycleFacePage,
  SnapshotPage,
  TestMarkerPage
} from './LifecycleWatchPages';
import { EMPTY_EVENTS } from './LifecycleUiSupport';
import { lifecycleText, sourceOverlay } from '../common/LifecycleResources';

/**
 * Circular wearable diagnostic overlay.
 *
 * Index owns the live subscription to LifecycleEventStore and hosts the five
 * swipeable watch pages. The page components stay focused on rendering and actions,
 * while this coordinator keeps the shared event list and pause state in sync.
 */
@Entry
@Component
struct Index {
  @State private events: LifecycleEvent[] = EMPTY_EVENTS;
  @State private paused: boolean = false;

  /**
   * Store subscription callback.
   *
   * LifecycleEventStore pushes a newest-first event list whenever callbacks,
   * snapshots, markers, pause/resume, or clear actions create an event.
   */
  private readonly listener = (events: LifecycleEvent[]): void => {
    this.events = events;
    this.paused = LifecycleEventStore.isPaused();
  };

  /**
   * Subscribes to lifecycle events when the overlay appears.
   *
   * The "Overlay visible" event tells developers exactly when the ArkUI page became
   * active relative to AbilityStage, UIAbility, and WindowStage callbacks.
   */
  aboutToAppear(): void {
    this.paused = LifecycleEventStore.isPaused();
    LifecycleEventStore.subscribe(this.listener);
    LifecycleEventStore.add(
      lifecycleText('title_overlay_visible'),
      lifecycleText('detail_lifecycle_monitor_opened'),
      sourceOverlay(),
      'foreground'
    );
  }

  /**
   * Unsubscribes from the event store when ArkUI removes the page.
   */
  aboutToDisappear(): void {
    LifecycleEventStore.unsubscribe(this.listener);
  }

  /**
   * Builds the full circular watch face.
   *
   * The background rings are slightly larger than the Swiper content. This gives
   * the UI a watch-face look while keeping text and buttons inside a conservative
   * 188vp circular safe area.
   */
  build() {
    Stack() {
      Circle()
        .width(228)
        .height(228)
        .fill($r('app.color.watch_outer_ring'))

      Circle()
        .width(208)
        .height(208)
        .fill($r('app.color.watch_inner_ring'))
        .stroke($r('app.color.watch_inner_ring_stroke'))
        .strokeWidth(2)

      Swiper() {
        LifecycleFacePage({ events: this.events, paused: this.paused });
        EventLogPage({ events: this.events, paused: this.paused });
        SnapshotPage({ events: this.events, paused: this.paused });
        TestMarkerPage({ events: this.events, paused: this.paused });
        CapturePage({ eventCount: this.events.length, paused: this.paused });
      }
      .indicator(false)
      .loop(false)
      .width(188)
      .height(188)
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .backgroundColor($r('app.color.watch_background'))
  }
}
