import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            HomeTabView()
                .tabItem {
                    Label("首页", systemImage: "house.fill")
                }

            CourseTabView()
                .tabItem {
                    Label("课程", systemImage: "book.fill")
                }

            ProfileTabView()
                .tabItem {
                    Label("我的", systemImage: "person.fill")
                }
        }
        .accentColor(.blue)
    }
}

struct HomeTabView: View {
    @Query private var courses: [CourseModel]
    @Query private var users: [UserModel]

    var body: some View {
        ZStack {
            // 类多伶国风格背景 - 参考图片样式
            

            // 顶部彩色装饰条
            VStack(spacing: 0) {
                GeometryReader { geometry in
                    HStack(spacing: 0) {
                        Color(red: 255/255, green: 120/255, blue: 140/255).frame(width: geometry.size.width / 3, height: 4)
                        Color(red: 255/255, green: 70/255, blue: 110/255).frame(width: geometry.size.width / 3, height: 4)
                        Color(red: 255/255, green: 120/255, blue: 140/255).frame(width: geometry.size.width / 3, height: 4)
                    }
                }

                Spacer()
            }

            // 类多伶国风格背景 - 参考图片样式
            LinearGradient(
                colors: [Color(red: 255/255, green: 200/255, blue: 230/255), Color(red: 215/255, green: 200/255, blue: 255/255)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()


            NavigationView {
                ScrollView {
                    VStack(spacing: 30) {
                        // 欢迎文字
                        VStack(spacing: 12) {
                            Text("欢迎回来！")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)

                            Text("继续你的学习之旅")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 40)
                        .padding(.horizontal)

                        HStack(spacing: 16) {
                            if let firstCourse = courses.first {
                                NavigationLink(destination: PracticeSelectionView(course: firstCourse)) {
                                    QuickActionButton(title: "继续学习", icon: "play.circle.fill", color: .blue)
                                }
                            } else {
                                QuickActionButton(title: "继续学习", icon: "play.circle.fill", color: .blue)
                            }

                            NavigationLink(destination: CourseTabView()) {
                                QuickActionButton(title: "我的课程", icon: "book.fill", color: .green)
                            }
                        }
                        .padding(.horizontal)

                        if !courses.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("最近学习")
                                    .font(.headline)
                                    .padding(.horizontal)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(courses.prefix(3)) { course in
                                            RecentCourseCard(course: course)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("学习统计")
                                .font(.headline)
                                .padding(.horizontal)

                            HStack(spacing: 16) {
                                if let user = users.first {
                                    StatCard(title: "完成课时", value: "\(user.totalLessonsCompleted)", color: .blue)
                                    StatCard(title: "学习单词", value: "\(user.totalWordsLearned)", color: .green)
                                    StatCard(title: "连续天数", value: "\(user.currentStreakDays)", color: .orange)
                                } else {
                                    StatCard(title: "完成课时", value: "0", color: .blue)
                                    StatCard(title: "学习单词", value: "0", color: .green)
                                    StatCard(title: "连续天数", value: "0", color: .orange)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
                .navigationTitle("首页")
            }
        }
    }
}

struct CourseTabView: View {
    @Query private var courses: [CourseModel]

    var body: some View {
        ZStack {
            // 类多伶国风格背景 - 参考图片样式
            ZStack {
                // 主渐变背景 - 参考多伶国图片样式
                LinearGradient(
                    colors: [Color(red: 255/255, green: 200/255, blue: 230/255), Color(red: 215/255, green: 200/255, blue: 255/255)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // 顶部彩色装饰条 - 更粗更明显
                VStack(spacing: 0) {
                    GeometryReader { geometry in
                        HStack(spacing: 0) {
                            Color(red: 255/255, green: 120/255, blue: 140/255).frame(width: geometry.size.width / 3, height: 8)
                            Color(red: 255/255, green: 70/255, blue: 110/255).frame(width: geometry.size.width / 3, height: 8)
                            Color(red: 255/255, green: 120/255, blue: 140/255).frame(width: geometry.size.width / 3, height: 8)
                        }
                    }

                    Spacer()
                }

                // 装饰性元素 - 更多圆点
                GeometryReader { geometry in
                    ForEach(0..<20) { i in
                        Circle()
                            .fill(Color.white.opacity(0.05))
                            .frame(width: CGFloat.random(in: 20...120), height: CGFloat.random(in: 20...120))
                            .position(
                                x: CGFloat.random(in: 0...geometry.size.width),
                                y: CGFloat.random(in: 0...geometry.size.height)
                            )
                    }
                }
                .ignoresSafeArea()
            }

            NavigationView {
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(courses) { course in
                            CourseRowView(course: course)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical)
                }
                .navigationTitle("英语课程")
            }
        }
    }
}

struct ProfileTabView: View {
    @Query private var users: [UserModel]
    @Environment(\.modelContext) private var modelContext
    @State private var editingName = false
    @State private var userName = ""

    private func formatStudyTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = (Int(timeInterval) % 3600) / 60
        return "\(hours)小时\(minutes)分钟"
    }

    private func saveUserName() {
        guard !userName.isEmpty, let user = users.first else { return }
        user.name = userName
        try? modelContext.save()
    }

    var body: some View {
        NavigationView {
            List {
                if let user = users.first {
                    VStack(spacing: 16) {
                        Image(systemName: user.avatar)
                            .font(.system(size: 80))
                            .foregroundColor(.blue)

                        Text(user.name)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color.blue.opacity(0.1))
                                    .shadow(color: .blue.opacity(0.2), radius: 5, x: 0, y: 2)
                            )

                        Text(user.currentLevel.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.gray)

                        HStack(spacing: 30) {
                            VStack {
                                Text("\(user.totalLessonsCompleted)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                Text("完成课程")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }

                            VStack {
                                Text("\(user.totalWordsLearned)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                Text("学习单词")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }

                            VStack {
                                Text("\(user.currentStreakDays)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                Text("连续天数")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity)
                }

                if let user = users.first {
                    Section("学习统计") {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("总学习时长")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text(formatStudyTime(user.totalStudyTime))
                                    .font(.headline)
                            }

                            Spacer()

                            VStack(alignment: .leading) {
                                Text("完成课程")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("\(user.totalLessonsCompleted)个")
                                    .font(.headline)
                            }
                        }
                    }
                }

                Section("设置") {
                    NavigationLink(destination: LearningSettingsView()) {
                        Label("学习设置", systemImage: "gear")
                    }

                    NavigationLink(destination: AboutView()) {
                        Label("关于应用", systemImage: "info.circle.fill")
                    }
                }
            }
            .navigationTitle("个人中心")
        }
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    @State private var isPressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isPressed = false
                }
            }
        }) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)

                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, minHeight: 100)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(color)
                    .shadow(color: color.opacity(0.4), radius: 10, x: 0, y: 5)
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
    }
}

struct RecentCourseCard: View {
    let course: CourseModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: course.icon)
                .font(.system(size: 30))
                .foregroundColor(.blue)

            Text(course.title)
                .font(.headline)
                .lineLimit(2)

            Text(course.difficulty.rawValue)
                .font(.caption)
                .foregroundColor(.gray)

            ProgressView(value: course.overallProgress())
                .progressViewStyle(LinearProgressViewStyle())
                .tint(.blue)
        }
        .frame(width: 160, height: 140)
        .padding()
        .background(Color(.systemBackground).opacity(0.7))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    @State private var animatedValue = 0

    var body: some View {
        VStack(spacing: 8) {
            Text("\(animatedValue)")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(color)
                .onAppear {
                    withAnimation(.easeOut(duration: 1.0)) {
                        animatedValue = Int(value) ?? 0
                    }
                }

            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, minHeight: 90)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        )
    }
}

struct CourseRowView: View {
    let course: CourseModel
    @State private var isPressed = false

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: course.icon)
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 70, height: 70)
                .background(
                    Circle()
                        .fill(courseColor(for: course.difficulty))
                        .shadow(color: courseColor(for: course.difficulty).opacity(0.3), radius: 8, x: 0, y: 4)
                )
                .scaleEffect(isPressed ? 0.9 : 1.0)

            VStack(alignment: .leading, spacing: 10) {
                Text(course.title)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(course.difficulty.rawValue)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(courseColor(for: course.difficulty).opacity(0.1))
                    .cornerRadius(8)

                VStack(alignment: .leading, spacing: 4) {
                    ProgressView(value: course.overallProgress())
                        .progressViewStyle(LinearProgressViewStyle())
                        .tint(courseColor(for: course.difficulty))
                        .scaleEffect(x: 1, y: 1.5, anchor: .center)

                    HStack {
                        Text("进度: \(Int(course.overallProgress() * 100))%")
                            .font(.caption2)
                            .foregroundColor(.gray)

                        Spacer()

                        Text("\(course.totalUnits)个单元")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }

            Spacer()

            NavigationLink(destination: PracticeSelectionView(course: course)) {
                Text("开始")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(courseColor(for: course.difficulty))
                            .shadow(color: courseColor(for: course.difficulty).opacity(0.3), radius: 5, x: 0, y: 2)
                    )
            }
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color(.systemBackground).opacity(0.8))
                .shadow(color: courseColor(for: course.difficulty).opacity(0.2), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 25)
                .stroke(courseColor(for: course.difficulty).opacity(0.1), lineWidth: 1)
        )
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isPressed = false
                }
            }
        }
    }

    private func courseColor(for difficulty: DifficultyLevel) -> Color {
        switch difficulty {
        case .level1:
            return Color.green
        case .level2:
            return Color.orange
        case .level3:
            return Color.red
        }
    }
}

// MARK: - 单词学习视图
struct WordLearningView: View {
    let course: CourseModel
    @State private var currentWordIndex = 0
    @State private var showMeaning = false
    @State private var correctAnswers = 0
    @State private var cardOffset: CGFloat = 0
    @State private var showSuccessAnimation = false

    // 获取课程中的所有单词（通过预加载数据）
    private var courseWords: [WordModel] {
        // Apple Specialist 岗位面试专用词汇
        return WordModel.appleSpecialistWords
    }

    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // 顶部进度和统计
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("单词学习")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("\(currentWordIndex + 1) / \(courseWords.count)")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 5) {
                        Text("认识率")
                            .font(.caption)
                            .foregroundColor(.gray)

                        Text("\(calculateAccuracy())%")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                }
                .padding(.horizontal)

                // 进度条
                VStack(spacing: 8) {
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)

                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(height: 8)
                            .scaleEffect(x: CGFloat(currentWordIndex) / CGFloat(courseWords.count), y: 1, anchor: .leading)
                            .animation(.easeOut, value: currentWordIndex)
                    }
                }
                .padding(.horizontal)

                if currentWordIndex < courseWords.count {
                    let word = courseWords[currentWordIndex]

                    // 单词卡片
                    ZStack {
                        // 卡片背景
                        RoundedRectangle(cornerRadius: 30)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)

                        VStack(spacing: 30) {
                            // 单词
                            Text(word.word)
                                .font(.system(size: 56, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                                .padding(.top, 40)

                            // 音标（如果有）
                            if let phonetic = word.phoneticUS {
                                Text(phonetic)
                                    .font(.title3)
                                    .foregroundColor(.blue)
                                    .padding(.horizontal)
                                    .padding(.vertical, 8)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(15)
                            }

                            if showMeaning {
                                VStack(spacing: 15) {
                                    // 中文意思
                                    Text(word.meaningZH)
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.primary)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal)

                                    // 词性
                                    Text(word.partOfSpeech.description)
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(10)

                                    // 例句
                                    if let firstExample = word.exampleSentences.first {
                                        VStack(spacing: 8) {
                                            Text("例句")
                                                .font(.caption)
                                                .foregroundColor(.gray)

                                            Text(firstExample)
                                                .font(.body)
                                                .foregroundColor(.gray)
                                                .multilineTextAlignment(.center)
                                                .padding(.horizontal)
                                                .padding(.vertical, 12)
                                                .background(Color.gray.opacity(0.05))
                                                .cornerRadius(15)
                                        }
                                    }

                                    // 标签
                                    HStack(spacing: 8) {
                                        ForEach(word.tags.prefix(3), id: \.self) { tag in
                                            Text(tag)
                                                .font(.caption)
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .background(Color.blue.opacity(0.7))
                                                .cornerRadius(10)
                                        }
                                    }
                                }
                                .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
                            } else {
                                // 提示文字
                                VStack(spacing: 20) {
                                    Image(systemName: "eye.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.blue.opacity(0.6))

                                    Text("点击显示意思")
                                        .font(.headline)
                                        .foregroundColor(.blue)

                                    Text("第\(currentWordIndex + 1)个单词")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }

                            Spacer()
                        }
                        .padding()
                    }
                    .padding(.horizontal)
                    .offset(x: cardOffset)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            showMeaning.toggle()
                        }
                    }
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                cardOffset = gesture.translation.width
                            }
                            .onEnded { gesture in
                                if gesture.translation.width < -100 {
                                    // 向左滑动，下一个单词
                                    nextWord()
                                } else if gesture.translation.width > 100 {
                                    // 向右滑动，上一个单词
                                    previousWord()
                                }
                                cardOffset = 0
                            }
                    )

                    // 操作按钮
                    HStack(spacing: 20) {
                        Button(action: {
                            nextWord()
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title3)

                                Text("不认识")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                Capsule()
                                    .fill(Color.red.gradient)
                                    .shadow(color: .red.opacity(0.3), radius: 8, x: 0, y: 4)
                            )
                        }

                        Button(action: {
                            correctAnswers += 1
                            withAnimation {
                                showSuccessAnimation = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                showSuccessAnimation = false
                                nextWord()
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title3)

                                Text("认识")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                Capsule()
                                    .fill(Color.green.gradient)
                                    .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                } else {
                    // 学习完成
                    VStack(spacing: 30) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 100))
                            .foregroundColor(.yellow)
                            .shadow(color: .yellow.opacity(0.5), radius: 15, x: 0, y: 5)

                        Text("学习完成！")
                            .font(.system(size: 36, weight: .bold, design: .rounded))

                        VStack(spacing: 10) {
                            Text("认识率: \(calculateAccuracy())%")
                                .font(.title2)
                                .foregroundColor(.primary)

                            Text("已认识 \(correctAnswers) / \(courseWords.count) 个单词")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }

                        HStack(spacing: 20) {
                            Button(action: {
                                // 分享功能
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "square.and.arrow.up")
                                    Text("分享")
                                }
                                .font(.headline)
                                .foregroundColor(.blue)
                                .padding()
                                .padding(.horizontal, 20)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(25)
                            }

                            Button(action: {
                                currentWordIndex = 0
                                correctAnswers = 0
                                showMeaning = false
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "arrow.clockwise")
                                    Text("重新开始")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .padding(.horizontal, 20)
                                .background(Color.blue.gradient)
                                .cornerRadius(25)
                            }
                        }
                    }
                    .padding()
                    .padding(.vertical, 40)
                    .background(
                        RoundedRectangle(cornerRadius: 30)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
                    )
                    .padding(.horizontal)
                }

                Spacer()
            }
            .padding(.top)
        }
        .navigationTitle(course.title)
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showSuccessAnimation {
                SuccessAnimationView()
            }
        }
    }

    private func calculateAccuracy() -> Int {
        guard currentWordIndex > 0 else { return 0 }
        return Int(Double(correctAnswers) / Double(currentWordIndex) * 100)
    }

    private func nextWord() {
        if currentWordIndex < courseWords.count - 1 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                currentWordIndex += 1
                showMeaning = false
            }
        }
    }

    private func previousWord() {
        if currentWordIndex > 0 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                currentWordIndex -= 1
                showMeaning = false
            }
        }
    }
}

// MARK: - 成功动画视图
struct SuccessAnimationView: View {
    @State private var scale = 0.0
    @State private var opacity = 1.0

    var body: some View {
        ZStack {
            Color.green.opacity(0.2)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.green)
                    .scaleEffect(scale)
                    .opacity(opacity)

                Text("太棒了！")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                    .scaleEffect(scale)
                    .opacity(opacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1.2
            }
            withAnimation(.easeOut(duration: 0.8)) {
                opacity = 0.0
            }
        }
    }
}

// MARK: - 练习选择视图
struct PracticeSelectionView: View {
    let course: CourseModel
    @State private var selectedMode: PracticeMode?

    enum PracticeMode: String, Identifiable {
        case word, grammar

        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                // 标题
                VStack(spacing: 10) {
                    Text(course.title)
                        .font(.system(size: 32, weight: .bold, design: .rounded))

                    Text("选择你的练习模式")
                        .font(.title3)
                        .foregroundColor(.gray)
                }
                .padding(.top, 40)

                Spacer()

                // 练习模式选择
                VStack(spacing: 20) {
                    PracticeModeCard(
                        icon: "character.book.closed.fill",
                        title: "单词学习",
                        description: "掌握Apple Specialist必备词汇",
                        color: .blue,
                        action: {
                            selectedMode = .word
                        }
                    )

                    PracticeModeCard(
                        icon: "list.bullet.rectangle.fill",
                        title: "语法练习",
                        description: "提升专业英语表达能力",
                        color: .green,
                        action: {
                            selectedMode = .grammar
                        }
                    )
                }
                .padding(.horizontal)

                Spacer()

                // 当前进度
                VStack(spacing: 15) {
                    Text("课程进度")
                        .font(.headline)
                        .foregroundColor(.gray)

                    HStack(spacing: 20) {
                        VStack(spacing: 5) {
                            Text("\(Int(course.overallProgress() * 100))%")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.blue)

                            Text("完成度")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }

                        VStack(spacing: 5) {
                            Text("\(course.units.count)")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.green)

                            Text("单元数")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }

                        VStack(spacing: 5) {
                            Text("\(course.estimatedHours)h")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.orange)

                            Text("预计时间")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
        }
        .navigationTitle("练习模式")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedMode) { mode in
            switch mode {
            case .word:
                WordLearningView(course: course)
            case .grammar:
                GrammarPracticeView(course: course)
            }
        }
    }
}

// MARK: - 练习模式卡片
struct PracticeModeCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let action: () -> Void
    @State private var isPressed = false
    @State private var isHovered = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isPressed = false
                    action()
                }
            }
        }) {
            HStack(spacing: 20) {
                Image(systemName: icon)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(
                        Circle()
                            .fill(color.gradient)
                            .shadow(color: color.opacity(0.4), radius: 12, x: 0, y: 6)
                    )

                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)

                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.title3)
                    .foregroundColor(.gray)
                    .opacity(isHovered ? 1.0 : 0.5)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                    .shadow(color: color.opacity(0.2), radius: 10, x: 0, y: 5)
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .onHover { hovering in
            withAnimation(.easeInOut) {
                isHovered = hovering
            }
        }
    }
}

// MARK: - 语法练习视图
struct GrammarPracticeView: View {
    let course: CourseModel
    @State private var currentQuestionIndex = 0
    @State private var userAnswer = ""
    @State private var showResult = false
    @State private var correctAnswers = 0

    // 获取所有问题的扁平列表
    private var allQuestions: [QuestionModel] {
        var questions: [QuestionModel] = []
        for unit in course.units {
            for lesson in unit.lessons {
                questions.append(contentsOf: lesson.questions)
            }
        }
        return questions
    }

    var body: some View {
        VStack(spacing: 20) {
            if currentQuestionIndex < allQuestions.count {
                let question = allQuestions[currentQuestionIndex]

                // 进度条
                VStack(spacing: 10) {
                    ProgressView(value: Double(currentQuestionIndex), total: Double(allQuestions.count))
                        .progressViewStyle(LinearProgressViewStyle())
                        .tint(.green)

                    Text("第 \(currentQuestionIndex + 1) / \(allQuestions.count) 题")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)

                // 问题内容
                VStack(alignment: .leading, spacing: 15) {
                    Text(question.questionText)
                        .font(.headline)
                        .padding()

                    if !question.options.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(question.options, id: \.self) { option in
                                Button(action: {
                                    userAnswer = option
                                }) {
                                    HStack {
                                        Text(option)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        if userAnswer == option {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.blue)
                                        }
                                    }
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                }
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        TextField("输入你的答案", text: $userAnswer)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal)
                    }

                    Button(action: {
                        checkAnswer()
                    }) {
                        Text("提交答案")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .cornerRadius(15)
                    }
                    .padding(.horizontal)
                    .disabled(userAnswer.isEmpty)

                    if showResult {
                        if question.checkAnswer(userAnswer) {
                            Text("✅ 回答正确！")
                                .foregroundColor(.green)
                                .padding()
                        } else {
                            Text("❌ 正确答案: \(question.correctAnswer)")
                                .foregroundColor(.red)
                                .padding()
                        }
                    }
                }
                .padding()
            } else {
                // 练习完成
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)

                    Text("练习完成！")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("正确率: \(correctAnswers)/\(allQuestions.count)")
                        .font(.title2)
                        .foregroundColor(.gray)

                    Button(action: {
                        currentQuestionIndex = 0
                        correctAnswers = 0
                        userAnswer = ""
                        showResult = false
                    }) {
                        Text("重新开始")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .padding(.horizontal, 30)
                            .background(Color.green)
                            .cornerRadius(25)
                    }
                }
                .padding()
            }

            Spacer()
        }
        .padding(.vertical)
        .navigationTitle("语法练习")
    }

    private func checkAnswer() {
        guard !userAnswer.isEmpty else { return }
        showResult = true

        if allQuestions[currentQuestionIndex].checkAnswer(userAnswer) {
            correctAnswers += 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            nextQuestion()
        }
    }

    private func nextQuestion() {
        if currentQuestionIndex < allQuestions.count - 1 {
            currentQuestionIndex += 1
            userAnswer = ""
            showResult = false
        }
    }
#Preview {
    ContentView()
        .modelContainer(for: [CourseModel.self, UserModel.self], inMemory: true)
}
}