import Foundation
import SwiftData

enum WordPartOfSpeech: String, Codable, CaseIterable {
    case noun = "n."
    case verb = "v."
    case adjective = "adj."
    case adverb = "adv."
    case pronoun = "pron."
    case preposition = "prep."
    case conjunction = "conj."
    case interjection = "interj."
    case article = "art."

    var description: String {
        switch self {
        case .noun: return "名词"
        case .verb: return "动词"
        case .adjective: return "形容词"
        case .adverb: return "副词"
        case .pronoun: return "代词"
        case .preposition: return "介词"
        case .conjunction: return "连词"
        case .interjection: return "感叹词"
        case .article: return "冠词"
        }
    }
}

enum WordDifficulty: String, Codable, CaseIterable {
    case easy = "简单"
    case medium = "中等"
    case hard = "困难"
    case expert = "专家"

    var reviewIntervals: [Int] {
        switch self {
        case .easy: return [1, 3, 7, 14, 30]
        case .medium: return [1, 2, 4, 8, 16, 32]
        case .hard: return [1, 1, 2, 4, 8, 16, 32]
        case .expert: return [1, 1, 1, 2, 4, 8, 16, 32, 64]
        }
    }
}

@Model
class WordModel {
    var id: UUID
    var word: String
    var phoneticUS: String?
    var phoneticUK: String?
    var partOfSpeech: WordPartOfSpeech
    var difficulty: WordDifficulty

    var meaningZH: String
    var meaningEN: String
    var exampleSentences: [String]

    var audioUSPath: String?
    var audioUKPath: String?
    var imagePath: String?

    var masteryLevel: Int
    var reviewCount: Int
    var correctCount: Int
    var lastReviewedAt: Date?
    var nextReviewAt: Date?
    var easinessFactor: Double

    var addedFromLesson: UUID?
    var tags: [String]

    var isPreloaded: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        word: String,
        phoneticUS: String? = nil,
        phoneticUK: String? = nil,
        partOfSpeech: WordPartOfSpeech,
        difficulty: WordDifficulty = .medium,
        meaningZH: String,
        meaningEN: String,
        exampleSentences: [String] = [],
        audioUSPath: String? = nil,
        audioUKPath: String? = nil,
        imagePath: String? = nil,
        masteryLevel: Int = 0,
        reviewCount: Int = 0,
        correctCount: Int = 0,
        lastReviewedAt: Date? = nil,
        nextReviewAt: Date? = nil,
        easinessFactor: Double = 2.5,
        addedFromLesson: UUID? = nil,
        tags: [String] = [],
        isPreloaded: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.word = word
        self.phoneticUS = phoneticUS
        self.phoneticUK = phoneticUK
        self.partOfSpeech = partOfSpeech
        self.difficulty = difficulty
        self.meaningZH = meaningZH
        self.meaningEN = meaningEN
        self.exampleSentences = exampleSentences
        self.audioUSPath = audioUSPath
        self.audioUKPath = audioUKPath
        self.imagePath = imagePath
        self.masteryLevel = masteryLevel
        self.reviewCount = reviewCount
        self.correctCount = correctCount
        self.lastReviewedAt = lastReviewedAt
        self.nextReviewAt = nextReviewAt
        self.easinessFactor = easinessFactor
        self.addedFromLesson = addedFromLesson
        self.tags = tags
        self.isPreloaded = isPreloaded
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    func updateMastery(isCorrect: Bool, quality: Int) {
        if isCorrect {
            correctCount += 1

            if quality >= 3 {
                masteryLevel = min(masteryLevel + 1, 7)
                if easinessFactor < 2.5 {
                    easinessFactor += 0.15
                }
            } else {
                masteryLevel = max(masteryLevel - 1, 0)
                easinessFactor = max(easinessFactor - 0.2, 1.3)
            }
        } else {
            masteryLevel = max(masteryLevel - 2, 0)
            easinessFactor = max(easinessFactor - 0.3, 1.3)
        }

        reviewCount += 1
        lastReviewedAt = Date()
        nextReviewAt = calculateNextReviewDate()
        updatedAt = Date()
    }

    private func calculateNextReviewDate() -> Date {
        let calendar = Calendar.current
        let now = Date()

        let intervals = difficulty.reviewIntervals

        if masteryLevel == 0 {
            return calendar.date(byAdding: .day, value: 1, to: now) ?? now
        } else if masteryLevel <= intervals.count {
            let interval = intervals[min(masteryLevel - 1, intervals.count - 1)]
            return calendar.date(byAdding: .day, value: interval, to: now) ?? now
        } else {
            let maxInterval = intervals.last ?? 30
            let finalInterval = Int(Double(maxInterval) * easinessFactor)
            return calendar.date(byAdding: .day, value: finalInterval, to: now) ?? now
        }
    }

    func accuracy() -> Double {
        guard reviewCount > 0 else { return 0.0 }
        return Double(correctCount) / Double(reviewCount)
    }

    func needsReview() -> Bool {
        guard let nextReview = nextReviewAt else { return true }
        return Date() >= nextReview
    }

    func masteryDescription() -> String {
        switch masteryLevel {
        case 0: return "未掌握"
        case 1...2: return "初学"
        case 3...4: return "熟悉"
        case 5...6: return "掌握"
        case 7: return "精通"
        default: return "未知"
        }
    }

    func addExampleSentence(_ sentence: String) {
        exampleSentences.append(sentence)
        updatedAt = Date()
    }

    func addTag(_ tag: String) {
        if !tags.contains(tag) {
            tags.append(tag)
            updatedAt = Date()
        }
    }

    func resetProgress() {
        masteryLevel = 0
        reviewCount = 0
        correctCount = 0
        lastReviewedAt = nil
        nextReviewAt = Date()
        easinessFactor = 2.5
        updatedAt = Date()
    }
}


extension WordModel {
    static func createBasicWord(
        word: String,
        meaningZH: String,
        meaningEN: String,
        partOfSpeech: WordPartOfSpeech = .noun
    ) -> WordModel {
        WordModel(
            word: word,
            partOfSpeech: partOfSpeech,
            difficulty: .easy,
            meaningZH: meaningZH,
            meaningEN: meaningEN,
            exampleSentences: [
                "\(word) is a basic English word.",
                "I use \(word) every day."
            ],
            tags: ["基础", "日常"]
        )
    }

    static func createIntermediateWord(
        word: String,
        meaningZH: String,
        meaningEN: String,
        partOfSpeech: WordPartOfSpeech
    ) -> WordModel {
        WordModel(
            word: word,
            partOfSpeech: partOfSpeech,
            difficulty: .medium,
            meaningZH: meaningZH,
            meaningEN: meaningEN,
            exampleSentences: [
                "\(word) is commonly used in daily conversation.",
                "Understanding \(word) helps improve your English."
            ],
            tags: ["中级", "进阶"]
        )
    }

    static func createAppleSpecialistWord(
        word: String,
        meaningZH: String,
        meaningEN: String,
        partOfSpeech: WordPartOfSpeech
    ) -> WordModel {
        WordModel(
            word: word,
            partOfSpeech: partOfSpeech,
            difficulty: .hard,
            meaningZH: meaningZH,
            meaningEN: meaningEN,
            exampleSentences: [
                "As an Apple Specialist, you need to understand \(word).",
                "The \(word) is crucial for Apple product knowledge."
            ],
            tags: ["Apple", "面试", "专业"]
        )
    }
}

extension WordModel {
    static var sampleWords: [WordModel] {
        [
            WordModel.createBasicWord(
                word: "hello",
                meaningZH: "你好",
                meaningEN: "used as a greeting or to begin a conversation",
                partOfSpeech: .interjection
            ),
            WordModel.createBasicWord(
                word: "apple",
                meaningZH: "苹果",
                meaningEN: "a round fruit with red, green, or yellow skin",
                partOfSpeech: .noun
            ),
            WordModel.createIntermediateWord(
                word: "achieve",
                meaningZH: "实现，达成",
                meaningEN: "successfully bring about or reach an objective",
                partOfSpeech: .verb
            ),
            WordModel(
                word: "sophisticated",
                phoneticUS: "/səˈfɪstɪkeɪtɪd/",
                partOfSpeech: .adjective,
                difficulty: .hard,
                meaningZH: "复杂的，精密的；老练的",
                meaningEN: "complex or refined in design or structure",
                exampleSentences: [
                    "The company uses sophisticated technology.",
                    "She is a sophisticated woman who has traveled the world."
                ],
                tags: ["高级", "商务", "考试"]
            )
        ]
    }

    static var appleSpecialistWords: [WordModel] {
        [
            // Apple产品相关
            WordModel.createAppleSpecialistWord(
                word: "ecosystem",
                meaningZH: "生态系统",
                meaningEN: "a complex network of interconnected products and services",
                partOfSpeech: .noun
            ),
            WordModel.createAppleSpecialistWord(
                word: "seamless",
                meaningZH: "无缝的",
                meaningEN: "smooth and continuous without interruption",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "integration",
                meaningZH: "整合，集成",
                meaningEN: "the act of combining into a unified whole",
                partOfSpeech: .noun
            ),
            WordModel.createAppleSpecialistWord(
                word: "premium",
                meaningZH: "高端的",
                meaningEN: "of exceptional quality or value",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "innovation",
                meaningZH: "创新",
                meaningEN: "the introduction of something new",
                partOfSpeech: .noun
            ),

            // 客户服务相关
            WordModel.createAppleSpecialistWord(
                word: "consultative",
                meaningZH: "咨询的，顾问式的",
                meaningEN: "relating to giving professional advice",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "tailored",
                meaningZH: "量身定制的",
                meaningEN: "made or adapted for a specific purpose",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "solution-oriented",
                meaningZH: "以解决方案为导向的",
                meaningEN: "focused on finding solutions",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "empathy",
                meaningZH: "同理心",
                meaningEN: "understanding others' feelings",
                partOfSpeech: .noun
            ),
            WordModel.createAppleSpecialistWord(
                word: "professionalism",
                meaningZH: "专业精神",
                meaningEN: "the competence or skill expected of a professional",
                partOfSpeech: .noun
            ),

            // 销售技巧相关
            WordModel.createAppleSpecialistWord(
                word: "persuasive",
                meaningZH: "有说服力的",
                meaningEN: "good at convincing others",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "curated",
                meaningZH: "精心挑选的",
                meaningEN: "carefully selected and organized",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "immersive",
                meaningZH: "沉浸式的",
                meaningEN: "providing a deep, engaging experience",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "showcase",
                meaningZH: "展示，陈列",
                meaningEN: "display or exhibit for others to see",
                partOfSpeech: .verb
            ),
            WordModel.createAppleSpecialistWord(
                word: "differentiate",
                meaningZH: "区分，区别对待",
                meaningEN: "recognize or express the difference in",
                partOfSpeech: .verb
            ),

            // 技术术语相关
            WordModel.createAppleSpecialistWord(
                word: "benchmark",
                meaningZH: "基准，标准",
                meaningEN: "a standard or point of reference",
                partOfSpeech: .noun
            ),
            WordModel.createAppleSpecialistWord(
                word: "performance",
                meaningZH: "性能，表现",
                meaningEN: "how well something works",
                partOfSpeech: .noun
            ),
            WordModel.createAppleSpecialistWord(
                word: "scalable",
                meaningZH: "可扩展的",
                meaningEN: "able to handle growth",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "streamlined",
                meaningZH: "精简的，流线型的",
                meaningEN: "made more efficient",
                partOfSpeech: .adjective
            ),
            WordModel.createAppleSpecialistWord(
                word: "cutting-edge",
                meaningZH: "尖端的，前沿的",
                meaningEN: "very modern and advanced",
                partOfSpeech: .adjective
            ),

            // Apple设备相关
            WordModel(
                word: "iPhone",
                phoneticUS: "/ˈaɪˌfoʊn/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果手机",
                meaningEN: "Apple's smartphone product line",
                exampleSentences: [
                    "The iPhone is Apple's flagship product.",
                    "iPhone users appreciate the seamless ecosystem."
                ],
                tags: ["Apple", "设备", "硬件"]
            ),
            WordModel(
                word: "iPad",
                phoneticUS: "/ˈaɪˌpæd/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果平板电脑",
                meaningEN: "Apple's tablet computer",
                exampleSentences: [
                    "iPad is perfect for creative professionals.",
                    "The iPad Pro offers desktop-class performance."
                ],
                tags: ["Apple", "设备", "硬件"]
            ),
            WordModel(
                word: "MacBook",
                phoneticUS: "/ˈmækˌbʊk/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果笔记本电脑",
                meaningEN: "Apple's laptop computer line",
                exampleSentences: [
                    "MacBook is known for its premium build quality.",
                    "The MacBook Pro is favored by developers."
                ],
                tags: ["Apple", "设备", "硬件"]
            ),
            WordModel(
                word: "iMac",
                phoneticUS: "/ˈaɪˌmæk/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果台式电脑",
                meaningEN: "Apple's all-in-one desktop computer",
                exampleSentences: [
                    "iMac is popular among creative professionals.",
                    "The iMac's display is absolutely stunning."
                ],
                tags: ["Apple", "设备", "硬件"]
            ),
            WordModel(
                word: "Apple Watch",
                phoneticUS: "/ˈæpəl wɒtʃ/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果手表",
                meaningEN: "Apple's smartwatch product",
                exampleSentences: [
                    "Apple Watch helps users stay connected.",
                    "The health features of Apple Watch are impressive."
                ],
                tags: ["Apple", "设备", "硬件"]
            ),

            // Apple软件和服务相关
            WordModel(
                word: "iOS",
                phoneticUS: "/ˈaɪˌoʊˌɛs/",
                partOfSpeech: .noun,
                difficulty: .hard,
                meaningZH: "苹果手机操作系统",
                meaningEN: "Apple's mobile operating system",
                exampleSentences: [
                    "iOS provides a smooth user experience.",
                    "The latest iOS version includes new privacy features."
                ],
                tags: ["Apple", "软件", "系统"]
            ),
            WordModel(
                word: "macOS",
                phoneticUS: "/ˈmækˌoʊˌɛs/",
                partOfSpeech: .noun,
                difficulty: .hard,
                meaningZH: "苹果电脑操作系统",
                meaningEN: "Apple's desktop operating system",
                exampleSentences: [
                    "macOS is known for its stability and security.",
                    "The integration between macOS and iOS is seamless."
                ],
                tags: ["Apple", "软件", "系统"]
            ),
            WordModel(
                word: "App Store",
                phoneticUS: "/æp stɔːr/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "应用商店",
                meaningEN: "Apple's digital distribution platform",
                exampleSentences: [
                    "App Store offers millions of apps for iPhone.",
                    "Developers distribute apps through the App Store."
                ],
                tags: ["Apple", "软件", "服务"]
            ),
            WordModel(
                word: "iCloud",
                phoneticUS: "/ˈaɪˌklaʊd/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果云服务",
                meaningEN: "Apple's cloud storage and computing service",
                exampleSentences: [
                    "iCloud keeps your data synchronized across devices.",
                    "Users can backup photos to iCloud automatically."
                ],
                tags: ["Apple", "软件", "服务", "云"]
            ),
            WordModel(
                word: "Siri",
                phoneticUS: "/ˈsɪri/",
                partOfSpeech: .noun,
                difficulty: .easy,
                meaningZH: "苹果语音助手",
                meaningEN: "Apple's intelligent voice assistant",
                exampleSentences: [
                    "Siri can help you with various tasks.",
                    "Hey Siri, what's the weather today?"
                ],
                tags: ["Apple", "软件", "AI"]
            ),

            // 苹果特色功能相关
            WordModel(
                word: "Face ID",
                phoneticUS: "/feɪs aɪˈdiː/",
                partOfSpeech: .noun,
                difficulty: .hard,
                meaningZH: "面容识别",
                meaningEN: "Apple's facial recognition technology",
                exampleSentences: [
                    "Face ID provides secure authentication.",
                    "The TrueDepth camera enables Face ID functionality."
                ],
                tags: ["Apple", "技术", "安全"]
            ),
            WordModel(
                word: "Touch ID",
                phoneticUS: "/tʌtʃ aɪˈdiː/",
                partOfSpeech: .noun,
                difficulty: .hard,
                meaningZH: "指纹识别",
                meaningEN: "Apple's fingerprint recognition technology",
                exampleSentences: [
                    "Touch ID is a secure way to unlock your device.",
                    "Users can authenticate payments with Touch ID."
                ],
                tags: ["Apple", "技术", "安全"]
            ),
            WordModel(
                word: "AirPods",
                phoneticUS: "/ˈɛrˌpɒdz/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果无线耳机",
                meaningEN: "Apple's wireless earbuds",
                exampleSentences: [
                    "AirPods offer a seamless audio experience.",
                    "The spatial audio feature in AirPods is amazing."
                ],
                tags: ["Apple", "设备", "音频"]
            ),
            WordModel(
                word: "Apple Pay",
                phoneticUS: "/ˈæpəl peɪ/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果支付",
                meaningEN: "Apple's mobile payment service",
                exampleSentences: [
                    "Apple Pay is secure and convenient.",
                    "Users can pay with Apple Pay at contactless terminals."
                ],
                tags: ["Apple", "服务", "支付"]
            ),

            // 苹果服务相关
            WordModel(
                word: "Apple Music",
                phoneticUS: "/ˈæpəl ˈmjuːzɪk/",
                partOfSpeech: .noun,
                difficulty: .medium,
                meaningZH: "苹果音乐",
                meaningEN: "Apple's music streaming service",
                exampleSentences: [
                    "Apple Music offers a vast library of songs.",
                    "The For You section provides personalized recommendations."
                ],
                tags: ["Apple", "服务", "娱乐"]
            ),
            WordModel(
                word: "Apple TV+",
                phoneticUS: "/ˈæpəl ˌtiːˈviː plʌs/",
                partOfSpeech: .noun,
                difficulty: .hard,
                meaningZH: "苹果视频流媒体服务",
                meaningEN: "Apple's streaming video service",
                exampleSentences: [
                    "Apple TV+ produces original content.",
                    "The streaming quality on Apple TV+ is excellent."
                ],
                tags: ["Apple", "服务", "娱乐"]
            ),
            WordModel(
                word: "Safari",
                phoneticUS: "/səˈfɑːri/",
                partOfSpeech: .noun,
                difficulty: .easy,
                meaningZH: "苹果浏览器",
                meaningEN: "Apple's web browser",
                exampleSentences: [
                    "Safari is the default browser on Apple devices.",
                    "Safari offers excellent privacy protection features."
                ],
                tags: ["Apple", "软件", "浏览器"]
            ),
            WordModel(
                word: "Messages",
                phoneticUS: "/ˈmɛsɪdʒɪz/",
                partOfSpeech: .noun,
                difficulty: .easy,
                meaningZH: "苹果消息应用",
                meaningEN: "Apple's messaging application",
                exampleSentences: [
                    "Messages allows you to send texts and photos.",
                    "The Messages app supports end-to-end encryption."
                ],
                tags: ["Apple", "软件", "通讯"]
            )
        ]
    }
}

