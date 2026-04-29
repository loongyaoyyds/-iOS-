import SwiftUI
import SwiftData

@main
struct okayApp: App {
    // 标记是否为首次启动
    private let isFirstLaunch: Bool = {
        let hasLaunchedBefore = UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        if !hasLaunchedBefore {
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
            return true
        }
        return false
    }()

    // SwiftData模型容器
    var sharedModelContainer: ModelContainer = {
        // 定义数据Schema
        let schema = Schema([
            UserModel.self,
            CourseModel.self,
            UnitModel.self,
            LessonModel.self,
            QuestionModel.self,
            WordModel.self,
            ProgressModel.self,
            AchievementModel.self,
            DailyStudyStats.self
        ])

        // 配置模型存储（持久化存储）
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false // 持久化存储
        )

        do {
            // 创建模型容器
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])

            // 在后台线程执行数据预置，避免阻塞主线程
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let context = ModelContext(container)
                    // 检查是否已有预置数据（防止重复导入）
                    let courseCount = try context.fetchCount(FetchDescriptor<CourseModel>())
                    if courseCount == 0 {
                        // 调用DataPreloadService进行数据预置
                        let preloadService = DataPreloadService.shared
                        let result = preloadService.preloadAllData(modelContext: context)
                        if case .failure(let error) = result {
                            print("❌ 数据预置失败: \(error)")
                        }
                    }
                } catch {
                    print("❌ 数据预置失败: \(error)")
                }
            }

            return container
        } catch {
            // 如果创建容器失败，使用内存存储作为备用方案
            print("⚠️ 无法创建持久化ModelContainer: \(error)")

            let inMemoryConfig = ModelConfiguration(isStoredInMemoryOnly: true)
            do {
                return try ModelContainer(for: schema, configurations: [inMemoryConfig])
            } catch {
                fatalError("❌ 无法创建任何ModelContainer: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }

    /// 从JSON文件加载课程数据
    private func preloadCoursesFromJSON(into context: ModelContext, userCount: Int) {
        // 加载预置数据文件
        guard let url = Bundle.main.url(forResource: "PreloadData", withExtension: "json") else {
            print("⚠️ 未找到PreloadData.json文件")
            createSampleCourses(into: context) // 创建示例数据
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let preloadData = try decoder.decode(PreloadData.self, from: data)

            // 导入课程数据
            for courseData in preloadData.courses {
                let course = createCourse(from: courseData)
                context.insert(course)
                print("📚 导入课程: \(course.title)")
            }

        } catch {
            print("❌ 加载JSON数据失败: \(error)")
            createSampleCourses(into: context) // 创建示例数据作为后备
        }
    }

    /// 创建课程模型（从JSON数据）
    private func createCourse(from data: CourseData) -> CourseModel {
        let difficulty = DifficultyLevel(rawValue: data.difficulty) ?? .level1

        let course = CourseModel(
            title: data.title,
            courseDescription: data.description,
            difficulty: difficulty,
            icon: data.icon,
            color: data.color,
            order: data.order
        )

        // 创建单元
        for unitData in data.units {
            let unit = UnitModel(title: unitData.title, description: unitData.description, unitNumber: unitData.unitNumber, order: unitData.order)
            course.units.append(unit)
        }

        return course
    }

    /// 创建示例课程（当JSON加载失败时使用）
    private func createSampleCourses(into context: ModelContext) {
        print("📚 创建示例课程数据...")

        // 创建3个难度等级的课程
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

            // 创建10个单元
            for unitIndex in 1...10 {
                let unit = UnitModel(
                    title: "单元 \(unitIndex): \(getUnitTitle(unitIndex))",
                    description: "本单元重点学习\(getUnitDescription(unitIndex))",
                    unitNumber: unitIndex,
                    order: unitIndex
                )

                // 创建5个课时
                for lessonIndex in 1...5 {
                    let lesson = LessonModel(
                        title: "课时 \(lessonIndex): \(getLessonTitle(lessonIndex))",
                        description: "\(difficulty.rawValue)第\(unitIndex)单元第\(lessonIndex)课时",
                        lessonNumber: lessonIndex,
                        order: lessonIndex,
                        topic: getLessonTopic(lessonIndex),
                        vocabularyCount: 10 * (index + 1) // 难度越高单词越多
                    )

                    // 创建10道题目（覆盖4种题型）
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
                            difficulty: min(index * 3 + questionIndex / 3, 10) // 1-10的难度等级
                        )
                        lesson.questions.append(question)
                    }

                    unit.lessons.append(lesson)
                }

                course.units.append(unit)
            }

            context.insert(course)
        }

        print("✅ 示例课程数据创建完成")
    }

    // MARK: - 辅助方法

    private func getUnitTitle(_ index: Int) -> String {
        let titles = ["基础问候", "数字时间", "家庭成员", "日常活动", "食物饮料",
                      "颜色形状", "天气季节", "兴趣爱好", "学校生活", "旅行交通"]
        return titles[index - 1]
    }

    private func getUnitDescription(_ index: Int) -> String {
        let descriptions = ["基本问候语和自我介绍", "数字、时间和日期表达", "家庭成员称呼和关系", "日常活动和习惯", "食物、饮料和餐厅用语",
                            "颜色、形状和尺寸描述", "天气、季节和环境", "兴趣爱好和娱乐活动", "学校生活和学习用品", "旅行、交通和问路"]
        return descriptions[index - 1]
    }

    private func getLessonTitle(_ index: Int) -> String {
        let titles = ["词汇学习", "语法讲解", "听力练习", "口语训练", "综合测试"]
        return titles[index - 1]
    }

    private func getLessonTopic(_ index: Int) -> String {
        let topics = ["核心词汇20个", "基础语法规则", "日常对话听力", "实用口语表达", "单元综合复习"]
        return topics[index - 1]
    }

    private func getQuestionType(for index: Int) -> QuestionType {
        // 按顺序循环4种题型
        let types: [QuestionType] = [.multipleChoice, .fillInBlank, .listening, .speaking]
        return types[(index - 1) % 4]
    }
}

// MARK: - JSON数据模型

/// 预置数据的JSON结构
struct PreloadData: Codable {
    let version: String
    let lastUpdated: Date
    let courses: [CourseData]

    enum CodingKeys: String, CodingKey {
        case version
        case lastUpdated = "last_updated"
        case courses
    }
}

struct CourseData: Codable {
    let title: String
    let description: String
    let difficulty: String
    let icon: String
    let color: String
    let order: Int
    let units: [UnitData]
}

struct UnitData: Codable {
    let title: String
    let description: String
    let unitNumber: Int
    let order: Int
    let lessons: [LessonData]

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case unitNumber = "unit_number"
        case order
        case lessons
    }
}

struct LessonData: Codable {
    let title: String
    let description: String
    let lessonNumber: Int
    let order: Int
    let topic: String
    let questions: [QuestionData]

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case lessonNumber = "lesson_number"
        case order
        case topic
        case questions
    }
}

struct QuestionData: Codable {
    let questionText: String
    let questionType: String
    let order: Int
    let options: [String]
    let correctAnswer: String
    let explanation: String
    let difficulty: Int

    enum CodingKeys: String, CodingKey {
        case questionText = "question_text"
        case questionType = "question_type"
        case order
        case options
        case correctAnswer = "correct_answer"
        case explanation
        case difficulty
    }
}

// MARK: - 预览支持

#Preview {
    Text("App预览")
        .padding()
}
