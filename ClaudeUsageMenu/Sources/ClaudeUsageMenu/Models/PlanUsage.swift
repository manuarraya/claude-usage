import Foundation

struct PlanUsageResponse: Codable {
    let fiveHour: UsageWindow?
    let sevenDay: UsageWindow?
    let sevenDayOauthApps: UsageWindow?
    let sevenDayOpus: UsageWindow?
    let sevenDaySonnet: UsageWindow?
    let sevenDayCowork: UsageWindow?
    let extraUsage: ExtraUsage?

    enum CodingKeys: String, CodingKey {
        case fiveHour = "five_hour"
        case sevenDay = "seven_day"
        case sevenDayOauthApps = "seven_day_oauth_apps"
        case sevenDayOpus = "seven_day_opus"
        case sevenDaySonnet = "seven_day_sonnet"
        case sevenDayCowork = "seven_day_cowork"
        case extraUsage = "extra_usage"
    }
}

struct UsageWindow: Codable {
    let utilization: Double
    let resetsAt: String

    enum CodingKeys: String, CodingKey {
        case utilization
        case resetsAt = "resets_at"
    }
}

struct ExtraUsage: Codable {
    let isEnabled: Bool
    let monthlyLimit: Double?
    let usedCredits: Double?
    let utilization: Double?

    enum CodingKeys: String, CodingKey {
        case isEnabled = "is_enabled"
        case monthlyLimit = "monthly_limit"
        case usedCredits = "used_credits"
        case utilization
    }
}

struct ProfileResponse: Codable {
    let account: AccountInfo?
    let organization: OrgInfo?
}

struct AccountInfo: Codable {
    let displayName: String?
    let hasClaudeMax: Bool?
    let hasClaudePro: Bool?

    enum CodingKeys: String, CodingKey {
        case displayName = "display_name"
        case hasClaudeMax = "has_claude_max"
        case hasClaudePro = "has_claude_pro"
    }
}

struct OrgInfo: Codable {
    let organizationType: String?
    let rateLimitTier: String?
    let subscriptionStatus: String?

    enum CodingKeys: String, CodingKey {
        case organizationType = "organization_type"
        case rateLimitTier = "rate_limit_tier"
        case subscriptionStatus = "subscription_status"
    }

    var friendlyPlanName: String {
        guard let tier = rateLimitTier else { return "Unknown" }
        if tier.contains("max_20x") { return "Max 20x" }
        if tier.contains("max_5x") { return "Max 5x" }
        if tier.contains("max") { return "Max" }
        if tier.contains("pro") { return "Pro" }
        return tier
    }
}
