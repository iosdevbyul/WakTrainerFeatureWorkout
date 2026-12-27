import Charts
import SwiftUI
import WakTrainerCoreModels
import WakTrainerDomainWorkout

/// Read-only analytics over the same account-scoped completed history.
@MainActor
struct StrengthTrainingAnalyticsView: View {
    @StateObject private var viewModel: StrengthTrainingAnalyticsViewModel
    @State private var exerciseKey: StrengthProgressKey?
    @State private var metric: StrengthProgressMetric = .maximumWeight
    @State private var weekStart: Date?

    init(sessionRepository: (any WorkoutSessionRepository)?) {
        _viewModel = StateObject(wrappedValue: StrengthTrainingAnalyticsViewModel(
            sessionRepository: sessionRepository
        ))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if viewModel.isLoading && viewModel.result == nil {
                    ProgressView("Loading Training History")
                        .frame(maxWidth: .infinity, minHeight: 140)
                } else if let error = viewModel.errorMessage {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(error).foregroundStyle(.secondary)
                        Button("Retry") { Task { await viewModel.load() } }
                            .buttonStyle(.bordered)
                    }
                } else if let result = viewModel.result {
                    if result.exercises.isEmpty {
                        Text("No identifiable completed strength sets yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        exerciseSection(result.exercises)
                    }
                    weeklySection(result.weeks)
                }
            }
            .padding(20)
        }
        .navigationTitle("Training Analytics")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name.NSSystemTimeZoneDidChange)) { _ in
            Task { await viewModel.load() }
        }
    }

    private func chosenExercise(_ exercises: [StrengthExerciseProgress]) -> StrengthExerciseProgress? {
        exercises.first(where: { $0.key == exerciseKey }) ?? exercises.first
    }

    private func exerciseSection(_ exercises: [StrengthExerciseProgress]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Exercise Progress").font(.title2.bold())
            Picker("Exercise", selection: Binding(
                get: { chosenExercise(exercises)?.key },
                set: { key in
                    exerciseKey = key
                    if let exercise = exercises.first(where: { $0.key == key }),
                       !exercise.points.contains(where: { $0.value(for: metric) != nil }) {
                        metric = .totalRepetitions
                    }
                }
            )) {
                ForEach(exercises) { exercise in
                    Text("\(exercise.name) · \(exercise.key.equipment.displayName)")
                        .tag(Optional(exercise.key))
                }
            }
            .pickerStyle(.menu)
            Picker("Metric", selection: $metric) {
                ForEach(StrengthProgressMetric.allCases, id: \.self) { kind in
                    Text(kind.title).tag(kind)
                }
            }
            .pickerStyle(.menu)

            if let exercise = chosenExercise(exercises) {
                exerciseMetrics(exercise)
            }
        }
    }

    private func exerciseMetrics(_ exercise: StrengthExerciseProgress) -> some View {
        let recent = Array(exercise.points.suffix(12))
        return VStack(alignment: .leading, spacing: 12) {
            Text(metric.title).font(.headline)
            if let latest = exercise.points.last {
                Text(metric.formatted(latest.value(for: metric)))
                    .font(.largeTitle.bold().monospacedDigit())
                Text("Latest workout · \(latest.date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption).foregroundStyle(.secondary)
                if metric == .loggedVolume {
                    Text("Recorded load and repetitions: \(latest.volumeSetCount) / \(latest.workingSets) sets")
                        .font(.caption).foregroundStyle(.secondary)
                }
                if let previous = exercise.points.dropLast().last,
                   let a = latest.value(for: metric), let b = previous.value(for: metric) {
                    let delta = a - b
                    HStack {
                        Text("Change from previous workout")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text((delta > 0 ? "+" : "") + metric.formatted(delta))
                            .monospacedDigit()
                    }
                    .font(.subheadline)
                }
            }

            if recent.contains(where: { $0.value(for: metric) != nil }) {
                Chart(recent) { point in
                    if let value = point.value(for: metric) {
                        LineMark(x: .value("Date", point.date),
                                 y: .value(metric.title, value))
                        PointMark(x: .value("Date", point.date),
                                  y: .value(metric.title, value))
                    }
                }
                .frame(height: 210)
                .chartYAxisLabel(metric.unit)
                .accessibilityLabel("\(metric.title) over recent workouts")
                Text("Last \(recent.count) workout sessions · recorded values only")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                Text("No recorded values for this metric in recent workouts.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }

            Divider()
            Text("Workout Bests").font(.headline)
            ForEach(StrengthProgressMetric.allCases, id: \.self) { kind in
                let record = exercise.bestPoint(for: kind)
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(kind.title).font(.subheadline)
                        if let record {
                            Text(record.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Text(kind.formatted(record?.value(for: kind)))
                        .font(.subheadline.monospacedDigit().weight(.semibold))
                }
            }
            Text("All-time recorded bests for this exercise and equipment. Volume uses logged external load × repetitions. Estimated 1RM uses recorded sets of 1–10 repetitions and is not a tested maximum.")
                .font(.caption).foregroundStyle(.secondary)

            if let records = viewModel.personalRecords.first(where: { $0.key == exercise.key }) {
                NavigationLink {
                    StrengthPersonalRecordsView(exerciseName: exercise.name, records: records,
                                                asOf: viewModel.recordsAsOf ?? Date())
                } label: {
                    Text("View Set Personal Records")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            } else {
                Text("No comparable set-level records for this exercise.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func chosenWeek(_ weeks: [StrengthMuscleWeek]) -> StrengthMuscleWeek? {
        weeks.first(where: { $0.startDate == weekStart }) ?? weeks.last
    }

    private func weeklySection(_ weeks: [StrengthMuscleWeek]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Muscle Sets").font(.title2.bold())
            if let week = chosenWeek(weeks) {
                Picker("Week", selection: Binding(
                    get: { chosenWeek(weeks)?.startDate },
                    set: { weekStart = $0 }
                )) {
                    ForEach(Array(weeks.reversed())) { item in
                        Text(item.startDate.formatted(date: .abbreviated, time: .omitted))
                            .tag(Optional(item.startDate))
                    }
                }
                .pickerStyle(.menu)

                HStack {
                    Text("Working sets")
                    Spacer()
                    Text("\(week.totalWorkingSets)").font(.title3.bold().monospacedDigit())
                }
                if week.unclassifiedWorkingSets > 0 {
                    HStack {
                        Text("Unclassified sets").foregroundStyle(.secondary)
                        Spacer()
                        Text("\(week.unclassifiedWorkingSets)").monospacedDigit()
                    }
                }

                let muscles = StrengthMuscle.allCases.filter {
                    week.primarySets[$0, default: 0] > 0 || week.secondarySets[$0, default: 0] > 0
                }
                if muscles.isEmpty {
                    Text("No classified muscle sets in this week.")
                        .font(.subheadline).foregroundStyle(.secondary)
                } else {
                    HStack {
                        Text("Muscle").frame(maxWidth: .infinity, alignment: .leading)
                        Text("Primary").frame(width: 68, alignment: .trailing)
                        Text("Secondary").frame(width: 78, alignment: .trailing)
                    }
                    .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    ForEach(muscles, id: \.self) { muscle in
                        HStack {
                            Text(muscle.analyticsName)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text("\(week.primarySets[muscle, default: 0])")
                                .frame(width: 68, alignment: .trailing)
                            Text("\(week.secondarySets[muscle, default: 0])")
                                .frame(width: 78, alignment: .trailing)
                        }
                        .font(.subheadline.monospacedDigit())
                        Divider()
                    }
                }
                Text("Warm-up sets are excluded. One set can target multiple muscle groups; counts are catalog classifications, not measured activation or a recommended weekly amount. The current calendar week may be incomplete.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

private extension StrengthProgressMetric {
    var title: String {
        switch self {
        case .maximumWeight: return "Maximum recorded load"
        case .totalRepetitions: return "Total repetitions"
        case .loggedVolume: return "Logged load volume"
        case .estimatedOneRepMax: return "Estimated 1RM"
        }
    }

    var unit: String {
        switch self {
        case .maximumWeight, .estimatedOneRepMax: return "kg"
        case .totalRepetitions: return "reps"
        case .loggedVolume: return "kg × reps"
        }
    }

    func formatted(_ value: Double?) -> String {
        guard let value else { return "—" }
        return value.formatted(.number.precision(.fractionLength(0...1))) + " " + unit
    }
}

private extension StrengthMuscle {
    var analyticsName: String {
        switch self {
        case .chest: return "Chest"
        case .lats: return "Lats"
        case .upperBack: return "Upper back"
        case .trapezius: return "Trapezius"
        case .anteriorDeltoids: return "Anterior deltoids"
        case .lateralDeltoids: return "Lateral deltoids"
        case .posteriorDeltoids: return "Posterior deltoids"
        case .rotatorCuff: return "Rotator cuff"
        case .biceps: return "Biceps"
        case .triceps: return "Triceps"
        case .forearms: return "Forearms"
        case .abdominals: return "Abdominals"
        case .obliques: return "Obliques"
        case .spinalErectors: return "Spinal erectors"
        case .glutes: return "Glutes"
        case .quadriceps: return "Quadriceps"
        case .hamstrings: return "Hamstrings"
        case .hipAbductors: return "Hip abductors"
        case .hipAdductors: return "Hip adductors"
        case .hipFlexors: return "Hip flexors"
        case .calves: return "Calves"
        case .tibialisAnterior: return "Tibialis anterior"
        }
    }
}
