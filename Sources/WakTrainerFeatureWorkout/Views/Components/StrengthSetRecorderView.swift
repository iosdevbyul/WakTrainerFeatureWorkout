import WakTrainerCoreModels
import WakTrainerDomainWorkout
import SwiftUI
import UIKit

struct StrengthSetRecorderView: View {

    @ObservedObject var viewModel:
        WorkoutSessionViewModel
    let weightUnit: WorkoutWeightUnit

    @State private var weightText = ""
    @State private var repetitionsText = ""
    @State private var isWarmup = false
    @State private var effort: StrengthSetEffort?
    @State private var editingSet: StrengthSetRecord?
    @AppStorage("WakTrainer.strength.trackRest") private var trackRest = false
    @FocusState private var focusedInput: SetInput?

    private enum SetInput: Hashable {
        case weight
        case reps
    }

    var body: some View {
        VStack(
            alignment: .leading,
            spacing: 12
        ) {
            header
                .contentShape(Rectangle())
                .onTapGesture { focusedInput = nil }

            if let previous = viewModel.previousStrengthExercise {
                previousWorkout(previous)
            }

            if !viewModel.strengthSets
                .isEmpty {
                completedSets
            }

            if viewModel.isResting {
                restPanel
            } else {
                setInput
            }
        }
        .padding(16)
        .background {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { focusedInput = nil }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(
            .regularMaterial
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16
            )
        )
        .onChange(of: viewModel.strengthSets.count) {
            fillPreviousSet()
        }
        .onAppear { fillPreviousSet() }
        .task(id: exerciseKey) { await viewModel.loadPreviousStrengthExercise() }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focusedInput = nil }
            }
        }
        .sheet(item: $editingSet) { set in
            StrengthSetEditSheet(set: set, weightUnit: weightUnit,
                                 requiresWeight: requiresWeightInput) { weight, reps, warmup, effort in
                viewModel.updateStrengthSet(id: set.id, weightKilograms: weight,
                                            repetitions: reps, isWarmup: warmup, effort: effort)
            } onDelete: {
                viewModel.deleteStrengthSet(id: set.id)
            }
        }
        .onChange(of: exerciseKey) {
            effort = nil
            fillPreviousSet()
        }
    }

    private var exerciseKey: String {
        (viewModel.activeStrengthExercise?.id ?? "") + "|" +
            (viewModel.activeStrengthEquipment?.rawValue ?? "")
    }

    private func previousWorkout(_ previous: PreviousStrengthExercise) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Previous Workout · \(previous.date.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption.weight(.semibold))
            ForEach(previous.sets) { set in
                HStack {
                    Text("Set \(set.setNumber): \(setDescription(set))")
                    Spacer()
                    if let rpe = set.effort?.rpe { Text("RPE \(rpe, specifier: "%.1f")") }
                    if let rir = set.effort?.rir { Text("RIR \(rir)") }
                }.font(.caption)
            }
        }
        .foregroundStyle(.secondary)
    }

    private var header:
        some View {
        HStack {
            VStack(
                alignment: .leading,
                spacing: 2
            ) {
                Text(
                    viewModel
                        .activeStrengthExercise?
                        .name
                    ?? "Exercise"
                )
                .font(.headline)

                if let equipment =
                        viewModel
                            .activeStrengthEquipment {
                    Text(
                        equipment
                            .displayName
                    )
                    .font(.caption)
                    .foregroundStyle(
                        .secondary
                    )
                }
            }

            Spacer()

            Text(
                "Set \(viewModel.nextStrengthSetNumber)"
            )
            .font(.subheadline)
            .foregroundStyle(
                .secondary
            )
        }
    }

    private var completedSets:
        some View {
        ScrollView(
            .horizontal,
            showsIndicators: false
        ) {
            HStack(spacing: 8) {
                ForEach(
                    viewModel
                        .strengthSets
                ) { set in
                    VStack(spacing: 2) {
                        Text(
                            "Set \(set.setNumber)"
                        )
                        .font(.caption)
                        .foregroundStyle(
                            .secondary
                        )

                        Text(
                            setDescription(
                                set
                            )
                        )
                        .font(
                            .subheadline
                        )
                        .fontWeight(
                            .semibold
                        )
                    }
                    .padding(
                        .horizontal,
                        10
                    )
                    .padding(
                        .vertical,
                        8
                    )
                    .background(
                        .thinMaterial
                    )
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 10
                        )
                    )
                    .onTapGesture { editingSet = set }
                    .accessibilityAddTraits(.isButton)
                }
            }
        }
    }

    private var setInput:
        some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                if requiresWeightInput {
                    inputField(
                        title: "Weight",
                        text:
                            $weightText,
                        unit: weightUnit.rawValue,
                        keyboardType:
                            .decimalPad,
                        focus: .weight
                    )
                }

                inputField(
                    title: "Reps",
                    text:
                        $repetitionsText,
                    unit: "reps",
                    keyboardType:
                        .numberPad,
                    focus: .reps
                )
            }

            if let target = viewModel.nextRoutineSet {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Planned: \(target.kind.displayName) · \(target.repetitions) reps · \(target.restSeconds)s rest")
                    if let rpe = target.effort?.rpe { Text("Target RPE \(rpe, specifier: "%.1f")") }
                    if let rir = target.effort?.rir { Text("Target RIR \(rir)") }
                }
                .font(.caption).foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Toggle("Track Rest Between Sets", isOn: $trackRest)
                    .font(.subheadline)
            }
            RoutineEffortPicker(title: "Actual effort", effort: $effort)

            Toggle(
                "Warm-up Set",
                isOn: $isWarmup
            )
            .font(.subheadline)

            Button {
                completeSet()
            } label: {
                Text("Complete Set")
                    .font(.headline)
                    .frame(
                        maxWidth:
                            .infinity
                    )
                    .padding(
                        .vertical,
                        10
                    )
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .foregroundStyle(.black)
            .opacity(canCompleteSet ? 1 : 0.55)
            .disabled(!canCompleteSet)
        }
    }

    private var restPanel:
        some View {
        VStack(spacing: 10) {
            HStack {
                Text("Rest")
                    .font(
                        .subheadline
                    )
                    .foregroundStyle(
                        .secondary
                    )

                Spacer()

                Text(
                    formattedRestTime
                )
                .font(
                    .title3
                        .monospacedDigit()
                )
                .fontWeight(
                    .semibold
                )
            }

            if let target = viewModel.routineRestTargetSeconds {
                Text(viewModel.restElapsedTime >= Double(target) ? "Rest target reached" :
                     "\(max(0, target - Int(viewModel.restElapsedTime)))s remaining")
                    .font(.subheadline.monospacedDigit())
                HStack {
                    Button("−15s") { viewModel.adjustRoutineRest(by: -15) }
                    Button(viewModel.isRestTimerPaused ? "Resume Rest" : "Pause Rest") {
                        viewModel.toggleRestTimerPause()
                    }.disabled(viewModel.timerState != .running)
                    Button("+15s") { viewModel.adjustRoutineRest(by: 15) }
                }.buttonStyle(.bordered)
            }
            Button {
                viewModel
                    .finishRestAndStartNextSet()
            } label: {
                Text(
                    "Start Next Set"
                )
                .font(.headline)
                .frame(
                    maxWidth:
                        .infinity
                )
                .padding(
                    .vertical,
                    10
                )
            }
            .buttonStyle(
                .borderedProminent
            )
        }
    }

    private func inputField(
        title: String,
        text: Binding<String>,
        unit: String,
        keyboardType: UIKeyboardType,
        focus: SetInput
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                TextField("0", text: text)
                    .keyboardType(keyboardType)
                    .focused($focusedInput, equals: focus)
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .minimumScaleFactor(0.8)
                Text(unit)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 60)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
        .frame(maxWidth: .infinity)
    }

    private var requiresWeightInput:
        Bool {
        viewModel
            .activeStrengthEquipment?
            .requiresWeightInput
        ?? false
    }

    private var canCompleteSet:
        Bool {
        guard viewModel.timerState
                == .running,
              let repetitions =
                Int(
                    repetitionsText
                ),
              repetitions > 0 else {
            return false
        }

        if requiresWeightInput {
            guard let weight =
                    parsedWeight,
                  weight.isFinite, weight > 0 else {
                return false
            }
        }

        return true
    }

    private var parsedWeight:
        Double? {
        let normalized =
            weightText
                .replacingOccurrences(
                    of: ",",
                    with: "."
                )

        return Double(
            normalized
        )
    }

    private func completeSet() {
        guard let repetitions =
                Int(
                    repetitionsText
                ) else {
            return
        }

        let didRecord =
            viewModel
                .recordStrengthSet(
                    weightKilograms:
                        requiresWeightInput
                        ? parsedWeight.map { weightUnit.toKilograms($0) }
                        : nil,
                    repetitions:
                        repetitions,
                    isWarmup:
                        isWarmup,
                    startRest: viewModel.nextRoutineSet.map { $0.restSeconds > 0 } ?? trackRest,
                    effort: effort
                )

        guard didRecord else {
            return
        }

        focusedInput = nil
        effort = nil
        fillPreviousSet()
    }

    private func fillPreviousSet() {
        if let target = viewModel.nextRoutineSet {
            weightText = target.weightKilograms.map { String(format: "%.1f", weightUnit.fromKilograms($0)) } ?? ""
            repetitionsText = String(target.repetitions)
            isWarmup = target.kind == .warmup
            return
        }
        guard let previous = viewModel.strengthSets.last else {
            weightText = ""
            repetitionsText = ""
            isWarmup = false
            return
        }
        if let kilograms = previous.weightKilograms {
            weightText = String(format: "%.1f", weightUnit.fromKilograms(kilograms))
        } else {
            weightText = ""
        }
        repetitionsText = previous.repetitions.map(String.init) ?? ""
        isWarmup = previous.isWarmup
    }

    private var formattedRestTime:
        String {
        let totalSeconds =
            Int(
                viewModel
                    .restElapsedTime
            )

        let minutes =
            totalSeconds / 60
        let seconds =
            totalSeconds % 60

        return String(
            format: "%02d:%02d",
            minutes,
            seconds
        )
    }

    private func setDescription(
        _ set:
            WakTrainerCoreModels
                .StrengthSetRecord
    ) -> String {
        let repetitions =
            set.repetitions ?? 0

        guard let weight =
                set.weightKilograms else {
            return "\(repetitions) reps"
        }

        return String(
            format:
                "%.1f%@ × %d",
            weightUnit.fromKilograms(weight),
            weightUnit.rawValue,
            repetitions
        )
    }
}

private struct StrengthSetEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    let set: StrengthSetRecord
    let weightUnit: WorkoutWeightUnit
    let requiresWeight: Bool
    let onSave: (Double?, Int, Bool, StrengthSetEffort?) -> Bool
    let onDelete: () -> Bool
    @State private var showDeleteConfirmation = false

    @State private var weight: String
    @State private var reps: String
    @State private var warmup: Bool
    @State private var effort: StrengthSetEffort?

    init(set: StrengthSetRecord, weightUnit: WorkoutWeightUnit,
         requiresWeight: Bool, onSave: @escaping (Double?, Int, Bool, StrengthSetEffort?) -> Bool,
         onDelete: @escaping () -> Bool) {
        self.set = set
        self.weightUnit = weightUnit
        self.requiresWeight = requiresWeight
        self.onSave = onSave
        self.onDelete = onDelete
        _weight = State(initialValue: set.weightKilograms.map {
            String(format: "%.1f", weightUnit.fromKilograms($0))
        } ?? "")
        _reps = State(initialValue: set.repetitions.map(String.init) ?? "")
        _warmup = State(initialValue: set.isWarmup)
        _effort = State(initialValue: set.effort)
    }

    var body: some View {
        NavigationStack {
            Form {
                if requiresWeight {
                    TextField("Weight (\(weightUnit.rawValue))", text: $weight)
                        .keyboardType(.decimalPad)
                }
                TextField("Repetitions", text: $reps).keyboardType(.numberPad)
                Toggle("Warm-up Set", isOn: $warmup)
                RoutineEffortPicker(title: "Actual effort", effort: $effort)
                Section {
                    Button("Delete Set", role: .destructive) {
                        showDeleteConfirmation = true
                    }
                }
            }
            .navigationTitle("Edit Set \(set.setNumber)")
            .confirmationDialog("Delete this set?", isPresented: $showDeleteConfirmation) {
                Button("Delete Set", role: .destructive) {
                    if onDelete() { dismiss() }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes the set from your workout record.")
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let count = Int(reps),
                           onSave(parsedWeight, count, warmup, effort) {
                            dismiss()
                        }
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private var parsedWeight: Double? {
        guard let value = Double(weight.replacingOccurrences(of: ",", with: ".")) else {
            return nil
        }
        return weightUnit.toKilograms(value)
    }

    private var isValid: Bool {
        guard let count = Int(reps), count > 0 else { return false }
        guard requiresWeight else { return true }
        guard let value = parsedWeight else { return false }
        return value > 0 && value.isFinite
    }
}
