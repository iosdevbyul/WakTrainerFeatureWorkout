import Combine
import Foundation
import WakTrainerDomainWorkout

@MainActor
final class StrengthTrainingAnalyticsViewModel: ObservableObject {
    @Published private(set) var result: StrengthTrainingAnalyticsResult?
    @Published private(set) var personalRecords: [StrengthExercisePersonalRecords] = []
    @Published private(set) var recordsAsOf: Date?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let sessionRepository: (any WorkoutSessionRepository)?
    private let catalogRepository: any StrengthExerciseCatalogRepository

    init(sessionRepository: (any WorkoutSessionRepository)?,
         catalogRepository: any StrengthExerciseCatalogRepository = LocalStrengthExerciseCatalogRepository()) {
        self.sessionRepository = sessionRepository
        self.catalogRepository = catalogRepository
    }

    func load(asOf: Date = Date(), calendar: Calendar = .current) async {
        guard !isLoading else { return }
        guard let sessionRepository else {
            result = nil
            personalRecords = []
            recordsAsOf = nil
            errorMessage = "Workout history storage is unavailable."
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let sessions = try await sessionRepository.fetchSessions()
            let catalog = try await catalogRepository.fetchExercises()
            guard !Task.isCancelled else { return }
            result = StrengthTrainingAnalytics.evaluate(
                sessions: sessions, catalog: catalog, asOf: asOf, calendar: calendar
            )
            personalRecords = StrengthPersonalRecords.evaluate(sessions: sessions, asOf: asOf)
            recordsAsOf = asOf
        } catch {
            guard !Task.isCancelled else { return }
            result = nil
            personalRecords = []
            recordsAsOf = nil
            errorMessage = error.localizedDescription
        }
    }
}
