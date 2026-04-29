import SwiftUI
import SwiftData

struct CourseDetailView: View {
    let course: CourseModel
    @Query private var units: [UnitModel]
    @State private var selectedUnit: UnitModel?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Course Header
                VStack(spacing: 16) {
                    Image(systemName: course.icon)
                        .font(.system(size: 80))
                        .foregroundColor(courseColor(for: course.difficulty))

                    Text(course.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text(course.courseDescription)
                        .font(.body)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 20) {
                        StatItem(value: "\(course.totalUnits)", label: "单元")
                        StatItem(value: "\(course.estimatedHours)", label: "小时")
                        StatItem(value: course.difficulty.rawValue, label: "难度")
                    }

                    ProgressView(value: course.overallProgress())
                        .progressViewStyle(LinearProgressViewStyle())
                        .tint(courseColor(for: course.difficulty))
                        .padding(.horizontal)

                    Text("进度: \(Int(course.overallProgress() * 100))%")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(radius: 4)
                .padding(.horizontal)

                // Units List
                VStack(alignment: .leading, spacing: 12) {
                    Text("课程单元")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)

                    ForEach(course.units.sorted(by: { $0.order < $1.order })) { unit in
                        UnitRowView(unit: unit, course: course)
                            .onTapGesture {
                                selectedUnit = unit
                            }
                    }
                }
                .sheet(item: $selectedUnit) { unit in
                    UnitDetailView(unit: unit, course: course)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(course.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func courseColor(for difficulty: DifficultyLevel) -> Color {
        switch difficulty {
        case .level1: return .green
        case .level2: return .orange
        case .level3: return .red
        }
    }
}

struct StatItem: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

struct UnitRowView: View {
    let unit: UnitModel
    let course: CourseModel

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: unit.isCompleted ? "checkmark.circle.fill" : (unit.isUnlocked ? "circle" : "lock.fill"))
                .font(.system(size: 24))
                .foregroundColor(unit.isCompleted ? .green : (unit.isUnlocked ? .gray : .red))

            VStack(alignment: .leading, spacing: 8) {
                Text(unit.title)
                    .font(.headline)

                Text(unit.unitDescription)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)

                HStack {
                    ProgressView(value: unitProgress(unit))
                        .progressViewStyle(LinearProgressViewStyle())
                        .tint(courseColor(for: course.difficulty))

                    Text("\(unit.lessons.filter { $0.isCompleted }.count)/\(unit.lessons.count)")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }

            Spacer()

            if unit.isUnlocked {
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .padding(.horizontal)
        .opacity(unit.isUnlocked ? 1.0 : 0.6)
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

#Preview {
    CourseDetailView(course: CourseModel(
        title: "Level 1 英语课程",
        courseDescription: "初级英语课程描述",
        difficulty: .level1,
        icon: "book.fill",
        color: "FF6B6B",
        order: 1
    ))
    .modelContainer(for: [CourseModel.self, UnitModel.self, LessonModel.self], inMemory: true)
}