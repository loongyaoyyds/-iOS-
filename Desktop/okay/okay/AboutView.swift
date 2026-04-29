import SwiftUI

struct AboutView: View {
    @State private var showAcknowledgments = false

    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                // 应用图标和信息
                VStack(spacing: 16) {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.blue)

                    Text("英语学习助手")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("版本 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.gray)

                    Text("Build 2026.04.29")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.top, 40)

                // 功能介绍
                VStack(alignment: .leading, spacing: 16) {
                    Text("功能特色")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)

                    FeatureRow(icon: "book.fill", title: "课程学习", description: "3个难度等级，30个单元，150个课时")
                    FeatureRow(icon: "questionmark.circle.fill", title: "智能练习", description: "4种题型，自适应难度")
                    FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "进度追踪", description: "实时统计，学习报告")
                    FeatureRow(icon: "brain.head.profile", title: "记忆算法", description: "科学复习，巩固记忆")
                }

                // 技术特色
                VStack(alignment: .leading, spacing: 16) {
                    Text("技术特色")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)

                    FeatureRow(icon: "swift", title: "SwiftUI原生", description: "流畅体验，高性能")
                    FeatureRow(icon: "internaldrive.fill", title: "本地存储", description: "SwiftData数据持久化")
                    FeatureRow(icon: "network", title: "离线可用", description: "随时随地学习")
                    FeatureRow(icon: "paintbrush.fill", title: "精美UI", description: "现代化界面设计")
                }

                // 联系方式
                VStack(spacing: 16) {
                    Text("联系我们")
                        .font(.title2)
                        .fontWeight(.bold)

                    ContactButton(icon: "envelope.fill", text: "support@englishlearning.app")
                    ContactButton(icon: "globe", text: "www.englishlearning.app")
                    ContactButton(icon: "bubble.left.fill", text: "在线客服")
                }

                // 开发者信息
                VStack(spacing: 12) {
                    Text("开发者")
                        .font(.headline)

                    Text("AI开发者")
                        .font(.subheadline)
                        .foregroundColor(.gray)

                    Text("© 2026 英语学习助手团队. All rights reserved.")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }

                // 版本说明
                VStack(spacing: 8) {
                    Text("版本说明")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text("当前版本: 1.0.0 (正式版)")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text("发布日期: 2026年4月29日")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                // 开源许可
                Button(action: { showAcknowledgments = true }) {
                    Text("开源许可")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                .sheet(isPresented: $showAcknowledgments) {
                    AcknowledgmentsView()
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle("关于应用")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(.blue)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding(.horizontal)
    }
}

struct ContactButton: View {
    let icon: String
    let text: String

    var body: some View {
        Button(action: {
            // 实现联系方式
        }) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                Text(text)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(8)
            .shadow(radius: 1)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal)
    }
}

struct AcknowledgmentsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("开源许可")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding()

                Text("""
                本应用使用了以下开源项目：

                • SwiftUI - Apple官方UI框架
                • SwiftData - Apple官方数据持久化框架
                • Combine - Apple响应式编程框架

                特别感谢：
                • 所有为本应用提供建议的用户
                • 开源社区的贡献者
                • Apple开发者社区

                免责声明：
                本应用仅供学习使用，不保证学习效果。
                如有问题，请联系客服。
                """)
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.horizontal)

                Spacer()
            }
        }
    }
}

#Preview {
    AboutView()
}