import SwiftUI
import WidgetKit

struct TimeLedgerEntry: TimelineEntry {
  let date: Date
  let snapshot: TimeLedgerWidgetSnapshot
}

struct TimeLedgerTimelineProvider: TimelineProvider {
  func placeholder(in context: Context) -> TimeLedgerEntry {
    TimeLedgerEntry(date: Date(), snapshot: .placeholder)
  }

  func getSnapshot(in context: Context, completion: @escaping (TimeLedgerEntry) -> Void) {
    let snap = AppGroupStore.shared.loadSnapshot()
    completion(TimeLedgerEntry(date: Date(), snapshot: snap))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<TimeLedgerEntry>) -> Void) {
    let snap = AppGroupStore.shared.loadSnapshot()
    let now = Date()
    let entry = TimeLedgerEntry(date: now, snapshot: snap)
    let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: now) ?? now.addingTimeInterval(900)
    completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
  }
}

private func formatFen(_ fen: Int, masked: Bool) -> String {
  if masked { return "****" }
  let yuan = Double(fen) / 100.0
  let formatter = NumberFormatter()
  formatter.numberStyle = .decimal
  formatter.minimumFractionDigits = 2
  formatter.maximumFractionDigits = 2
  let str = formatter.string(from: NSNumber(value: yuan)) ?? String(format: "%.2f", yuan)
  return "¥ \(str)"
}

private func formatHours(_ minutes: Int) -> String {
  let hours = Double(max(0, minutes)) / 60.0
  return String(format: "%.1fh", hours)
}

private func truncateJobName(_ name: String) -> String {
  let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
  if clean.isEmpty { return "工时记账" }
  if clean.count <= 6 { return clean }
  return String(clean.prefix(6))
}

private extension View {
  @ViewBuilder
  func timeLedgerWidgetBackground<Background: View>(
    @ViewBuilder _ background: () -> Background
  ) -> some View {
    if #available(iOS 17.0, *) {
      self.containerBackground(for: .widget, content: background)
    } else {
      ZStack {
        background()
        self
      }
    }
  }
}

private extension WidgetConfiguration {
  func timeLedgerContentMarginsDisabled() -> some WidgetConfiguration {
    if #available(iOS 17.0, *) {
      return self.contentMarginsDisabled()
    } else {
      return self
    }
  }
}

struct TimeLedgerWidgetEntryView: View {
  @Environment(\.widgetFamily) var family
  let entry: TimeLedgerEntry

  private let amountColor = Color.white
  private let labelMuted = Color(red: 254.0 / 255.0, green: 215.0 / 255.0, blue: 170.0 / 255.0)
  private let primaryAction = Color(red: 194.0 / 255.0, green: 65.0 / 255.0, blue: 12.0 / 255.0)
  private let activeClock = Color(red: 16.0 / 255.0, green: 185.0 / 255.0, blue: 129.0 / 255.0)
  private let cardTop = Color(red: 217.0 / 255.0, green: 83.0 / 255.0, blue: 30.0 / 255.0)
  private let cardBottom = Color(red: 168.0 / 255.0, green: 54.0 / 255.0, blue: 11.0 / 255.0)

  private var isClocking: Bool {
    entry.snapshot.clockStatus == "RUNNING" || entry.snapshot.clockStatus == "PAUSED"
  }

  private var smallTargetUrl: URL {
    URL(string: isClocking ? "timeledger://clock" : "timeledger://quick-log")!
  }

  var body: some View {
    Group {
      if family == .systemSmall {
        smallLayout
      } else {
        mediumLayout
      }
    }
    .timeLedgerWidgetBackground {
      LinearGradient(colors: [cardTop, cardBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    .widgetURL(smallTargetUrl)
  }

  // Note: Apple HIG treats .systemSmall as a single tap target routed via .widgetURL(_:)
  private var smallLayout: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(spacing: 6) {
        Circle()
          .fill(isClocking ? activeClock : Color.white.opacity(0.9))
          .frame(width: 7, height: 7)
        Text(truncateJobName(entry.snapshot.jobName))
          .font(.system(size: 13, weight: .semibold))
          .foregroundColor(labelMuted)
          .lineLimit(1)
          .minimumScaleFactor(0.85)
        Spacer()
      }

      Spacer(minLength: 2)

      Text("本月赚了")
        .font(.system(size: 11, weight: .medium))
        .foregroundColor(Color.white.opacity(0.8))

      Text(formatFen(entry.snapshot.monthIncomeFen, masked: entry.snapshot.privacyMasked))
        .font(.system(size: 20, weight: .bold, design: .rounded))
        .monospacedDigit()
        .foregroundColor(amountColor)
        .minimumScaleFactor(0.7)
        .lineLimit(1)

      Spacer(minLength: 2)

      HStack(spacing: 4) {
        Image(systemName: isClocking ? "clock.fill" : "plus")
          .font(.system(size: 11, weight: .bold))
        Text(isClocking ? "打卡中" : "记一笔")
          .font(.system(size: 12, weight: .semibold))
      }
      .foregroundColor(primaryAction)
      .frame(maxWidth: .infinity, minHeight: 30)
      .background(Color.white)
      .clipShape(Capsule())
    }
    .padding(14)
  }

  private var mediumLayout: some View {
    HStack(spacing: 14) {
      VStack(alignment: .leading, spacing: 6) {
        HStack(spacing: 6) {
          Circle()
            .fill(isClocking ? activeClock : Color.white.opacity(0.9))
            .frame(width: 7, height: 7)
          Text(truncateJobName(entry.snapshot.jobName))
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(labelMuted)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
        }

        Text("本月赚了")
          .font(.system(size: 11, weight: .medium))
          .foregroundColor(Color.white.opacity(0.8))

        Text(formatFen(entry.snapshot.monthIncomeFen, masked: entry.snapshot.privacyMasked))
          .font(.system(size: 24, weight: .bold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(amountColor)
          .minimumScaleFactor(0.75)
          .lineLimit(1)

        HStack(spacing: 10) {
          Text("待结 \(formatFen(entry.snapshot.pendingSettleFen, masked: entry.snapshot.privacyMasked))")
            .font(.system(size: 11))
            .monospacedDigit()
            .foregroundColor(labelMuted)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
          Text("今日 \(formatHours(entry.snapshot.todayWorkMinutes))")
            .font(.system(size: 11))
            .monospacedDigit()
            .foregroundColor(labelMuted)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      VStack(spacing: 10) {
        Link(destination: URL(string: "timeledger://quick-log")!) {
          HStack(spacing: 5) {
            Image(systemName: "plus")
              .font(.system(size: 13, weight: .bold))
            Text("记一笔")
              .font(.system(size: 13, weight: .bold))
          }
          .foregroundColor(primaryAction)
          .frame(width: 110, height: 42)
          .background(Color.white)
          .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }

        Link(destination: URL(string: "timeledger://clock")!) {
          HStack(spacing: 5) {
            Image(systemName: "clock.fill")
              .font(.system(size: 12, weight: .semibold))
            Text(isClocking ? "去结算" : "打卡")
              .font(.system(size: 13, weight: .semibold))
          }
          .foregroundColor(.white)
          .frame(width: 110, height: 42)
          .background(Color.white.opacity(0.18))
          .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.35), lineWidth: 1))
          .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
      }
    }
    .padding(16)
  }
}

@main
struct TimeLedgerWidgetExtension: Widget {
  let kind: String = "TimeLedgerWidgetExtension"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: TimeLedgerTimelineProvider()) { entry in
      TimeLedgerWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("工时记账")
    .description("一眼掌握本月收入与工时，桌面一键快捷记工打卡。")
    .supportedFamilies([.systemSmall, .systemMedium])
    .timeLedgerContentMarginsDisabled()
  }
}
