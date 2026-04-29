import Foundation
import SwiftUI
import UIKit
import SwiftData

class DataPreloadService {
    static let shared = DataPreloadService()

    private init() {}

    func isFirstLaunch() -> Bool {
        let hasLaunchedBefore = UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        if !hasLaunchedBefore {
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
            return true
        }
        return false
    }

    func isDataPreloaded(modelContext: ModelContext) -> Bool {
        do {
            let courseCount = try modelContext.fetchCount(FetchDescriptor<CourseModel>())
            let userCount = try modelContext.fetchCount(FetchDescriptor<UserModel>())
            return courseCount > 0 && userCount > 0
        } catch {
            print("⚠️ 检查预置状态失败: \(error)")
            return false
        }
    }

    func preloadAllData(modelContext: ModelContext) -> Result<Void, Error> {
        print("🚀 开始完整数据预置流程...")

        do {
            // 1. 创建默认用户
            let userResult = createDefaultUser(modelContext: modelContext)
            guard case .success = userResult else {
                return userResult
            }

            // 2. 创建用户进度
            let progressResult = createUserProgress(userId: try getUserId(modelContext: modelContext), modelContext: modelContext)
            guard case .success = progressResult else {
                return progressResult
            }

            // 3. 预置课程数据
            let courseResult = preloadCourses(modelContext: modelContext)
            guard case .success = courseResult else {
                return courseResult
            }

            // 4. 预置单词数据
            let wordResult = preloadWords(modelContext: modelContext)
            guard case .success = wordResult else {
                return wordResult
            }

            // 5. 预置成就数据
            let achievementResult = preloadAchievements(userId: try getUserId(modelContext: modelContext), modelContext: modelContext)
            guard case .success = achievementResult else {
                return achievementResult
            }

            // 6. 保存所有更改
            try modelContext.save()
            print("✅ 完整数据预置完成！")

            return .success(())

        } catch {
            print("❌ 数据预置失败: \(error)")
            return .failure(error)
        }
    }

    private func createDefaultUser(modelContext: ModelContext) -> Result<Void, Error> {
        do {
            // 确保在主线程执行 SwiftData 操作
            return try DispatchQueue.main.sync {
                let existingUsers = try modelContext.fetch(FetchDescriptor<UserModel>())
                if !existingUsers.isEmpty {
                    print("ℹ️ 用户已存在，跳过创建")
                    return .success(())
                }

                let defaultUser = UserModel.createDefaultUser()
                modelContext.insert(defaultUser)
                try modelContext.save()
                print("👤 创建默认用户: \(defaultUser.name)")

                return .success(())
            }
        } catch {
            return .failure(error)
        }
    }

    private func createUserProgress(userId: UUID, modelContext: ModelContext) -> Result<Void, Error> {
        do {
            let progress = ProgressModel(userId: userId)
            modelContext.insert(progress)
            try modelContext.save()
            print("📊 创建用户进度记录")

            return .success(())
        } catch {
            return .failure(error)
        }
    }

    private func preloadCourses(modelContext: ModelContext) -> Result<Void, Error> {
        print("📚 开始预置课程数据...")

        do {
            let existingCourses = try modelContext.fetch(FetchDescriptor<CourseModel>())
            if !existingCourses.isEmpty {
                print("ℹ️ 课程数据已存在，跳过预置")
                return .success(())
            }
        } catch {
            return .failure(error)
        }

        createSampleCourses(modelContext: modelContext)
        return .success(())
    }

    private func preloadWords(modelContext: ModelContext) -> Result<Void, Error> {
        print("📖 开始预置单词数据...")

        do {
            let existingWords = try modelContext.fetch(FetchDescriptor<WordModel>())
            if !existingWords.isEmpty {
                print("ℹ️ 单词数据已存在，跳过预置")
                return .success(())
            }

            let sampleWords = WordModel.sampleWords
            for word in sampleWords {
                modelContext.insert(word)
            }

            print("✅ 预置 \(sampleWords.count) 个示例单词")
            return .success(())

        } catch {
            return .failure(error)
        }
    }

    private func preloadAchievements(userId: UUID, modelContext: ModelContext) -> Result<Void, Error> {
        print("🏆 开始预置成就数据...")

        do {
            let descriptor = FetchDescriptor<AchievementModel>()
            let existingAchievements = try modelContext.fetch(descriptor)
            if !existingAchievements.isEmpty {
                print("ℹ️ 成就数据已存在，跳过预置")
                return .success(())
            }

            let achievementTemplates = createAchievementTemplates()
            for achievement in achievementTemplates {
                modelContext.insert(achievement)
            }

            print("✅ 预置 \(achievementTemplates.count) 个成就模板")
            return .success(())

        } catch {
            return .failure(error)
        }
    }

    private func getUserId(modelContext: ModelContext) throws -> UUID {
        let users = try modelContext.fetch(FetchDescriptor<UserModel>())
        guard let user = users.first else {
            throw PreloadError.noUserFound
        }
        return user.id
    }

    private func createAchievementTemplates() -> [AchievementModel] {
        var achievements: [AchievementModel] = []

        for level in AchievementLevel.allCases {
            achievements.append(AchievementModel(
                type: .streak,
                level: level,
                title: "\(level.rawValue)连续学习",
                achievementDescription: "连续学习\(level.requiredValue)天",
                icon: "flame.fill",
                points: level.requiredValue * 100
            ))
        }

        for level in AchievementLevel.allCases {
            achievements.append(AchievementModel(
                type: .words,
                level: level,
                title: "\(level.rawValue)单词大师",
                achievementDescription: "学习\(level.requiredValue)个单词",
                icon: "book.fill",
                points: level.requiredValue * 50
            ))
        }

        for level in AchievementLevel.allCases {
            achievements.append(AchievementModel(
                type: .lessons,
                level: level,
                title: "\(level.rawValue)课程达人",
                achievementDescription: "完成\(level.requiredValue)个课程",
                icon: "graduationcap.fill",
                points: level.requiredValue * 200
            ))
        }

        return achievements
    }

    func createSampleCourses(modelContext: ModelContext) {
        print("📚 创建示例课程数据...")

        let difficultyLevels: [DifficultyLevel] = [.level1, .level2, .level3]
        let icons = ["book.fill", "graduationcap.fill", "brain.head.profile"]
        let colors = ["FF6B6B", "4ECDC4", "45B7D1"]

        for (index, difficulty) in difficultyLevels.enumerated() {
            let course = CourseModel(
                title: "\(difficulty.rawValue) 英语课程",
                courseDescription: "\(difficulty.rawValue)英语，包含10个单元，50个课时的完整学习内容",
                difficulty: difficulty,
                icon: icons[index],
                color: colors[index],
                order: index + 1
            )

            for unitIndex in 1...10 {
                let unit = UnitModel(
                    title: "单元 \(unitIndex): \(getUnitTitle(unitIndex))",
                    description: "本单元重点学习\(getUnitDescription(unitIndex))",
                    unitNumber: unitIndex,
                    order: unitIndex
                )

                for lessonIndex in 1...5 {
                    let lesson = LessonModel(
                        title: "课时 \(lessonIndex): \(getLessonTitle(lessonIndex))",
                        description: "\(difficulty.rawValue)第\(unitIndex)单元第\(lessonIndex)课时",
                        lessonNumber: lessonIndex,
                        order: lessonIndex,
                        topic: getLessonTopic(lessonIndex),
                        vocabularyCount: 10 * (index + 1)
                    )

                    for questionIndex in 1...10 {
                        let questionType = getQuestionType(for: questionIndex)
                        let question = QuestionModel(
                            questionText: "题目\(questionIndex): 这是\(questionType.rawValue)的示例题目",
                            questionType: questionType,
                            order: questionIndex,
                            options: questionType == .multipleChoice ? ["选项A", "选项B", "选项C", "选项D"] : [],
                            correctAnswer: questionType == .multipleChoice ? "选项A" : "",
                            correctAnswers: questionType == .fillInBlank ? ["答案1", "答案2"] : [],
                            explanation: "这是题目\(questionIndex)的答案解析",
                            difficulty: min(index * 3 + questionIndex / 3, 10)
                        )
                        lesson.questions.append(question)
                    }

                    unit.lessons.append(lesson)
                }

                course.units.append(unit)
            }

            modelContext.insert(course)
        }

        print("✅ 示例课程数据创建完成")
    }

    func getUnitTitle(_ index: Int) -> String {
        let titles = ["基础问候", "数字时间", "家庭成员", "日常活动", "食物饮料",
                      "颜色形状", "天气季节", "兴趣爱好", "学校生活", "旅行交通"]
        return titles[index - 1]
    }

    func getUnitDescription(_ index: Int) -> String {
        let descriptions = ["基本问候语和自我介绍", "数字、时间和日期表达", "家庭成员称呼和关系", "日常活动和习惯", "食物、饮料和餐厅用语",
                            "颜色、形状和尺寸描述", "天气、季节和环境", "兴趣爱好和娱乐活动", "学校生活和学习用品", "旅行、交通和问路"]
        return descriptions[index - 1]
    }

    func getLessonTitle(_ index: Int) -> String {
        let titles = ["词汇学习", "语法讲解", "听力练习", "口语训练", "综合测试"]
        return titles[index - 1]
    }

    func getLessonTopic(_ index: Int) -> String {
        let topics = ["核心词汇20个", "基础语法规则", "日常对话听力", "实用口语表达", "单元综合复习"]
        return topics[index - 1]
    }

    func getQuestionType(for index: Int) -> QuestionType {
        let types: [QuestionType] = [.multipleChoice, .fillInBlank, .listening, .speaking]
        return types[(index - 1) % 4]
    }

    enum PreloadError: LocalizedError {
        case noUserFound
        case jsonFileNotFound
        case dataCorrupted

        var errorDescription: String? {
            switch self {
            case .noUserFound:
                return "未找到用户数据"
            case .jsonFileNotFound:
                return "预置数据文件未找到"
            case .dataCorrupted:
                return "预置数据已损坏"
            }
        }
    }
}

#Preview {
    Text("数据预置服务")
        .padding()
}
