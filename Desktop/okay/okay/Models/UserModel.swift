import Foundation
import SwiftData

enum EnglishLevel: String, Codable, CaseIterable, Sendable {
    case beginner = "初级"
    case intermediate = "中级"
    case advanced = "高级"

    var description: String {
        switch self {
        case .beginner: return "A1-A2 基础水平"
        case .intermediate: return "B1-B2 中级水平"
        case .advanced: return "C1-C2 高级水平"
        }
    }
}

enum StudyGoal: String, Codable, CaseIterable, Sendable {
    case daily = "日常英语"
    case business = "商务英语"
    case exam = "考试英语"
    case travel = "旅行英语"
    case kids = "儿童英语"

    var description: String {
        switch self {
        case .daily: return "日常交流用语"
        case .business: return "职场商务场景"
        case .exam: return "雅思/托福等考试"
        case .travel: return "旅行实用英语"
        case .kids: return "儿童启蒙英语"
        }
    }
}

/// 用户通知设置
@MainActor
struct NotificationSettings: Codable, Sendable {
    var dailyReminder: Bool
    var reminderTime: Date
    var soundEnabled: Bool
    var vibrationEnabled: Bool

    nonisolated init(
        dailyReminder: Bool = true,
        reminderTime: Date? = nil,
        soundEnabled: Bool = true,
        vibrationEnabled: Bool = true
    ) {
        self.dailyReminder = dailyReminder
        self.reminderTime = reminderTime ?? Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date()) ?? Date()
        self.soundEnabled = soundEnabled
        self.vibrationEnabled = vibrationEnabled
    }

    nonisolated static var `default`: NotificationSettings {
        NotificationSettings()
    }
}

enum AppTheme: String, Codable, CaseIterable, Sendable {
    case system = "系统默认"
    case light = "浅色模式"
    case dark = "深色模式"
}

@Model
class UserModel {
    var id: UUID
    var name: String
    var avatar: String
    var joinDate: Date

    var currentLevel: EnglishLevel
    var studyGoal: StudyGoal
    var targetDailyMinutes: Int
    var currentStreakDays: Int
    var longestStreakDays: Int
    var totalStudyDays: Int

    var totalWordsLearned: Int
    var totalLessonsCompleted: Int
    var totalStudyTime: TimeInterval
    var averageAccuracy: Double

    var notificationSettings: NotificationSettings
    var appTheme: AppTheme
    var language: String
    var autoPlayAudio: Bool
    var showPhonetics: Bool

    var lastStudyDate: Date?
    var isPremium: Bool
    var appVersion: String

    init(
        id: UUID = UUID(),
        name: String = "学习者",
        avatar: String = "person.circle.fill",
        joinDate: Date = Date(),
        currentLevel: EnglishLevel = .beginner,
        studyGoal: StudyGoal = .daily,
        targetDailyMinutes: Int = 30,
        currentStreakDays: Int = 0,
        longestStreakDays: Int = 0,
        totalStudyDays: Int = 0,
        totalWordsLearned: Int = 0,
        totalLessonsCompleted: Int = 0,
        totalStudyTime: TimeInterval = 0,
        averageAccuracy: Double = 0.0,
        notificationSettings: NotificationSettings = .default,
        appTheme: AppTheme = .system,
        language: String = "zh-CN",
        autoPlayAudio: Bool = true,
        showPhonetics: Bool = true,
        lastStudyDate: Date? = nil,
        isPremium: Bool = false,
        appVersion: String = "1.0.0"
    ) {
        self.id = id
        self.name = name
        self.avatar = avatar
        self.joinDate = joinDate
        self.currentLevel = currentLevel
        self.studyGoal = studyGoal
        self.targetDailyMinutes = targetDailyMinutes
        self.currentStreakDays = currentStreakDays
        self.longestStreakDays = longestStreakDays
        self.totalStudyDays = totalStudyDays
        self.totalWordsLearned = totalWordsLearned
        self.totalLessonsCompleted = totalLessonsCompleted
        self.totalStudyTime = totalStudyTime
        self.averageAccuracy = averageAccuracy
        self.notificationSettings = notificationSettings
        self.appTheme = appTheme
        self.language = language
        self.autoPlayAudio = autoPlayAudio
        self.showPhonetics = showPhonetics
        self.lastStudyDate = lastStudyDate
        self.isPremium = isPremium
        self.appVersion = appVersion
    }

    func updateStreak() {
        let calendar = Calendar.current
        let now = Date()

        if let lastDate = lastStudyDate {
            if calendar.isDateInToday(lastDate) {
                return
            } else if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
                      calendar.isDate(lastDate, inSameDayAs: yesterday) {
                currentStreakDays += 1
                longestStreakDays = max(longestStreakDays, currentStreakDays)
            } else {
                currentStreakDays = 1
            }
        } else {
            currentStreakDays = 1
        }

        lastStudyDate = now
        totalStudyDays += 1
    }

    func addStudyTime(_ minutes: Int) {
        totalStudyTime += TimeInterval(minutes * 60)
    }

    func updateStats(wordsLearned: Int = 0, lessonsCompleted: Int = 0, accuracy: Double? = nil) {
        totalWordsLearned += wordsLearned
        totalLessonsCompleted += lessonsCompleted

        if let accuracy = accuracy {
            let totalLessons = totalLessonsCompleted
            if totalLessons > 0 {
                averageAccuracy = ((averageAccuracy * Double(totalLessons - 1)) + accuracy) / Double(totalLessons)
            }
        }
    }

    func resetDailyGoal(minutes: Int) {
        targetDailyMinutes = minutes
    }

    func upgradeToPremium() {
        isPremium = true
    }
}

// UserModel automatically conforms to Identifiable through @Model macro

extension UserModel {
    static func createDefaultUser() -> UserModel {
        UserModel(
            name: "新用户",
            currentLevel: .beginner,
            studyGoal: .daily,
            targetDailyMinutes: 30
        )
    }
}

