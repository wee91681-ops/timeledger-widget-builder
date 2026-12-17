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

private struct WidgetPalette {
  let cardTop: Color
  let cardBottom: Color
  let jobDot: Color
  let jobName: Color
  let labelMuted: Color
  let amountColor: Color
  let metaText: Color
  let primaryBg: Color
  let primaryFg: Color
  let secondaryBg: Color
  let secondaryFg: Color
  let secondaryBorder: Color
  let activeClock: Color

  static let light = WidgetPalette(
    // 对齐 App 日间模式（清透暖白纸感 + 中国财务红收入 + 暖陶土橙主按钮）
    cardTop: Color(red: 255.0 / 255.0, green: 255.0 / 255.0, blue: 255.0 / 255.0),
    cardBottom: Color(red: 247.0 / 255.0, green: 246.0 / 255.0, blue: 242.0 / 255.0),
    jobDot: Color(red: 194.0 / 255.0, green: 65.0 / 255.0, blue: 12.0 / 255.0),
    jobName: Color(red: 28.0 / 255.0, green: 32.0 / 255.0, blue: 38.0 / 255.0),
    labelMuted: Color(red: 82.0 / 255.0, green: 91.0 / 255.0, blue: 102.0 / 255.0),
    amountColor: Color(red: 207.0 / 255.0, green: 51.0 / 255.0, blue: 39.0 / 255.0),
    metaText: Color(red: 132.0 / 255.0, green: 141.0 / 255.0, blue: 153.0 / 255.0),
    primaryBg: Color(red: 194.0 / 255.0, green: 65.0 / 255.0, blue: 12.0 / 255.0),
    primaryFg: Color.white,
    secondaryBg: Color(red: 240.0 / 255.0, green: 239.0 / 255.0, blue: 233.0 / 255.0),
    secondaryFg: Color(red: 28.0 / 255.0, green: 32.0 / 255.0, blue: 38.0 / 255.0),
    secondaryBorder: Color(red: 228.0 / 255.0, green: 226.0 / 255.0, blue: 218.0 / 255.0),
    activeClock: Color(red: 10.0 / 255.0, green: 117.0 / 255.0, blue: 80.0 / 255.0)
  )

  static let dark = WidgetPalette(
    // 对齐 App 夜间深色模式（低眩光暖炭灰材质 + 亮财务红收入 + 亮陶土橙主按钮）
    cardTop: Color(red: 29.0 / 255.0, green: 33.0 / 255.0, blue: 38.0 / 255.0),
    cardBottom: Color(red: 19.0 / 255.0, green: 22.0 / 255.0, blue: 26.0 / 255.0),
    jobDot: Color(red: 251.0 / 255.0, green: 146.0 / 255.0, blue: 60.0 / 255.0),
    jobName: Color(red: 242.0 / 255.0, green: 244.0 / 255.0, blue: 246.0 / 255.0),
    labelMuted: Color(red: 174.0 / 255.0, green: 181.0 / 255.0, blue: 191.0 / 255.0),
    amountColor: Color(red: 248.0 / 255.0, green: 113.0 / 255.0, blue: 113.0 / 255.0),
    metaText: Color(red: 125.0 / 255.0, green: 133.0 / 255.0, blue: 144.0 / 255.0),
    primaryBg: Color(red: 234.0 / 255.0, green: 88.0 / 255.0, blue: 12.0 / 255.0),
    primaryFg: Color.white,
    secondaryBg: Color(red: 38.0 / 255.0, green: 43.0 / 255.0, blue: 50.0 / 255.0),
    secondaryFg: Color(red: 242.0 / 255.0, green: 244.0 / 255.0, blue: 246.0 / 255.0),
    secondaryBorder: Color.white.opacity(0.12),
    activeClock: Color(red: 52.0 / 255.0, green: 211.0 / 255.0, blue: 153.0 / 255.0)
  )
}

struct TimeLedgerWidgetEntryView: View {
  @Environment(\.widgetFamily) var family
  @Environment(\.colorScheme) private var systemColorScheme
  let entry: TimeLedgerEntry

  private var isDark: Bool {
    switch entry.snapshot.themePreference {
    case "dark":
      return true
    case "light":
      return false
    default:
      return systemColorScheme == .dark
    }
  }

  private var preferredColorScheme: ColorScheme? {
    switch entry.snapshot.themePreference {
    case "dark":
      return .dark
    case "light":
      return .light
    default:
      return nil
    }
  }

  private var palette: WidgetPalette {
    isDark ? .dark : .light
  }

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
      LinearGradient(colors: [palette.cardTop, palette.cardBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    .preferredColorScheme(preferredColorScheme)
    .widgetURL(smallTargetUrl)
  }

  // Note: Apple HIG treats .systemSmall as a single tap target routed via .widgetURL(_:)
  private var smallLayout: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(spacing: 6) {
        Circle()
          .fill(isClocking ? palette.activeClock : palette.jobDot)
          .frame(width: 7, height: 7)
        Text(truncateJobName(entry.snapshot.jobName))
          .font(.system(size: 13, weight: .semibold))
          .foregroundColor(palette.jobName)
          .lineLimit(1)
          .minimumScaleFactor(0.85)
        Spacer()
      }

      Spacer(minLength: 2)

      Text("本月赚了")
        .font(.system(size: 11, weight: .medium))
        .foregroundColor(palette.labelMuted)

      Text(formatFen(entry.snapshot.monthIncomeFen, masked: entry.snapshot.privacyMasked))
        .font(.system(size: 20, weight: .bold, design: .rounded))
        .monospacedDigit()
        .foregroundColor(palette.amountColor)
        .minimumScaleFactor(0.7)
        .lineLimit(1)

      Spacer(minLength: 2)

      HStack(spacing: 4) {
        Image(systemName: isClocking ? "clock.fill" : "plus")
          .font(.system(size: 11, weight: .bold))
        Text(isClocking ? "打卡中" : "记一笔")
          .font(.system(size: 12, weight: .semibold))
      }
      .foregroundColor(palette.primaryFg)
      .frame(maxWidth: .infinity, minHeight: 30)
      .background(palette.primaryBg)
      .clipShape(Capsule())
    }
    .padding(14)
  }

  private var mediumLayout: some View {
    HStack(spacing: 14) {
      VStack(alignment: .leading, spacing: 6) {
        HStack(spacing: 6) {
          Circle()
            .fill(isClocking ? palette.activeClock : palette.jobDot)
            .frame(width: 7, height: 7)
          Text(truncateJobName(entry.snapshot.jobName))
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(palette.jobName)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
        }

        Text("本月赚了")
          .font(.system(size: 11, weight: .medium))
          .foregroundColor(palette.labelMuted)

        Text(formatFen(entry.snapshot.monthIncomeFen, masked: entry.snapshot.privacyMasked))
          .font(.system(size: 24, weight: .bold, design: .rounded))
          .monospacedDigit()
          .foregroundColor(palette.amountColor)
          .minimumScaleFactor(0.75)
          .lineLimit(1)

        HStack(spacing: 10) {
          Text("待结 \(formatFen(entry.snapshot.pendingSettleFen, masked: entry.snapshot.privacyMasked))")
            .font(.system(size: 11))
            .monospacedDigit()
            .foregroundColor(palette.metaText)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
          Text("今日 \(formatHours(entry.snapshot.todayWorkMinutes))")
            .font(.system(size: 11))
            .monospacedDigit()
            .foregroundColor(palette.metaText)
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
          .foregroundColor(palette.primaryFg)
          .frame(width: 110, height: 42)
          .background(palette.primaryBg)
          .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }

        Link(destination: URL(string: "timeledger://settle")!) {
          HStack(spacing: 5) {
            Image(systemName: "doc.text.fill")
              .font(.system(size: 12, weight: .semibold))
            Text("对账")
              .font(.system(size: 13, weight: .semibold))
          }
          .foregroundColor(palette.secondaryFg)
          .frame(width: 110, height: 42)
          .background(palette.secondaryBg)
          .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(palette.secondaryBorder, lineWidth: 1))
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
    .description("一眼掌握本月收入与工时，桌面一键快捷记工与对账。")
    .supportedFamilies([.systemSmall, .systemMedium])
    .timeLedgerContentMarginsDisabled()
  }
}
