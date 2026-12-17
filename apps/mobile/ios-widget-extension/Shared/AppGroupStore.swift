import Foundation

public struct TimeLedgerWidgetSnapshot: Codable, Sendable {
  public let jobName: String
  public let monthIncomeFen: Int
  public let todayIncomeFen: Int
  public let todayWorkMinutes: Int
  public let pendingSettleFen: Int
  public let privacyMasked: Bool
  public let clockStatus: String
  public let clockStartedAtMs: Double?
  public let totalPausedSeconds: Int
  public let isVip: Bool
  public let themePreference: String?
  public let updatedAt: String

  public init(
    jobName: String,
    monthIncomeFen: Int,
    todayIncomeFen: Int,
    todayWorkMinutes: Int,
    pendingSettleFen: Int,
    privacyMasked: Bool,
    clockStatus: String,
    clockStartedAtMs: Double?,
    totalPausedSeconds: Int,
    isVip: Bool,
    themePreference: String? = "system",
    updatedAt: String
  ) {
    self.jobName = jobName
    self.monthIncomeFen = monthIncomeFen
    self.todayIncomeFen = todayIncomeFen
    self.todayWorkMinutes = todayWorkMinutes
    self.pendingSettleFen = pendingSettleFen
    self.privacyMasked = privacyMasked
    self.clockStatus = clockStatus
    self.clockStartedAtMs = clockStartedAtMs
    self.totalPausedSeconds = totalPausedSeconds
    self.isVip = isVip
    self.themePreference = themePreference
    self.updatedAt = updatedAt
  }

  public static let placeholder = TimeLedgerWidgetSnapshot(
    jobName: "通用工种",
    monthIncomeFen: 0,
    todayIncomeFen: 0,
    todayWorkMinutes: 0,
    pendingSettleFen: 0,
    privacyMasked: false,
    clockStatus: "IDLE",
    clockStartedAtMs: nil,
    totalPausedSeconds: 0,
    isVip: false,
    themePreference: "system",
    updatedAt: ""
  )
}

public final class AppGroupStore: @unchecked Sendable {
  public static let shared = AppGroupStore()
  public static let defaultSuiteName = "group.cn.yazihe.timeledger"
  private static let storageKey = "timeledger.widget.snapshot.v1"

  private init() {}

  public func configuredSuiteName(overrideId: String? = nil) -> String {
    if let explicit = overrideId?.trimmingCharacters(in: .whitespacesAndNewlines),
       !explicit.isEmpty {
      return explicit
    }
    if let configured = Bundle.main.object(forInfoDictionaryKey: "TLAppGroupId") as? String {
      let clean = configured.trimmingCharacters(in: .whitespacesAndNewlines)
      if !clean.isEmpty && !clean.hasPrefix("$(") {
        return clean
      }
    }
    return AppGroupStore.defaultSuiteName
  }

  public func loadSnapshot(appGroupId: String? = nil) -> TimeLedgerWidgetSnapshot {
    let suite = configuredSuiteName(overrideId: appGroupId)
    if let containerUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: suite) {
      let fileUrl = containerUrl.appendingPathComponent("widget_snapshot.json")
      if let data = try? Data(contentsOf: fileUrl),
         let decoded = try? JSONDecoder().decode(TimeLedgerWidgetSnapshot.self, from: data) {
        return decoded
      }
    }
    if let defaults = UserDefaults(suiteName: suite),
       let jsonStr = defaults.string(forKey: AppGroupStore.storageKey),
       let data = jsonStr.data(using: .utf8),
       let decoded = try? JSONDecoder().decode(TimeLedgerWidgetSnapshot.self, from: data) {
      return decoded
    }
    return .placeholder
  }
}
