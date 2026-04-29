import Foundation
import Combine
import SwiftData

class BaseViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var error: Error?
    @Published var isErrorPresented: Bool = false

    let modelContext: ModelContext
    private var cancellables = Set<AnyCancellable>()

    init(modelContext: ModelContext? = nil) {
        if let context = modelContext {
            self.modelContext = context
        } else {
            do {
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
                let config = ModelConfiguration(isStoredInMemoryOnly: true)
                let container = try ModelContainer(for: schema, configurations: [config])
                self.modelContext = ModelContext(container)
            } catch {
                fatalError("Failed to create ModelContext: \(error)")
            }
        }
        setupErrorHandling()
    }

    private func setupErrorHandling() {
        $error
            .compactMap { $0 }
            .sink { [weak self] _ in
                self?.isErrorPresented = true
            }
            .store(in: &cancellables)
    }

    func setError(_ error: Error) {
        self.error = error
        self.isErrorPresented = true
    }

    func clearError() {
        error = nil
        isErrorPresented = false
    }

    func saveData() {
        do {
            try modelContext.save()
        } catch {
            setError(error)
            print("Failed to save data: \(error)")
        }
    }

    func saveDataAsync() -> AnyPublisher<Void, Error> {
        Future { [weak self] promise in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try self?.modelContext.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .receive(on: DispatchQueue.main)
        .eraseToAnyPublisher()
    }

    func delete<T: PersistentModel>(_ object: T) {
        modelContext.delete(object)
        saveData()
    }

    func batchDelete<T: PersistentModel>(_ objects: [T]) {
        objects.forEach { modelContext.delete($0) }
        saveData()
    }

    deinit {
        cancellables.removeAll()
    }
}

extension BaseViewModel {
    static func createPreviewViewModel() -> BaseViewModel {
        BaseViewModel()
    }
}

struct Response<T> {
    let data: T?
    let error: Error?
    let isLoading: Bool

    init(data: T? = nil, error: Error? = nil, isLoading: Bool = false) {
        self.data = data
        self.error = error
        self.isLoading = isLoading
    }

    var isSuccess: Bool {
        data != nil && error == nil
    }

    var isFailure: Bool {
        error != nil
    }
}

enum LoadingState {
    case idle
    case loading
    case loaded
    case error(Error)

    var isLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }

    var error: Error? {
        if case .error(let error) = self {
            return error
        }
        return nil
    }

    var isLoaded: Bool {
        if case .loaded = self {
            return true
        }
        return false
    }
}