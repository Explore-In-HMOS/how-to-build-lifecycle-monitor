import { LifecycleEvent } from '../common/LifecycleModel';
import { lifecycleText } from '../common/LifecycleResources';
import {
  EMPTY_EVENTS,
  latestSource,
  latestTitle,
  latestTone,
  statusColor,
  toneColor,
  toneLabel
} from './LifecycleUiSupport';

/**
 * Compact page header used by every watch screen.
 *
 * The status is a colored dot instead of text because the title, page count, and
 * indicator must all fit inside a small circular safe area.
 */
@Component
export struct WatchHeader {
  @Prop title: string = '';
  @Prop page: number = 1;
  @Prop paused: boolean = false;

  build() {
    Column({ space: 3 }) {
      Row({ space: 4 }) {
        Circle()
          .width(7)
          .height(7)
          .fill(statusColor(this.paused))

        Text(this.title)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_header_primary'))
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(90)

        Text(`${this.page}/5`)
          .fontSize(8)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_header_secondary'))
          .textAlign(TextAlign.Center)
          .width(24)
          .maxLines(1)
      }
      .width(132)
      .height(14)
      .alignItems(VerticalAlign.Center)

      PageDots({ page: this.page - 1 });
    }
    .width(148)
    .height(24)
    .alignItems(HorizontalAlign.Center)
  }
}

@Component
export struct PageDots {
  @Prop page: number = 0;

  build() {
    Row({ space: 4 }) {
      ForEach([0, 1, 2, 3, 4], (index: number) => {
        Circle()
          .width(this.page === index ? 6 : 4)
          .height(this.page === index ? 6 : 4)
          .fill(this.page === index ? $r('app.color.accent_primary') : $r('app.color.page_dot_inactive'))
      }, (index: number) => `${index}`)
    }
    .width(44)
    .height(6)
    .justifyContent(FlexAlign.Center)
  }
}

@Component
export struct StateBadge {
  @Prop label: string = '';
  @Prop color: ResourceColor = $r('app.color.accent_primary');

  build() {
    Text(this.label)
      .fontSize(10)
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.text_on_accent'))
      .textAlign(TextAlign.Center)
      .width(54)
      .height(22)
      .borderRadius(11)
      .backgroundColor(this.color)
  }
}

/**
 * Large single-action button sized for thumb taps on a watch.
 */
@Component
export struct MainButton {
  @Prop label: string = '';
  @Prop color: ResourceColor = $r('app.color.button_primary');
  action: () => void = () => {};

  build() {
    Button(this.label)
      .width(136)
      .height(46)
      .fontSize(15)
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.text_primary'))
      .borderRadius(23)
      .backgroundColor(this.color)
      .onClick(this.action)
  }
}

@Component
export struct SmallButton {
  @Prop label: string = '';
  @Prop color: ResourceColor = $r('app.color.button_secondary');
  action: () => void = () => {};

  build() {
    Button(this.label)
      .width(136)
      .height(36)
      .fontSize(13)
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.text_primary'))
      .borderRadius(18)
      .backgroundColor(this.color)
      .onClick(this.action)
  }
}

/**
 * Compact event row for the Event Log page.
 *
 * The row favors event title and time. Full detail remains searchable in hilog
 * through the same LM_EVENT stream.
 */
@Component
export struct EventRow {
  @Prop event: LifecycleEvent = {
    id: 0,
    time: '',
    title: '',
    detail: '',
    source: '',
    tone: 'snapshot'
  };

  build() {
    Row({ space: 5 }) {
      Text(toneLabel(this.event.tone))
        .fontSize(8)
        .fontWeight(FontWeight.Bold)
        .fontColor(toneColor(this.event.tone))
        .textAlign(TextAlign.Center)
        .width(31)
        .maxLines(1)

      Column({ space: 1 }) {
        Text(this.event.title)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_event_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(102)

        Text(this.event.time.substring(0, 8))
          .fontSize(8)
          .fontColor($r('app.color.text_event_secondary'))
          .maxLines(1)
          .width(102)
      }
    }
    .width(146)
    .height(30)
    .padding({ left: 6, right: 6 })
    .borderRadius(15)
    .backgroundColor($r('app.color.event_row_background'))
  }
}

@Component
export struct LatestCard {
  @Prop events: LifecycleEvent[] = EMPTY_EVENTS;

  build() {
    Column({ space: 3 }) {
      Text(lifecycleText('label_latest_event'))
        .fontSize(9)
        .fontColor($r('app.color.text_event_secondary'))
        .maxLines(1)

      StateBadge({
        label: toneLabel(latestTone(this.events)),
        color: toneColor(latestTone(this.events))
      });

      Text(latestTitle(this.events))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .textAlign(TextAlign.Center)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(134)

      Text(latestSource(this.events))
        .fontSize(9)
        .fontColor($r('app.color.text_source'))
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(134)
    }
    .width(148)
    .height(108)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .borderRadius(28)
    .border({ width: 2, color: toneColor(latestTone(this.events)) })
    .backgroundColor($r('app.color.panel_background'))
  }
}
