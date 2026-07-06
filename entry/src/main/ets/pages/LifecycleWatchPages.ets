import { LifecycleEvent } from '../common/LifecycleModel';
import { LifecycleEventStore } from '../common/LifecycleEventStore';
import { lifecycleText, sourceOverlay } from '../common/LifecycleResources';
import { EventRow, LatestCard, MainButton, SmallButton, WatchHeader } from './LifecycleUiParts';
import {
  EMPTY_EVENTS,
  filteredEvents,
  FilterMode,
  filterLabel,
  latestDetail,
  latestSource,
  latestTitle,
  nextFilter,
  statusColor,
  statusText
} from './LifecycleUiSupport';

/**
 * Page 1: shows the latest lifecycle transition.
 *
 * This is the default page because it answers the most common test question:
 * "What lifecycle state did the app just enter?"
 */
@Component
export struct LifecycleFacePage {
  @Prop events: LifecycleEvent[] = EMPTY_EVENTS;
  @Prop paused: boolean = false;

  build() {
    Column({ space: 6 }) {
      WatchHeader({ title: lifecycleText('page_lifecycle'), page: 1, paused: this.paused });
      LatestCard({ events: this.events });

      Text(latestDetail(this.events))
        .fontSize(9)
        .fontColor($r('app.color.text_detail'))
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(142)
    }
    .width(184)
    .height(184)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}

/**
 * Page 2: shows recent events with a single cycling filter.
 */
@Component
export struct EventLogPage {
  @Prop events: LifecycleEvent[] = EMPTY_EVENTS;
  @Prop paused: boolean = false;
  @State private filter: FilterMode = 'ALL';

  private currentEvents(): LifecycleEvent[] {
    return filteredEvents(this.events, this.filter);
  }

  build() {
    Column({ space: 5 }) {
      WatchHeader({ title: lifecycleText('page_event_log'), page: 2, paused: this.paused });

      Button(lifecycleText('action_view_filter', filterLabel(this.filter)))
        .width(146)
        .height(32)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_on_accent'))
        .borderRadius(16)
        .backgroundColor($r('app.color.accent_primary'))
        .onClick(() => {
          this.filter = nextFilter(this.filter);
        })

      if (this.currentEvents().length === 0) {
        Column({ space: 3 }) {
          Text(lifecycleText('label_no_events'))
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Text(filterLabel(this.filter))
            .fontSize(10)
            .fontColor($r('app.color.text_event_secondary'))
        }
        .width(146)
        .height(92)
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .borderRadius(24)
        .backgroundColor($r('app.color.panel_background'))
      } else {
        ForEach(this.currentEvents().slice(0, 3), (event: LifecycleEvent) => {
          EventRow({ event });
        }, (event: LifecycleEvent) => `${event.id}`)
      }
    }
    .width(184)
    .height(184)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}

/**
 * Page 3: manually queries AbilityRunningInfo.
 */
@Component
export struct SnapshotPage {
  @Prop events: LifecycleEvent[] = EMPTY_EVENTS;
  @Prop paused: boolean = false;

  build() {
    Column({ space: 8 }) {
      WatchHeader({ title: lifecycleText('page_snapshot'), page: 3, paused: this.paused });
      MainButton({
        label: lifecycleText('action_snapshot'),
        color: $r('app.color.button_primary'),
        action: () => LifecycleEventStore.captureRunningAbilities()
      });

      Column({ space: 2 }) {
        Text(latestTitle(this.events))
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_event_primary'))
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(132)

        Text(latestSource(this.events))
          .fontSize(9)
          .fontColor($r('app.color.text_event_secondary'))
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(132)

        Text(lifecycleText('label_running_abilities'))
          .fontSize(8)
          .fontColor($r('app.color.text_muted'))
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .width(132)
      }
      .width(146)
      .height(54)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .borderRadius(22)
      .backgroundColor($r('app.color.panel_background'))
    }
    .width(184)
    .height(184)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}

/**
 * Page 4: adds manual checkpoints and clears the timeline.
 */
@Component
export struct TestMarkerPage {
  @Prop events: LifecycleEvent[] = EMPTY_EVENTS;
  @Prop paused: boolean = false;

  build() {
    Column({ space: 8 }) {
      WatchHeader({ title: lifecycleText('page_test_marker'), page: 4, paused: this.paused });
      MainButton({
        label: lifecycleText('action_add_marker'),
        color: $r('app.color.button_marker'),
        action: () => {
          LifecycleEventStore.add(
            lifecycleText('title_manual_marker'),
            lifecycleText('detail_inserted_checkpoint'),
            sourceOverlay(),
            'snapshot',
            true
          );
        }
      });
      SmallButton({
        label: lifecycleText('action_clear_log'),
        color: $r('app.color.button_secondary'),
        action: () => LifecycleEventStore.clear()
      });

      Text(latestTitle(this.events))
        .fontSize(10)
        .fontColor($r('app.color.text_event_secondary'))
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(136)
    }
    .width(184)
    .height(184)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}

/**
 * Page 5: pauses or resumes normal lifecycle capture.
 */
@Component
export struct CapturePage {
  @Prop eventCount: number = 0;
  @Prop paused: boolean = false;

  build() {
    Column({ space: 8 }) {
      WatchHeader({ title: lifecycleText('page_capture'), page: 5, paused: this.paused });
      MainButton({
        label: this.paused ? lifecycleText('action_resume') : lifecycleText('action_pause'),
        color: this.paused ? $r('app.color.button_resume') : $r('app.color.button_pause'),
        action: () => LifecycleEventStore.setPaused(!this.paused)
      });

      Column({ space: 2 }) {
        Text(statusText(this.paused))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(statusColor(this.paused))
          .maxLines(1)

        Text(lifecycleText('event_count', this.eventCount))
          .fontSize(10)
          .fontColor($r('app.color.text_event_secondary'))
          .maxLines(1)
      }
      .width(146)
      .height(54)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .borderRadius(22)
      .backgroundColor($r('app.color.panel_background'))
    }
    .width(184)
    .height(184)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}
