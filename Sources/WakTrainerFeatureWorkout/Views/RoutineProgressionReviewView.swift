import Foundation
import SwiftUI
import WakTrainerCoreModels
import WakTrainerDomainWorkout

/// Explicit review only. Applying selected targets returns a draft to the
/// routine editor; the existing Save action remains the persistence boundary.
@MainActor
struct RoutineProgressionReviewView: View {
    @Environment(\.dismiss) private var dismiss
    let routine: WorkoutRoutine
    let sessionRepository: any WorkoutSessionRepository
    let weightUnit: WorkoutWeightUnit
    let onApply: (WorkoutRoutine) -> Void

    @State private var minimumReps = 8
    @State private var maximumReps = 12
    @State private var incrementText = ""
    @State private var isLoading = false
    @State private var reviews: [RoutineProgressionReview] = []
    @State private var selected: Set<RoutineProgressionKey> = []
    @State private var generatedSettings: RoutineProgressionSettings?
    @State private var evidenceDates: [UUID: Date] = [:]
    @State private var error: String?

    private var settings: RoutineProgressionSettings? {
        let raw = incrementText.trimmingCharacters(in: .whitespacesAndNewlines)
        let increment: Double?
        if raw.isEmpty {
            increment = nil
        } else {
            guard let parsed = Double(raw.replacingOccurrences(of: ",", with: ".")),
                  parsed.isFinite, parsed > 0 else { return nil }
            increment = weightUnit.toKilograms(parsed)
        }
        let result = RoutineProgressionSettings(minimumRepetitions: minimumReps,
                  maximumRepetitions: maximumReps, weightIncrementKilograms: increment)
        return result.isValid ? result : nil
    }

    private var hasCurrentReview: Bool {
        guard let generatedSettings, let settings else { return false }
        return generatedSettings == settings
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper("Minimum reps: \(minimumReps)", value: $minimumReps, in: 1...30)
                        .onChange(of: minimumReps) { _, _ in invalidateReview() }
                    Stepper("Maximum reps: \(maximumReps)", value: $maximumReps, in: 1...30)
                        .onChange(of: maximumReps) { _, _ in invalidateReview() }
                    HStack {
                        Text("Load increment (\(weightUnit.rawValue))")
                        TextField("Optional", text: $incrementText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .onChange(of: incrementText) { _, _ in invalidateReview() }
                    }
                    if settings == nil {
                        Text("Check the repetition range and optional positive load increment.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Your Target Range")
                } footer: {
                    Text("Choose the rep range and, optionally, your available load increment. A load change is never inferred from missing data.")
                }
                .disabled(isLoading)

                Section {
                    if isLoading {
                        ProgressView("Reviewing Workouts")
                    } else {
                        Button("Generate Review") { Task { await generate() } }
                            .disabled(settings == nil)
                    }
                } footer: {
                    Text("Compares your two latest matching completed sessions within 42 days. Suggestions use recorded effort and matching sets, not an individual readiness assessment.")
                }

                if let error {
                    Section { Text(error).foregroundStyle(.secondary) }
                }

                if hasCurrentReview {
                    Section {
                        if reviews.isEmpty {
                            Text("No working sets to review.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(reviews) { review in
                                reviewRow(review)
                            }
                        }
                    } header: {
                        Text("Set-by-Set Review")
                    } footer: {
                        Text("Select only the changes you want to consider. Unselected sets remain unchanged.")
                    }
                    Section {
                        Button("Apply to Draft") { apply() }
                            .disabled(selected.isEmpty || isLoading)
                    } footer: {
                        Text("Review the changed targets in the routine editor, then tap Save to keep them. Workout history will not change.")
                    }
                }
            }
            .navigationTitle("Review Next Targets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func reviewRow(_ review: RoutineProgressionReview) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let proposed = review.proposed {
                Toggle(isOn: Binding(
                    get: { selected.contains(review.id) },
                    set: { enabled in
                        if enabled { selected.insert(review.id) }
                        else { selected.remove(review.id) }
                    }
                )) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(review.exerciseName) · Set \(review.setNumber)").font(.headline)
                        Text(review.equipment.displayName).font(.caption).foregroundStyle(.secondary)
                        Text("\(targetLabel(review.original)) → \(targetLabel(proposed))")
                            .font(.subheadline)
                    }
                }
            } else {
                Text("\(review.exerciseName) · Set \(review.setNumber)").font(.headline)
                Text(review.equipment.displayName).font(.caption).foregroundStyle(.secondary)
                Text("Keep \(targetLabel(review.original))").font(.subheadline)
            }
            Text(review.reason.explanation).font(.caption).foregroundStyle(.secondary)
            let dates = review.evidenceSessionIDs.compactMap { evidenceDates[$0] }
            if dates.count == 2 {
                Text(dates.map { $0.formatted(date: .abbreviated, time: .omitted) }.joined(separator: " · "))
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func targetLabel(_ set: RoutineSet) -> String {
        guard let kg = set.weightKilograms else { return "\(set.repetitions) reps" }
        let value = weightUnit.fromKilograms(kg).formatted(.number.precision(.fractionLength(0...3)))
        return "\(set.repetitions) reps · \(value) \(weightUnit.rawValue)"
    }

    private func invalidateReview() {
        generatedSettings = nil
        reviews = []
        selected = []
        evidenceDates = [:]
        error = nil
    }

    private func generate() async {
        guard !isLoading, let settings else { return }
        invalidateReview()
        isLoading = true
        defer { isLoading = false }
        do {
            let sessions = try await sessionRepository.fetchSessions()
            guard !Task.isCancelled, self.settings == settings else { return }
            let result = try RoutineProgressionEngine.review(routine: routine, sessions: sessions,
                                                             settings: settings)
            var newest: [UUID: StoredWorkoutSession] = [:]
            for entry in sessions {
                if let current = newest[entry.session.id], current.updatedAt >= entry.updatedAt { continue }
                newest[entry.session.id] = entry
            }
            evidenceDates = newest.compactMapValues { $0.session.timing.endDate }
            reviews = result
            generatedSettings = settings
        } catch {
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }

    private func apply() {
        guard hasCurrentReview, !selected.isEmpty else { return }
        do {
            let revised = try RoutineProgressionEngine.applying(reviews, selected: selected, to: routine)
            onApply(revised)
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

private extension RoutineProgressionReason {
    var explanation: String {
        switch self {
        case .addRepetition:
            return "Both comparable sessions reached the target with recorded effort within the review threshold."
        case .increaseLoad:
            return "Both sessions reached the repetition ceiling; uses your entered increment and lower rep bound."
        case .insufficientRecentHistory:
            return "Two recent completed sessions from this routine are required."
        case .inconsistentRoutine:
            return "The recent exercise snapshots or actual sets do not match the current targets."
        case .unsupportedEquipment:
            return "This equipment does not have a comparable load progression in this review."
        case .targetOutsideRange:
            return "The current target is outside your chosen repetition range."
        case .missingLoad:
            return "Comparable recorded load is missing or differs from the target."
        case .targetNotMet:
            return "The target was not reached in both sessions."
        case .missingEffort:
            return "Both sessions need explicitly recorded RPE or RIR."
        case .highReportedEffort:
            return "Recorded effort exceeded the review threshold."
        case .loadIncrementUnavailable:
            return "No supported load change within your entered limits is available."
        }
    }
}
