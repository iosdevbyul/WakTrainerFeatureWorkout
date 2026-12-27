import Foundation
import SwiftUI
import WakTrainerCoreModels
import WakTrainerDomainWorkout

/// Read-only set-level record history. A first recorded set establishes a
/// baseline; only a later strictly higher comparable value is a new record.
@MainActor
struct StrengthPersonalRecordsView: View {
    let exerciseName: String
    let records: StrengthExercisePersonalRecords
    let asOf: Date

    @State private var selectedMetric: StrengthPersonalRecordMetric?
    @State private var range: PersonalRecordRange = .last90Days

    private var series: StrengthPersonalRecordSeries? {
        records.series.first(where: { $0.metric == selectedMetric }) ?? records.series.first
    }

    var body: some View {
        List {
            Section {
                Text(exerciseName).font(.headline)
                Text(records.key.equipment.displayName).foregroundStyle(.secondary)
                Picker("Record type", selection: Binding(
                    get: { series?.metric }, set: { selectedMetric = $0 }
                )) {
                    ForEach(records.series) { item in
                        Text(item.metric.recordTitle).tag(Optional(item.metric))
                    }
                }
                .pickerStyle(.menu)
                Picker("Period", selection: $range) {
                    ForEach(PersonalRecordRange.allCases, id: \.self) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.menu)
            }
            if let series {
                let period = series.period(since: range.since(asOf: asOf))
                if let best = series.best {
                    Section("All-Time Best") {
                        Text(series.metric.formatRecord(best.value))
                            .font(.largeTitle.weight(.bold).monospacedDigit())
                        evidence(best)
                    }
                }
                Section {
                    LabeledContent("New records", value: String(period.improvementCount))
                    if let baseline = period.baseline {
                        LabeledContent("Baseline", value: series.metric.formatRecord(baseline.value))
                        Text(baseline.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    LabeledContent("Record improvement", value: period.change.map {
                        "+" + series.metric.formatRecord($0)
                    } ?? "—")
                } header: {
                    Text("Period Progress")
                } footer: {
                    Text("Uses the last record before the period, or the first record in the period if no earlier evidence exists. A baseline alone is not an improvement.")
                }
                Section("Record History") {
                    if period.events.isEmpty {
                        Text("No record milestones in this period.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(Array(period.events.reversed())) { event in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(series.metric.formatRecord(event.value))
                                        .font(.headline.monospacedDigit())
                                    Spacer()
                                    Text(event.improvement.map { "+" + series.metric.formatRecord($0) } ?? "First record")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                }
                                evidence(event)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                Section {
                    Text("Only completed, recorded non-warm-up sets are compared. Load-specific records use the exact stored kilogram value. Equipment means the logged category, not a specific machine or setup. Estimated 1RM is derived from historical 1–10 rep sets, not a tested maximum.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            } else {
                Section {
                    Text("No comparable set records available.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Set Personal Records")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func evidence(_ event: StrengthPersonalRecordEvent) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            if let load = event.weightKilograms {
                Text("\(load.formatted(.number.precision(.fractionLength(0...6)))) kg × \(event.repetitions) reps")
                    .font(.subheadline)
            } else {
                Text("\(event.repetitions) recorded reps").font(.subheadline)
            }
            Text(event.date.formatted(date: .abbreviated, time: .shortened))
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

private enum PersonalRecordRange: CaseIterable, Hashable {
    case last30Days, last90Days, allTime

    var title: String {
        switch self {
        case .last30Days: return "Last 30 Days"
        case .last90Days: return "Last 90 Days"
        case .allTime: return "All Time"
        }
    }

    func since(asOf: Date) -> Date? {
        switch self {
        case .last30Days: return Calendar.current.date(byAdding: .day, value: -30, to: asOf)
        case .last90Days: return Calendar.current.date(byAdding: .day, value: -90, to: asOf)
        case .allTime: return nil
        }
    }
}

private extension StrengthPersonalRecordMetric {
    var recordTitle: String {
        switch self {
        case .heaviestLoad: return "Heaviest recorded set"
        case .estimatedOneRepMax: return "Estimated 1RM"
        case .mostBodyweightRepetitions: return "Most bodyweight reps"
        case .loadAtRepetitions(let reps): return "Heaviest load at \(reps) reps"
        case .repetitionsAtLoad(let kilograms):
            return "Most reps at \(kilograms.formatted(.number.precision(.fractionLength(0...6)))) kg"
        }
    }

    func formatRecord(_ value: Double) -> String {
        switch self {
        case .mostBodyweightRepetitions, .repetitionsAtLoad:
            return value.formatted(.number.precision(.fractionLength(0))) + " reps"
        case .heaviestLoad, .estimatedOneRepMax, .loadAtRepetitions:
            return value.formatted(.number.precision(.fractionLength(0...6))) + " kg"
        }
    }
}
