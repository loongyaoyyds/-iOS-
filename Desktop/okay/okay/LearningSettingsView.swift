import SwiftUI

struct LearningSettingsView: View {
    @AppStorage("dailyGoalMinutes") private var dailyGoalMinutes = 30.0
    @AppStorage("learningReminders") private var learningReminders = true
    @AppStorage("pronunciationType") private var pronunciationType = "美式英语"
    @AppStorage("showSubtitles") private var showSubtitles = true
    @AppStorage("questionTypeRatio") private var questionTypeRatio = 50.0
    @AppStorage("adaptiveDifficulty") private var adaptiveDifficulty = true

    let pronunciationTypes = ["美式英语", "英式英语"]
    let questionTypes = ["选择题为主", "填空题为主", "均衡练习"]

    var body: some View {
        List {
            // 学习目标
            Section("学习目标") {
                VStack(alignment: .leading, spacing: 12) {
                    Text("每日学习时间")
                        .font(.headline)

                    HStack {
                        Text("15分钟")
                            .font(.caption)
                            .foregroundColor(.gray)

                        Slider(value: $dailyGoalMinutes, in: 15...120, step: 5)

                        Text("120分钟")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    Text("\(Int(dailyGoalMinutes)) 分钟/天")
                        .font(.caption)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.vertical, 8)

                Toggle("学习提醒", isOn: $learningReminders)
                    .onChange(of: learningReminders) { oldValue, newValue in
                        if newValue {
                            scheduleLearningReminder()
                        } else {
                            cancelLearningReminder()
                        }
                    }
            }

            // 学习偏好
            Section("学习偏好") {
                Picker("发音类型", selection: $pronunciationType) {
                    ForEach(pronunciationTypes, id: \.self) { type in
                        Text(type)
                    }
                }

                Toggle("显示字幕", isOn: $showSubtitles)

                VStack(alignment: .leading, spacing: 12) {
                    Text("练习题型偏好")
                        .font(.headline)

                    Picker("题型比例", selection: $questionTypeRatio) {
                        Text("选择题为主").tag(70.0)
                        Text("均衡练习").tag(50.0)
                        Text("填空题为主").tag(30.0)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                .padding(.vertical, 8)

                Toggle("自适应难度", isOn: $adaptiveDifficulty)
                    .help("根据学习表现自动调整题目难度")
            }

            // 学习报告
            Section("学习报告") {
                NavigationLink(destination: LearningReportView()) {
                    Label("查看学习报告", systemImage: "chart.line.uptrend.xyaxis")
                }

                NavigationLink(destination: AchievementView()) {
                    Label("我的成就", systemImage: "trophy.fill")
                }
            }

            // 数据管理
            Section("数据管理") {
                Button(action: exportLearningData) {
                    Label("导出学习数据", systemImage: "square.and.arrow.up.fill")
                }

                Button(action: resetLearningProgress) {
                    Label("重置学习进度", systemImage: "arrow.clockwise.circle.fill")
                        .foregroundColor(.red)
                }
                .confirmationDialog("确定要重置学习进度吗？", isPresented: .constant(false)) {
                    Button("重置", role: .destructive) {
                        resetProgress()
                    }
                }
            }
        }
        .navigationTitle("学习设置")
        .navigationBarTitleDisplayMode(.large)
    }

    private func scheduleLearningReminder() {
        // 实现学习提醒通知
        print("学习提醒已开启")
    }

    private func cancelLearningReminder() {
        // 取消学习提醒通知
        print("学习提醒已关闭")
    }

    private func exportLearningData() {
        // 实现数据导出功能
        print("导出学习数据")
    }

    private func resetLearningProgress() {
        // 显示确认对话框
        print("重置学习进度")
    }

    private func resetProgress() {
        // 实际重置逻辑
        print("学习进度已重置")
    }
}

struct LearningReportView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("学习报告")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                // 统计图表占位
                VStack(spacing: 16) {
                    Text("本周学习时长")
                        .font(.headline)

                    HStack(spacing: 20) {
                        VStack {
                            Text("3.5小时")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("总时长")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }

                        VStack {
                            Text("12")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("完成课时")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }

                        VStack {
                            Text("85%")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("正确率")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(radius: 4)

                Spacer()
            }
            .padding()
        }
    }
}

struct AchievementView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("我的成就")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 20) {
                    AchievementBadge(icon: "flame.fill", title: "连续学习", description: "7天", color: .orange)
                    AchievementBadge(icon: "book.fill", title: "单词大师", description: "100个", color: .blue)
                    AchievementBadge(icon: "trophy.fill", title: "课时达人", description: "12个", color: .yellow)
                    AchievementBadge(icon: "star.fill", title: "高分王", description: "95分", color: .purple)
                }
                .padding()

                Spacer()
            }
            .padding()
        }
    }
}

struct AchievementBadge: View {
    let icon: String
    let title: String
    let description: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(color)

            Text(title)
                .font(.caption)
                .fontWeight(.bold)

            Text(description)
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .frame(width: 120, height: 120)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

#Preview {
    LearningSettingsView()
}