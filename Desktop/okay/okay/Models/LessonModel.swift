import Foundation
import SwiftData

enum QuestionType: String, Codable, CaseIterable {
    case multipleChoice = "选择题"
    case fillInBlank = "填空题"
    case listening = "听力题"
    case speaking = "口语题"

    var unitDescription: String {
        switch self {
        case .multipleChoice: return "从多个选项中选择正确答案"
        case .fillInBlank: return "根据上下文填写缺失的单词"
        case .listening: return "听音频选择正确答案"
        case .speaking: return "朗读或回答问题"
        }
    }

    var points: Int {
        switch self {
        case .multipleChoice: return 10
        case .fillInBlank: return 15
        case .listening: return 20
        case .speaking: return 25
        }
    }
}

enum DifficultyLevel: String, Codable, CaseIterable {
    case level1 = "Level 1"
    case level2 = "Level 2"
    case level3 = "Level 3"

    var unitDescription: String {
        switch self {
        case .level1: return "初级 - 基础词汇和语法"
        case .level2: return "中级 - 日常会话和表达"
        case .level3: return "高级 - 复杂表达和专业话题"
        }
    }

    var order: Int {
        switch self {
        case .level1: return 1
        case .level2: return 2
        case .level3: return 3
        }
    }
}

@Model
class CourseModel {
    var id: UUID
    var title: String
    var courseDescription: String
    var difficulty: DifficultyLevel
    var icon: String
    var color: String
    var order: Int
    var totalUnits: Int
    var estimatedHours: Int

    var isPreloaded: Bool
    var version: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \UnitModel.course)
    var units: [UnitModel] = []

    init(
        id: UUID = UUID(),
        title: String,
        courseDescription: String,
        difficulty: DifficultyLevel,
        icon: String,
        color: String,
        order: Int,
        totalUnits: Int = 10,
        estimatedHours: Int = 50,
        isPreloaded: Bool = true,
        version: String = "1.0.0",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.courseDescription = courseDescription
        self.difficulty = difficulty
        self.icon = icon
        self.color = color
        self.order = order
        self.totalUnits = totalUnits
        self.estimatedHours = estimatedHours
        self.isPreloaded = isPreloaded
        self.version = version
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    func completedUnitsCount() -> Int {
        units.filter { $0.isCompleted }.count
    }

    func overallProgress() -> Double {
        guard !units.isEmpty else { return 0.0 }
        let totalLessons = units.reduce(0) { $0 + $1.lessons.count }
        let completedLessons = units.reduce(0) { count, unit in
            count + unit.lessons.filter { $0.isCompleted }.count
        }
        return totalLessons > 0 ? Double(completedLessons) / Double(totalLessons) : 0.0
    }
}


@Model
class UnitModel {
    var id: UUID
    var title: String
    var unitDescription: String
    var unitNumber: Int
    var order: Int

    var totalLessons: Int
    var requiredUnits: [UUID]

    var isPreloaded: Bool
    var isUnlocked: Bool
    var isCompleted: Bool
    var unlockedAt: Date?

    var course: CourseModel?
    @Relationship(deleteRule: .cascade, inverse: \LessonModel.unit)
    var lessons: [LessonModel] = []

    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        unitNumber: Int,
        order: Int,
        totalLessons: Int = 5,
        requiredUnits: [UUID] = [],
        isPreloaded: Bool = true,
        isUnlocked: Bool = true,
        isCompleted: Bool = false,
        unlockedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.unitDescription = description
        self.unitNumber = unitNumber
        self.order = order
        self.totalLessons = totalLessons
        self.requiredUnits = requiredUnits
        self.isPreloaded = isPreloaded
        self.isUnlocked = isUnlocked
        self.isCompleted = isCompleted
        self.unlockedAt = unlockedAt
    }

    func unlock() {
        isUnlocked = true
        unlockedAt = Date()
    }

    func complete() {
        isCompleted = true
    }

    func canUnlock(availableUnits: [UnitModel]) -> Bool {
        for requiredUnitId in requiredUnits {
            if let requiredUnit = availableUnits.first(where: { $0.id == requiredUnitId }) {
                if !requiredUnit.isCompleted {
                    return false
                }
            } else {
                return false
            }
        }
        return true
    }
}


@Model
class LessonModel {
    var id: UUID
    var title: String
    var unitDescription: String
    var lessonNumber: Int
    var order: Int

    var topic: String
    var grammarPoints: [String]
    var vocabularyCount: Int

    var isCompleted: Bool
    var isUnlocked: Bool
    var completedAt: Date?
    var bestScore: Int
    var attempts: Int
    var averageTimeSpent: TimeInterval

    var isPreloaded: Bool
    var audioFileName: String?

    var unit: UnitModel?
    @Relationship(deleteRule: .cascade, inverse: \QuestionModel.lesson)
    var questions: [QuestionModel] = []

    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        lessonNumber: Int,
        order: Int,
        topic: String,
        grammarPoints: [String] = [],
        vocabularyCount: Int = 10,
        isCompleted: Bool = false,
        isUnlocked: Bool = true,
        completedAt: Date? = nil,
        bestScore: Int = 0,
        attempts: Int = 0,
        averageTimeSpent: TimeInterval = 0,
        isPreloaded: Bool = true,
        audioFileName: String? = nil
    ) {
        self.id = id
        self.title = title
        self.unitDescription = description
        self.lessonNumber = lessonNumber
        self.order = order
        self.topic = topic
        self.grammarPoints = grammarPoints
        self.vocabularyCount = vocabularyCount
        self.isCompleted = isCompleted
        self.isUnlocked = isUnlocked
        self.completedAt = completedAt
        self.bestScore = bestScore
        self.attempts = attempts
        self.averageTimeSpent = averageTimeSpent
        self.isPreloaded = isPreloaded
        self.audioFileName = audioFileName
    }

    func complete(score: Int, timeSpent: TimeInterval) {
        isCompleted = true
        completedAt = Date()
        attempts += 1
        bestScore = max(bestScore, score)

        if attempts > 1 {
            averageTimeSpent = ((averageTimeSpent * Double(attempts - 1)) + timeSpent) / Double(attempts)
        } else {
            averageTimeSpent = timeSpent
        }
    }

    func totalPoints() -> Int {
        questions.reduce(0) { $0 + $1.points }
    }

    func completionRate() -> Double {
        guard !questions.isEmpty else { return 0.0 }
        let completedQuestions = questions.filter { $0.isAnsweredCorrectly }
        return Double(completedQuestions.count) / Double(questions.count)
    }
}


@Model
class QuestionModel {
    var id: UUID
    var questionText: String
    var questionType: QuestionType
    var order: Int

    var options: [String]
    var correctAnswer: String
    var correctAnswers: [String]
    var explanation: String

    var imageName: String?
    var audioFileName: String?
    var hint: String?

    var timesAttempted: Int
    var timesCorrect: Int
    var isAnsweredCorrectly: Bool
    var averageTimeSpent: TimeInterval

    var isPreloaded: Bool
    var difficulty: Int
    var points: Int

    var lesson: LessonModel?

    init(
        id: UUID = UUID(),
        questionText: String,
        questionType: QuestionType,
        order: Int,
        options: [String] = [],
        correctAnswer: String = "",
        correctAnswers: [String] = [],
        explanation: String = "",
        imageName: String? = nil,
        audioFileName: String? = nil,
        hint: String? = nil,
        timesAttempted: Int = 0,
        timesCorrect: Int = 0,
        isAnsweredCorrectly: Bool = false,
        averageTimeSpent: TimeInterval = 0,
        isPreloaded: Bool = true,
        difficulty: Int = 5,
        points: Int? = nil
    ) {
        self.id = id
        self.questionText = questionText
        self.questionType = questionType
        self.order = order
        self.options = options
        self.correctAnswer = correctAnswer
        self.correctAnswers = correctAnswers
        self.explanation = explanation
        self.imageName = imageName
        self.audioFileName = audioFileName
        self.hint = hint
        self.timesAttempted = timesAttempted
        self.timesCorrect = timesCorrect
        self.isAnsweredCorrectly = isAnsweredCorrectly
        self.averageTimeSpent = averageTimeSpent
        self.isPreloaded = isPreloaded
        self.difficulty = difficulty
        self.points = points ?? questionType.points
    }

    func recordAnswer(isCorrect: Bool, timeSpent: TimeInterval) {
        timesAttempted += 1

        if isCorrect {
            timesCorrect += 1
            isAnsweredCorrectly = true
        }

        if timesAttempted > 1 {
            averageTimeSpent = ((averageTimeSpent * Double(timesAttempted - 1)) + timeSpent) / Double(timesAttempted)
        } else {
            averageTimeSpent = timeSpent
        }
    }

    func accuracy() -> Double {
        guard timesAttempted > 0 else { return 0.0 }
        return Double(timesCorrect) / Double(timesAttempted)
    }

    func checkAnswer(_ userAnswer: String) -> Bool {
        switch questionType {
        case .multipleChoice:
            return userAnswer == correctAnswer
        case .fillInBlank:
            return correctAnswers.contains(userAnswer.lowercased())
        case .listening:
            return userAnswer == correctAnswer
        case .speaking:
            return correctAnswers.contains { answer in
                userAnswer.lowercased().contains(answer.lowercased()) || answer.lowercased().contains(userAnswer.lowercased())
            }
        }
    }
}


