import SwiftUI
import SwiftData

struct UnitDetailView: View {
    let unit: UnitModel
    let course: CourseModel
    @State private var selectedLesson: LessonModel?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Unit Header
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: unit.isCompleted ? "checkmark.circle.fill" : (unit.isUnlocked ? "circle" : "lock.fill"))
                            .font(.system(size: 40))
                            .foregroundColor(unit.isCompleted ? .green : (unit.isUnlocked ? .gray : .red))

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text("\(unit.lessons.filter { $0.isCompleted }.count)/\(unit.lessons.count)")
                                .font(.headline)
                            Text("课时完成")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }

                    Text(unit.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text(unit.unitDescription)
                        .font(.body)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)

                    ProgressView(value: unitProgress(unit))
                        .progressViewStyle(LinearProgressViewStyle())
                        .tint(courseColor(for: course.difficulty))
                        .padding(.horizontal)

                    Text("单元进度: \(Int(unitProgress(unit) * 100))%")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(radius: 4)
                .padding(.horizontal)

                // Lessons List
                VStack(alignment: .leading, spacing: 12) {
                    Text("课时列表")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)

                    ForEach(unit.lessons.sorted(by: { $0.order < $1.order })) { lesson in
                        LessonRowView(lesson: lesson, course: course)
                            .onTapGesture {
                                if lesson.isUnlocked {
                                    selectedLesson = lesson
                                }
                            }
                    }
                }
                .sheet(item: $selectedLesson) { lesson in
                    LessonView(lesson: lesson, unit: unit, course: course)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(unit.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if unit.canUnlock(availableUnits: course.units) && !unit.isUnlocked {
                    Button("解锁") {
                        unit.unlock()
                    }
                }
            }
        }
    }

    private func unitProgress(_ unit: UnitModel) -> Double {
        guard !unit.lessons.isEmpty else { return 0.0 }
        let completed = unit.lessons.filter { $0.isCompleted }.count
        return Double(completed) / Double(unit.lessons.count)
    }

    private func courseColor(for difficulty: DifficultyLevel) -> Color {
        switch difficulty {
        case .level1: return .green
        case .level2: return .orange
        case .level3: return .red
        }
    }
}

struct LessonRowView: View {
    let lesson: LessonModel
    let course: CourseModel

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: lesson.isCompleted ? "checkmark.circle.fill" : (lesson.isUnlocked ? "play.circle.fill" : "lock.fill"))
                .font(.system(size: 30))
                .foregroundColor(lesson.isCompleted ? .green : (lesson.isUnlocked ? .blue : .red))

            VStack(alignment: .leading, spacing: 8) {
                Text(lesson.title)
                    .font(.headline)

                Text(lesson.unitDescription)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)

                HStack(spacing: 16) {
                    Label("\(lesson.vocabularyCount) 单词", systemImage: "book.fill")
                        .font(.caption2)
                        .foregroundColor(.gray)

                    if lesson.isCompleted {
                        Label("已完成", systemImage: "checkmark")
                            .font(.caption2)
                            .foregroundColor(.green)
                    } else if lesson.bestScore > 0 {
                        Label("最佳: \(lesson.bestScore)分", systemImage: "trophy.fill")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }
            }

            Spacer()

            if lesson.isUnlocked {
                VStack(spacing: 4) {
                    if lesson.isCompleted {
                        Image(systemName: "checkmark")
                            .foregroundColor(.green)
                    } else {
                        Text("\(lesson.questions.count)题")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .padding(.horizontal)
        .opacity(lesson.isUnlocked ? 1.0 : 0.6)
    }
}

#Preview {
    UnitDetailView(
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