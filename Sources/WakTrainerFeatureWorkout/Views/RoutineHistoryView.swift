import Foundation
import SwiftUI
import WakTrainerCoreModels
import WakTrainerDomainWorkout

/// Read-only history over the same account-scoped repository as Workout History.
@MainActor
struct RoutineHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    let routine: WorkoutRoutine
    let sessionRepository: any WorkoutSessionRepository
    let weightUnit: WorkoutWeightUnit

    @State private var range: RoutineHistoryRange = .last90Days
    @State private var sessions: [StoredWorkoutSession] = []
    @State private var asOf = Date()
    @State private var isLoading = true
    @State private var error: String?

    private var summary: RoutineHistorySummary {
        RoutineHistoryAnalytics.evaluate(routineID: routine.id, sessions: sessions,
                                         since: range.since(asOf: asOf), asOf: asOf)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Routine") {
                    Text(routine.name).font(.headline)
                    Picker("Period", selection: $range) {
                        ForEach(RoutineHistoryRange.allCases, id: \.self) { item in
                            Text(item.label).tag(item)
                        }
                    }
                }
                if isLoading {
                    Section { ProgressView("Loading Workouts") }
                } else if let error {
                    Section {
                        Text(error).foregroundStyle(.secondary)
                        Button("Retry") { Task { await load() } }
                    }
                } else {
                    let result = summary
                    Section {
                        LabeledContent("Completed workouts", value: String(result.sessions.count))
                        RoutineAchievementMetricsView(counts: result.counts)
                    } header: {
                        Text("Target Achievement")
                    } footer: {
                        Text("Compares recorded reps and explicitly planned load with each workout's original routine. Verified achievement excludes sets that could not be compared; coverage shows how many planned working sets could be compared.")
                    }
                    Section("Workout History") {
                        if result.sessions.isEmpty {
                            Text("No completed workouts for this routine in the selected period.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(result.sessions) { session in
                                NavigationLink {
                                    RoutineSessionAchievementDetailView(session: session, weightUnit: weightUnit)
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(session.endDate.formatted(date: .abbreviated, time: .shortened))
                                            .font(.headline)
                                        Text(session.routineName).font(.subheadline)
                                        Text("\(session.counts.achieved) of \(session.counts.planned) planned targets confirmed")
                                            .font(.caption).foregroundStyle(.secondary)
                                        Text("\(session.counts.comparable) targets comparable")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Routine History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .task { await load() }
            .refreshable { await load() }
        }
    }

    private func load() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            let history = try await sessionRepository.fetchSessions()
            guard !Task.isCancelled else { return }
            sessions = history
            asOf = Date()
        } catch {
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }
}

private enum RoutineHistoryRange: CaseIterable, Hashable {
    case last30Days, last90Days, all

    var label: String {
        switch self {
        case .last30Days: return "Last 30 Days"
        case .last90Days: return "Last 90 Days"
        case .all: return "All Time"
        }
    }

    func since(asOf: Date) -> Date? {
        switch self {
        case .last30Days: return Calendar.current.date(byAdding: .day, value: -30, to: asOf)
        case .last90Days: return Calendar.current.date(byAdding: .day, value: -90, to: asOf)
        case .all: return nil
        }
    }
}

/// Shared with completed workout reports, including reports whose routine was
/// renamed/deleted. Retains unavailable metrics instead of converting to zero.
struct RoutineAchievementMetricsView: View {
    let counts: RoutineAchievementCounts

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            LabeledContent("Confirmed targets",
                           value: "\(counts.achieved) / \(counts.planned)")
            LabeledContent("Verified achievement", value: percent(counts.verifiedAchievementRate))
            LabeledContent("Comparison coverage", value: percent(counts.comparisonCoverage))
            LabeledContent("Below target", value: String(counts.belowTarget))
            LabeledContent("Not recorded", value: String(counts.notRecorded))
            LabeledContent("Skipped", value: String(counts.skipped))
            LabeledContent("Not comparable", value: String(counts.notComparable))
        }
        .font(.subheadline)
        .monospacedDigit()
    }

    private func percent(_ fraction: Double?) -> String {
        fraction?.formatted(.percent.precision(.fractionLength(0))) ?? "—"
    }
}

private struct RoutineSessionAchievementDetailView: View {
    let session: RoutineSessionAchievement
    let weightUnit: WorkoutWeightUnit

    var body: some View {
        List {
            Section {
                Text(session.routineName).font(.headline)
                Text(session.endDate.formatted(date: .abbreviated, time: .shortened))
                    .foregroundStyle(.secondary)
                RoutineAchievementMetricsView(counts: session.counts)
            } footer: {
                Text("Targets are from the plan saved at workout start. Effort, rest and technique are not graded.")
            }
            ForEach(session.exercises) { item in
                Section {
                    Text(item.exercise.equipment.displayName).foregroundStyle(.secondary)
                    Text("\(item.recordedNonWarmupSets) recorded non-warm-up sets")
                        .font(.caption).foregroundStyle(.secondary)
                    if item.targets.isEmpty {
                        Text("No working-set targets.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(item.targets) { set in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Set \(set.setNumber)").font(.headline)
                                Spacer()
                                Text(set.outcome.label).font(.caption.weight(.semibold))
                                    .foregroundStyle(set.outcome == .achieved ? Color.primary : Color.secondary)
                            }
                            LabeledContent("Planned", value: targetDescription(set.target))
                            if let actual = set.actual, actual.isCompleted {
                                LabeledContent("Recorded", value: actualDescription(actual))
                            }
                            if set.outcome == .notComparable {
                                Text("Set alignment or required recorded values could not be verified.")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .font(.subheadline)
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text(item.exercise.name)
                }
            }
            if session.recordedUnplannedNonWarmupSets > 0 {
                Section("Unplanned Exercises") {
                    Text("\(session.recordedUnplannedNonWarmupSets) recorded non-warm-up sets excluded from target metrics.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Workout Targets")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func targetDescription(_ target: RoutineSet) -> String {
        let reps = "\(target.repetitions) reps"
        guard let load = target.weightKilograms else { return reps }
        return reps + " · " + formattedLoad(load)
    }

    private func actualDescription(_ set: StrengthSetRecord) -> String {
        let reps = set.repetitions.flatMap { (1...999).contains($0) ? "\($0) reps" : nil } ?? "Reps unavailable"
        guard let load = set.weightKilograms, load.isFinite, load > 0 else { return reps }
        return reps + " · " + formattedLoad(load)
    }

    private func formattedLoad(_ kilograms: Double) -> String {
        let value = weightUnit.fromKilograms(kilograms).formatted(.number.precision(.fractionLength(0...3)))
        return value + " " + weightUnit.rawValue
    }
}

private extension RoutineTargetOutcome {
    var label: String {
        switch self {
        case .achieved: return "Achieved"
        case .belowTarget: return "Below target"
        case .notRecorded: return "Not recorded"
        case .skipped: return "Skipped"
        case .notComparable: return "Not comparable"
        }
    }
}
