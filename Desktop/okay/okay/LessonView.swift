import SwiftUI
import SwiftData

struct LessonView: View {
    let lesson: LessonModel
    let unit: UnitModel
    let course: CourseModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var users: [UserModel]

    @State private var currentQuestionIndex = 0
    @State private var userAnswer = ""
    @State private var selectedOption = ""
    @State private var showFeedback = false
    @State private var isCorrect = false
    @State private var score = 0
    @State private var timeSpent: TimeInterval = 0
    @State private var startTime = Date()
    @State private var lessonCompleted = false

    var currentQuestion: QuestionModel {
        lesson.questions.sorted(by: { $0.order < $1.order })[currentQuestionIndex]
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress Bar
                VStack(spacing: 8) {
                    ProgressView(value: Double(currentQuestionIndex), total: Double(lesson.questions.count))
                        .progressViewStyle(LinearProgressViewStyle())
                        .tint(courseColor(for: course.difficulty))

                    HStack {
                        Text("题目 \(currentQuestionIndex + 1)/\(lesson.questions.count)")
                            .font(.caption)
                            .foregroundColor(.gray)

                        Spacer()

                        Text("得分: \(score)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .shadow(radius: 2)

                // Question Content
                ScrollView {
                    VStack(spacing: 24) {
                        // Question Type Header
                        HStack {
                            Label(currentQuestion.questionType.rawValue, systemImage: getQuestionIcon())
                                .font(.headline)
                                .foregroundColor(courseColor(for: course.difficulty))

                            Spacer()

                            Text("\(currentQuestion.points) 分")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                        }
                        .padding(.horizontal)

                        // Question Text
                        Text(currentQuestion.questionText)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        // Question Image (if available)
                        if let imageName = currentQuestion.imageName {
                            Image(systemName: imageName)
                                .font(.system(size: 100))
                                .foregroundColor(.blue)
                                .padding()
                        }

                        // Options (for multiple choice)
                        if currentQuestion.questionType == .multipleChoice {
                            VStack(spacing: 12) {
                                ForEach(currentQuestion.options, id: \.self) { option in
                                    OptionButton(
                                        option: option,
                                        isSelected: selectedOption == option,
                                        isCorrect: showFeedback && option == currentQuestion.correctAnswer,
                                        isIncorrect: showFeedback && selectedOption == option && !isCorrect
                                    ) {
                                        if !showFeedback {
                                            selectedOption = option
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }

                        // Fill in blank or speaking
                        if currentQuestion.questionType == .fillInBlank || currentQuestion.questionType == .speaking {
                            TextField("请输入答案", text: $userAnswer)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(.horizontal)
                                .disabled(showFeedback)
                        }

                        // Hint
                        if let hint = currentQuestion.hint, !showFeedback {
                            Text("提示: \(hint)")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .padding(.horizontal)
                        }

                        // Feedback
                        if showFeedback {
                            VStack(spacing: 12) {
                                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(isCorrect ? .green : .red)

                                Text(isCorrect ? "回答正确！" : "回答错误")
                                    .font(.headline)
                                    .foregroundColor(isCorrect ? .green : .red)

                                if !isCorrect {
                                    Text("正确答案: \(currentQuestion.correctAnswer)")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }

                                if !currentQuestion.explanation.isEmpty {
                                    Text(currentQuestion.explanation)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal)
                                }
                            }
                            .padding()
                            .background(isCorrect ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }

                        Spacer()
                    }
                    .padding(.vertical)
                }

                // Action Buttons
                VStack(spacing: 12) {
                    if !showFeedback {
                        Button(action: submitAnswer) {
                            Text(currentQuestion.questionType == .speaking ? "提交回答" : "提交答案")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(courseColor(for: course.difficulty))
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .disabled((currentQuestion.questionType == .multipleChoice && selectedOption.isEmpty) ||
                                 ((currentQuestion.questionType == .fillInBlank || currentQuestion.questionType == .speaking) && userAnswer.isEmpty))
                    } else {
                        Button(action: nextQuestion) {
                            Text(currentQuestionIndex < lesson.questions.count - 1 ? "下一题" : "完成课时")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(courseColor(for: course.difficulty))
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                .background(Color(.systemBackground))
                .shadow(radius: 2)
            }
            .navigationTitle(lesson.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    if lesson.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                }
            }
            .alert("课时完成！", isPresented: $lessonCompleted) {
                Button("确定") {
                    dismiss()
                }
            } message: {
                Text("恭喜你完成本课时！\n最终得分: \(score)/\(lesson.totalPoints())\n用时: \(formatTimeInterval(timeSpent))")
            }
        }
    }

    private func getQuestionIcon() -> String {
        switch currentQuestion.questionType {
        case .multipleChoice: return "list.bullet"
        case .fillInBlank: return "pencil"
        case .listening: return "ear.fill"
        case .speaking: return "mic.fill"
        }
    }

    private func submitAnswer() {
        timeSpent += Date().timeIntervalSince(startTime)
        showFeedback = true

        let questionIsCorrect: Bool
        switch currentQuestion.questionType {
        case .multipleChoice:
            questionIsCorrect = selectedOption == currentQuestion.correctAnswer
        case .fillInBlank, .listening:
            questionIsCorrect = currentQuestion.correctAnswers.contains(userAnswer.lowercased())
        case .speaking:
            questionIsCorrect = currentQuestion.correctAnswers.contains { answer in
                userAnswer.lowercased().contains(answer.lowercased()) || answer.lowercased().contains(userAnswer.lowercased())
            }
        }

        isCorrect = questionIsCorrect

        if questionIsCorrect {
            score += currentQuestion.points
        }

        currentQuestion.recordAnswer(isCorrect: questionIsCorrect, timeSpent: timeSpent / Double(lesson.questions.count))
    }

    private func nextQuestion() {
        if currentQuestionIndex < lesson.questions.count - 1 {
            currentQuestionIndex += 1
            resetQuestionState()
        } else {
            completeLesson()
        }
    }

    private func resetQuestionState() {
        showFeedback = false
        isCorrect = false
        selectedOption = ""
        userAnswer = ""
        startTime = Date()
    }

    private func completeLesson() {
        lessonCompleted = true
        lesson.complete(score: score, timeSpent: timeSpent)

        // Check if unit should be completed
        if unit.lessons.allSatisfy({ $0.isCompleted }) {
            unit.complete()
        }

        // Update user stats
        if let user = users.first {
            user.updateStreak()
            user.addStudyTime(Int(timeSpent) / 60)
            user.updateStats(
                wordsLearned: lesson.vocabularyCount,
                lessonsCompleted: 1,
                accuracy: Double(score) / Double(lesson.totalPoints())
            )
        }

        // Save changes
        try? modelContext.save()
    }

    private func formatTimeInterval(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func courseColor(for difficulty: DifficultyLevel) -> Color {
        switch difficulty {
        case .level1: return .green
        case .level2: return .orange
        case .level3: return .red
        }
    }
}

struct OptionButton: View {
    let option: String
    let isSelected: Bool
    let isCorrect: Bool
    let isIncorrect: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(option)
                    .font(.body)
                    .foregroundColor(.primary)

                Spacer()

                if isSelected && !isCorrect && !isIncorrect {
                    Image(systemName: "circle.fill")
                        .foregroundColor(.blue)
                } else if isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else if isIncorrect {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                } else {
                    Image(systemName: "circle")
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(backgroundColor)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var backgroundColor: Color {
        if isCorrect {
            return Color.green.opacity(0.1)
        } else if isIncorrect {
            return Color.red.opacity(0.1)
        } else if isSelected {
            return Color.blue.opacity(0.1)
        }
        return Color(.systemBackground)
    }

    private var borderColor: Color {
        if isCorrect {
            return Color.green
        } else if isIncorrect {
            return Color.red
        } else if isSelected {
            return Color.blue
        }
        return Color.gray.opacity(0.3)
    }
}

#Preview {
    LessonView(
        lesson: LessonModel(
            title: "课时 1: 词汇学习",
            description: "学习20个核心词汇",
            lessonNumber: 1,
            order: 1,
            topic: "核心词汇20个",
            vocabularyCount: 20
        ),
        unit: UnitModel(
            title: "单元 1: 基础问候",
            description: "本单元重点学习基本问候语和自我介绍",
            unitNumber: 1,
            order: 1
        ),
        course: CourseModel(
            title: "Level 1 英语课程",
            courseDescription: "初级英语课程描述",
            difficulty: .level1,
            icon: "book.fill",
            color: "FF6B6B",
            order: 1
        )
    )
    .modelContainer(for: [CourseModel.self, UnitModel.self, LessonModel.self, QuestionModel.self], inMemory: true)
}