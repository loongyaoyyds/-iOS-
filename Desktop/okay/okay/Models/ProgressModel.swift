import Foundation
import SwiftData

enum AchievementType: String, Codable, CaseIterable {
    case streak = "连续学习"
    case words = "单词大师"
    case lessons = "课程达人"
    case time = "学习时长"
    case accuracy = "准确率"
    case speed = "速度之星"

    var achievementDescription: String {
        switch self {
        case .streak: return "连续学习天数成就"
        case .words: return "单词学习数量成就"
        case .lessons: return "课程完成数量成就"
        case .time: return "累计学习时长成就"
        case .accuracy: return "答题准确率成就"
        case .speed: return "答题速度成就"
        }
    }
}

enum AchievementLevel: String, Codable, CaseIterable {
    case bronze = "青铜"
    case silver = "白银"
    case gold = "黄金"
    case platinum = "铂金"
    case diamond = "钻石"

    var achievementDescription: String {
        return "\(self.rawValue)等级成就"
    }

    var requiredValue: Int {
        switch self {
        case .bronze: return 1
        case .silver: return 7
        case .gold: return 30
        case .platinum: return 100
        case .diamond: return 365
        }
    }
}

@Model
class AchievementModel {
    var id: UUID
    var type: AchievementType
    var level: AchievementLevel
    var title: String
    var achievementDescription: String
    var icon: String
    var points: Int

    var isUnlocked: Bool
    var unlockedAt: Date?
    var progress: Double

    var isPreloaded: Bool
    var createdAt: Date
    var updatedAt: Date

    var progressModel: ProgressModel?

    init(
        id: UUID = UUID(),
        type: AchievementType,
        level: AchievementLevel,
        title: String,
        achievementDescription: String,
        icon: String,
        points: Int,
        isUnlocked: Bool = false,
        unlockedAt: Date? = nil,
        progress: Double = 0.0,
        isPreloaded: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.type = type
        self.level = level
        self.title = title
        self.achievementDescription = achievementDescription
        self.icon = icon
        self.points = points
        self.isUnlocked = isUnlocked
        self.unlockedAt = unlockedAt
        self.progress = progress
        self.isPreloaded = isPreloaded
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    func unlock() {
        isUnlocked = true
        unlockedAt = Date()
        progress = 1.0
        updatedAt = Date()
    }

    func updateProgress(_ currentValue: Int, _ requiredValue: Int) {
        progress = min(Double(currentValue) / Double(requiredValue), 1.0)
        if progress >= 1.0 && !isUnlocked {
            unlock()
        }
        updatedAt = Date()
    }
}


@Model
class DailyStudyStats {
    var id: UUID
    var date: Date
    var studyTime: TimeInterval
    var wordsLearned: Int
    var lessonsCompleted: Int
    var questionsAnswered: Int
    var correctAnswers: Int
    var pointsEarned: Int

    var progressModel: ProgressModel?

    var accuracy: Double {
        guard questionsAnswered > 0 else { return 0.0 }
        return Double(correctAnswers) / Double(questionsAnswered)
    }

    var averageTimePerQuestion: TimeInterval {
        guard questionsAnswered > 0 else { return 0.0 }
        return studyTime / Double(questionsAnswered)
    }

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        studyTime: TimeInterval = 0,
        wordsLearned: Int = 0,
        lessonsCompleted: Int = 0,
        questionsAnswered: Int = 0,
        correctAnswers: Int = 0,
        pointsEarned: Int = 0
    ) {
        self.id = id
        self.date = date
        self.studyTime = studyTime
        self.wordsLearned = wordsLearned
        self.lessonsCompleted = lessonsCompleted
        self.questionsAnswered = questionsAnswered
        self.correctAnswers = correctAnswers
        self.pointsEarned = pointsEarned
    }

    func addStudyData(time: TimeInterval, words: Int = 0, lessons: Int = 0, questions: Int = 0, correct: Int = 0, points: Int = 0) {
        studyTime += time
        wordsLearned += words
        lessonsCompleted += lessons
        questionsAnswered += questions
        correctAnswers += correct
        pointsEarned += points
    }
}


@Model
class ProgressModel {
    var id: UUID
    var userId: UUID

    var totalStudyTime: TimeInterval
    var totalWordsLearned: Int
    var totalLessonsCompleted: Int
    var totalQuestionsAnswered: Int
    var totalCorrectAnswers: Int
    var totalPoints: Int

    var averageAccuracy: Double
    var averageTimePerLesson: TimeInterval
    var averageTimePerWord: TimeInterval

    var currentStreakDays: Int
    var longestStreakDays: Int
    var lastStudyDate: Date?

    @Relationship(deleteRule: .cascade, inverse: \AchievementModel.progressModel)
    var achievements: [AchievementModel] = []

    @Relationship(deleteRule: .cascade, inverse: \DailyStudyStats.progressModel)
    var dailyStats: [DailyStudyStats] = []

    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        userId: UUID,
        totalStudyTime: TimeInterval = 0,
        totalWordsLearned: Int = 0,
        totalLessonsCompleted: Int = 0,
        totalQuestionsAnswered: Int = 0,
        totalCorrectAnswers: Int = 0,
        totalPoints: Int = 0,
        averageAccuracy: Double = 0.0,
        averageTimePerLesson: TimeInterval = 0,
        averageTimePerWord: TimeInterval = 0,
        currentStreakDays: Int = 0,
        longestStreakDays: Int = 0,
        lastStudyDate: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.totalStudyTime = totalStudyTime
        self.totalWordsLearned = totalWordsLearned
        self.totalLessonsCompleted = totalLessonsCompleted
        self.totalQuestionsAnswered = totalQuestionsAnswered
        self.totalCorrectAnswers = totalCorrectAnswers
        self.totalPoints = totalPoints
        self.averageAccuracy = averageAccuracy
        self.averageTimePerLesson = averageTimePerLesson
        self.averageTimePerWord = averageTimePerWord
        self.currentStreakDays = currentStreakDays
        self.longestStreakDays = longestStreakDays
        self.lastStudyDate = lastStudyDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    func updateOverallStats(
        studyTime: TimeInterval,
        wordsLearned: Int,
        lessonsCompleted: Int,
        questionsAnswered: Int,
        correctAnswers: Int,
        points: Int
    ) {
        totalStudyTime += studyTime
        totalWordsLearned += wordsLearned
        totalLessonsCompleted += lessonsCompleted
        totalQuestionsAnswered += questionsAnswered
        totalCorrectAnswers += correctAnswers
        totalPoints += points

        if totalLessonsCompleted > 0 {
            averageTimePerLesson = totalStudyTime / Double(totalLessonsCompleted)
        }
        if totalWordsLearned > 0 {
            averageTimePerWord = totalStudyTime / Double(totalWordsLearned)
        }
        if totalQuestionsAnswered > 0 {
            averageAccuracy = Double(totalCorrectAnswers) / Double(totalQuestionsAnswered)
        }

        updateStreak()
        updatedAt = Date()
    }

    private func updateStreak() {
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
    }

    func addDailyStats(_ stats: DailyStudyStats) {
        dailyStats.append(stats)
        updateOverallStats(
            studyTime: stats.studyTime,
            wordsLearned: stats.wordsLearned,
            lessonsCompleted: stats.lessonsCompleted,
            questionsAnswered: stats.questionsAnswered,
            correctAnswers: stats.correctAnswers,
            points: stats.pointsEarned
        )
        updatedAt = Date()
    }

    func unlockAchievement(_ achievement: AchievementModel) {
        achievements.append(achievement)
        updatedAt = Date()
    }

    func getTodayStats() -> DailyStudyStats? {
        let today = Calendar.current.startOfDay(for: Date())
        return dailyStats.first { Calendar.current.isDate($0.date, inSameDayAs: today) }
    }

    func getLast7DaysStudyTime() -> TimeInterval {
        let calendar = Calendar.current
        let now = Date()
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now

        return dailyStats
            .filter { $0.date >= sevenDaysAgo && $0.date <= now }
            .reduce(0) { $0 + $1.studyTime }
    }

    func generateStudyReport() -> String {
        let hours = Int(totalStudyTime) / 3600
        let minutes = (Int(totalStudyTime) % 3600) / 60

        return """
        📊 学习统计报告
        📅 学习天数: \(totalLessonsCompleted)天
        ⏰ 总学习时长: \(hours)小时\(minutes)分钟
        📚 已学单词: \(totalWordsLearned)个
        🎯 课程完成: \(totalLessonsCompleted)个
        ✅ 答题正确率: \(String(format: "%.1f", averageAccuracy * 100))%
        🔥 连续学习: \(currentStreakDays)天
        🏆 获得积分: \(totalPoints)分
        🏅 解锁成就: \(achievements.filter { $0.isUnlocked }.count)个
        """
    }
}


