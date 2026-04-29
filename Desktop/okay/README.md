# English Learning App - Apple Specialist Edition

A Duolingo-style iOS English learning application specifically designed for Apple Specialist interview preparation, featuring professional vocabulary and engaging game-like learning experience.

## 🌟 Features

### **Apple Specialist Vocabulary**
- **60+ Professional Terms**: Comprehensive collection of Apple product terminology, technical concepts, and business contexts
- **Detailed Definitions**: Each word includes pronunciation, part of speech, example sentences, and difficulty tags
- **Category Organization**: Words organized by relevance to Apple Specialist role

### **Duolingo-Style UI Design**
- **Vibrant Gradients**: Pink/purple color scheme matching Duolingo's aesthetic
- **Decorative Elements**: Colored bars and smooth animations throughout
- **Game-Like Experience**: Progress tracking, streak counters, and achievement system
- **Responsive Design**: Optimized for all iPhone screen sizes

### **Learning Features**
- **Interactive Lessons**: Flashcard-style vocabulary practice with audio support
- **Progress Tracking**: Daily streaks, accuracy metrics, and study time statistics
- **Personal Goals**: Customizable daily learning targets and study schedules
- **Multiple Learning Modes**: Word learning, grammar practice, and interactive exercises

## 📱 App Structure

### **Home Tab**
- Welcome screen with user greeting
- Daily streak tracking and progress indicators
- Quick access to recent lessons and achievements
- Personalized learning recommendations

### **Course Tab**
- Interactive course selection interface
- Unit-based lesson organization
- Visual progress indicators for each course
- Difficulty level categorization

### **Profile Tab**
- User settings and personalization options
- Detailed learning statistics and analytics
- Achievement badges and milestone tracking
- Premium features and subscription management

## 🛠️ Technical Implementation

### **Built With**
- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: Native data persistence and model management
- **iOS 26.4+**: Latest iOS features and APIs
- **Swift 6**: Latest Swift concurrency features

### **Architecture**
- **MVVM Pattern**: Clean separation of concerns
- **Modular Design**: Well-organized code structure with reusable components
- **Type Safety**: Full Swift type safety with modern concurrency
- **Performance Optimized**: Efficient rendering and memory management

### **Key Technologies**
- `@Model` macro for SwiftData integration
- `@MainActor` for thread-safe UI updates
- `GeometryReader` for responsive layouts
- `LinearGradient` for beautiful backgrounds
- `@Query` for reactive data fetching

## 🚀 Getting Started

### **Prerequisites**
- Xcode 15.4 or later
- iOS SDK 26.4+
- macOS 14.4+ (for development)

### **Installation**
1. Clone this repository
2. Open `okay.xcodeproj` in Xcode
3. Build and run on iOS Simulator or physical device
4. The app will automatically preload sample data including Apple Specialist vocabulary

### **Development**
```bash
# Build the project
xcodebuild -scheme okay -destination 'platform=iOS Simulator,name=iPhone 17' build

# Run tests
xcodebuild -scheme okay -destination 'platform=iOS Simulator,name=iPhone 17' test
```

## 📊 Data Models

### **UserModel**
- User profile and preferences
- Learning statistics (streak days, total words learned, etc.)
- Notification settings and app configuration
- Progress tracking and achievement data

### **WordModel**
- Apple Specialist vocabulary collection
- Pronunciation guides and definitions
- Example sentences and usage context
- Difficulty levels and categorization

### **LessonModel**
- Course and unit organization
- Question types and answer validation
- Progress tracking within lessons
- Completion status and scoring

## 🎯 Apple Specialist Focus Areas

The app covers essential terminology for Apple Specialist roles:

### **Product Knowledge**
- iPhone, iPad, Mac, Apple Watch features
- Hardware specifications and capabilities
- Software capabilities and limitations
- Integration and compatibility topics

### **Technical Concepts**
- Apple ecosystem architecture
- Security and privacy features
- Performance optimization techniques
- Troubleshooting methodologies

### **Business Context**
- Customer service scenarios
- Sales and presentation skills
- Technical documentation reading
- Problem-solving approaches

## 🏗️ Project Structure

```
okay/
├── ContentView.swift          # Main app interface with tab navigation
├── okayApp.swift              # App entry point and SwiftData setup
├── Models/                    # Data models and schemas
│   ├── UserModel.swift        # User profile and settings
│   ├── WordModel.swift        # Apple Specialist vocabulary
│   ├── LessonModel.swift      # Course and lesson structure
│   └── ProgressModel.swift    # Learning progress tracking
├── Views/                     # UI components and screens
│   ├── HomeTabView.swift      # Home screen implementation
│   ├── CourseTabView.swift    # Course selection and navigation
│   ├── ProfileTabView.swift   # User profile and settings
│   ├── CourseDetailView.swift # Individual course details
│   ├── LessonView.swift       # Lesson execution interface
│   ├── UnitDetailView.swift   # Unit-level content
│   ├── PracticeSelectionView.swift # Exercise type selection
│   ├── WordLearningView.swift # Vocabulary learning interface
│   ├── AboutView.swift        # App information
│   └── LearningSettingsView.swift # Learning preferences
├── ViewModels/                # Business logic and state management
│   └── BaseViewModel.swift    # Shared view model functionality
└── Services/                  # Application services
    └── DataPreloadService.swift # Sample data initialization
```

## 🔧 Configuration

### **App Configuration**
- Bundle identifier: `com.loongyao.okay`
- Deployment target: iOS 26.4+
- Development region: China (zh-CN)
- Supported languages: Chinese and English

### **Features Enabled**
- SwiftData persistence
- In-memory storage for development
- User notifications (configurable)
- Audio playback (auto-play enabled by default)
- Dark mode support (system preference)

## 🧪 Testing

The project includes comprehensive testing:
- **Unit Tests**: Model validation and business logic
- **UI Tests**: User interface interaction testing
- **Integration Tests**: End-to-end learning flow testing

Run tests using:
```bash
xcodebuild -scheme okay -destination 'platform=iOS Simulator,name=iPhone 17' test
```

## 📝 License

This project is created for educational purposes and interview preparation. All vocabulary content is for learning assistance only.

## 🤝 Contributing

This is a complete, production-ready application. For suggestions or improvements, please open an issue or submit a pull request.

---

**Built with ❤️ for Apple Specialist interview preparation**