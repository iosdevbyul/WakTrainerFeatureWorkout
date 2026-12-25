import SwiftUI
import WakTrainerCoreModels
import WakTrainerDomainWorkout

/// Account-scoped library. Starts the existing workout flow with a value snapshot.
@MainActor
struct WorkoutRoutineFlowView: View {
    let repository: (any WorkoutRoutineRepository)?
    let sessionRepository: (any WorkoutSessionRepository)?
    let preferenceStore: any WorkoutLauncherPreferenceStore
    let weightUnit: WorkoutWeightUnit
    let maximumHeartRate: Double?
    let strengthLocationPolicy: StrengthWorkoutLocationPolicy
    let onCancel: () -> Void
    let onFinished: (WorkoutSession) -> Void
    let onWorkoutUpdate: ((WorkoutLiveSnapshot) -> Void)?

    @State private var routines: [WorkoutRoutine] = []
    @State private var creationSheet: RoutineLibrarySheet?
    @State private var selected: WorkoutRoutine?
    @State private var error: String?
    @State private var pendingDeletion: WorkoutRoutine?

    init(repository: (any WorkoutRoutineRepository)?,
         sessionRepository: (any WorkoutSessionRepository)?,
         preferenceStore: any WorkoutLauncherPreferenceStore,
         weightUnit: WorkoutWeightUnit, maximumHeartRate: Double?,
         strengthLocationPolicy: StrengthWorkoutLocationPolicy,
         onCancel: @escaping () -> Void, onFinished: @escaping (WorkoutSession) -> Void,
         onWorkoutUpdate: ((WorkoutLiveSnapshot) -> Void)?) {
        self.repository = repository
        self.sessionRepository = sessionRepository
        self.preferenceStore = preferenceStore
        self.weightUnit = weightUnit
        self.maximumHeartRate = maximumHeartRate
        self.strengthLocationPolicy = strengthLocationPolicy
        self.onCancel = onCancel
        self.onFinished = onFinished
        self.onWorkoutUpdate = onWorkoutUpdate
    }

    var body: some View {
        if let selected {
            WorkoutFeatureView(
                initialWorkout: WorkoutDefinition(id: "strength_training", name: "Strength Training",
                                                   category: .strength, type: .staticWorkout),
                initialRoutine: selected,
                sessionRepository: sessionRepository, preferenceStore: preferenceStore,
                maximumHeartRate: maximumHeartRate, weightUnit: weightUnit,
                strengthLocationPolicy: strengthLocationPolicy,
                onCancelled: { self.selected = nil },
                onFinished: onFinished, onWorkoutUpdate: onWorkoutUpdate
            )
        } else {
            NavigationStack {
                List {
                    if routines.isEmpty {
                        ContentUnavailableView("No Routines", systemImage: "list.bullet",
                                               description: Text("Create a routine to plan your sets."))
                    }
                    ForEach(routines) { routine in
                        Section {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(routine.name).font(.headline)
                                if !routine.notes.isEmpty { Text(routine.notes).foregroundStyle(.secondary) }
                                Text("\(routine.exercises.count) exercises · \(routine.exercises.reduce(0) { $0 + $1.sets.count }) sets")
                                    .font(.caption).foregroundStyle(.secondary)
                                ForEach(routine.exercises) { exercise in
                                    Text("\(exercise.name) · \(exercise.sets.count) sets")
                                        .font(.subheadline)
                                }
                            }
                            Button("Start Routine") {
                                do { try routine.validate(); selected = routine }
                                catch { self.error = error.localizedDescription }
                            }
                            .disabled(sessionRepository == nil)
                            Button("View History") { creationSheet = .routineHistory(routine) }
                                .disabled(sessionRepository == nil)
                            Menu("Manage") {
                                Button("Edit") { creationSheet = .editor(routine) }
                                Button("Duplicate") { duplicate(routine) }
                                Button("Delete", role: .destructive) { pendingDeletion = routine }
                            }
                        }
                    }
                }
                .navigationTitle("Workout Routines")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close", action: onCancel)
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Menu("New") {
                            Button("Blank Routine") {
                                creationSheet = .editor(WorkoutRoutine(name: ""))
                            }
                            Button("From Previous Workout") {
                                creationSheet = .history
                            }
                            .disabled(sessionRepository == nil)
                        }
                        .disabled(repository == nil)
                    }
                }
                .task { reload() }
                .sheet(item: $creationSheet) { sheet in
                    switch sheet {
                    case .editor(let draft):
                        WorkoutRoutineEditorView(routine: draft, weightUnit: weightUnit,
                                                 sessionRepository: sessionRepository, onSave: saveRoutine)
                    case .routineHistory(let routine):
                        if let sessionRepository {
                            RoutineHistoryView(routine: routine, sessionRepository: sessionRepository, weightUnit: weightUnit)
                        }
                    case .history:
                        WorkoutRoutineHistoryPicker(sessionRepository: sessionRepository,
                                                    weightUnit: weightUnit,
                                                    onSave: saveRoutine)
                    }
                }
                .confirmationDialog("Delete routine?", isPresented: Binding(
                    get: { pendingDeletion != nil },
                    set: { if !$0 { pendingDeletion = nil } }
                )) {
                    Button("Delete", role: .destructive) {
                        if let routine = pendingDeletion { delete(routine) }
                        pendingDeletion = nil
                    }
                } message: { Text("Completed workouts will not be deleted.") }
                .alert("Routine Storage", isPresented: Binding(
                    get: { error != nil }, set: { if !$0 { error = nil } }
                )) {
                    Button("OK", role: .cancel) { error = nil }
                } message: { Text(error ?? "") }
            }
        }
    }

    private func saveRoutine(_ revised: WorkoutRoutine) throws {
        guard let repository else { throw RoutineLibraryError.unavailable }
        try repository.saveRoutine(revised)
        reload()
    }

    private func reload() {
        do {
            guard let repository else { throw RoutineLibraryError.unavailable }
            routines = try repository.fetchRoutines()
        } catch { self.error = error.localizedDescription }
    }

    private func duplicate(_ routine: WorkoutRoutine) {
        do {
            guard let repository else { throw RoutineLibraryError.unavailable }
            try repository.saveRoutine(routine.duplicated(name: routine.name + " Copy"))
            reload()
        } catch { self.error = error.localizedDescription }
    }

    private func delete(_ routine: WorkoutRoutine) {
        do {
            guard let repository else { throw RoutineLibraryError.unavailable }
            try repository.deleteRoutine(id: routine.id)
            reload()
        } catch { self.error = error.localizedDescription }
    }
}

private enum RoutineLibrarySheet: Identifiable {
    case editor(WorkoutRoutine)
    case routineHistory(WorkoutRoutine)
    case history

    var id: String {
        switch self {
        case .editor(let routine): return "editor-" + routine.id.uuidString
        case .routineHistory(let routine): return "history-" + routine.id.uuidString
        case .history: return "history"
        }
    }
}

private struct RoutineHistoryCandidate: Identifiable {
    let session: WorkoutSession
    let routine: WorkoutRoutine
    var id: UUID { session.id }
}

/// Uses only the account-scoped completed history provided by the launcher.
/// A candidate opens the existing editor; no routine is saved until Save.
@MainActor
private struct WorkoutRoutineHistoryPicker: View {
    @Environment(\.dismiss) private var dismiss
    let sessionRepository: (any WorkoutSessionRepository)?
    let weightUnit: WorkoutWeightUnit
    let onSave: (WorkoutRoutine) throws -> Void
    @State private var candidates: [RoutineHistoryCandidate] = []
    @State private var draft: WorkoutRoutine?
    @State private var isLoading = true
    @State private var error: String?

    var body: some View {
        if let draft {
            WorkoutRoutineEditorView(routine: draft, weightUnit: weightUnit,
                                     sessionRepository: sessionRepository, onSave: onSave)
        } else {
            NavigationStack {
                List {
                    if isLoading {
                        ProgressView("Loading Workouts")
                    } else if let error {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(error).foregroundStyle(.secondary)
                            Button("Retry") { Task { await load() } }
                        }
                    } else if candidates.isEmpty {
                        Text("Record a strength workout with completed sets first.")
                            .foregroundStyle(.secondary)
                    } else {
                        Section {
                            ForEach(candidates) { candidate in
                                Button {
                                    draft = candidate.routine
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(candidate.session.workout.name)
                                            .font(.headline)
                                        Text((candidate.session.timing.endDate ?? candidate.session.timing.startDate)
                                            .formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption).foregroundStyle(.secondary)
                                        Text("\(candidate.routine.exercises.count) exercises · \(candidate.routine.exercises.reduce(0) { $0 + $1.sets.count }) sets")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        } footer: {
                            Text("Review the copied sets and targets before saving. Only usable completed sets are copied; recorded effort is not turned into a target.")
                        }
                    }
                }
                .navigationTitle("Previous Workouts")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
                .task { await load() }
            }
        }
    }

    private func load() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            guard let sessionRepository else { throw RoutineLibraryError.unavailable }
            let history = try await sessionRepository.fetchSessions()
            guard !Task.isCancelled else { return }
            let ordered = history.sorted {
                let lhs = $0.session.timing.endDate ?? .distantPast
                let rhs = $1.session.timing.endDate ?? .distantPast
                if lhs == rhs { return $0.session.id.uuidString < $1.session.id.uuidString }
                return lhs > rhs
            }
            var items: [RoutineHistoryCandidate] = []
            for stored in ordered {
                if let routine = RoutineDraftFromHistory.make(from: stored) {
                    items.append(RoutineHistoryCandidate(session: stored.session, routine: routine))
                    if items.count == 50 { break }
                }
            }
            candidates = items
        } catch {
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }
}

private enum RoutineLibraryError: LocalizedError {
    case unavailable
    var errorDescription: String? { "Routine storage is unavailable." }
}

@MainActor
private struct WorkoutRoutineEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: WorkoutRoutine
    @State private var choosingExercise = false
    @State private var reviewingProgression = false
    @State private var error: String?
    let weightUnit: WorkoutWeightUnit
    let sessionRepository: (any WorkoutSessionRepository)?
    let onSave: (WorkoutRoutine) throws -> Void

    init(routine: WorkoutRoutine, weightUnit: WorkoutWeightUnit,
         sessionRepository: (any WorkoutSessionRepository)? = nil,
         onSave: @escaping (WorkoutRoutine) throws -> Void) {
        _draft = State(initialValue: routine)
        self.weightUnit = weightUnit
        self.sessionRepository = sessionRepository
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Routine") {
                    TextField("Name", text: $draft.name)
                    TextField("Notes", text: $draft.notes, axis: .vertical)
                }
                ForEach($draft.exercises) { $exercise in
                    Section {
                        HStack {
                            Text(exercise.equipment.displayName).foregroundStyle(.secondary)
                            Spacer()
                            Button { move(exercise.id, by: -1) } label: {
                                Image(systemName: "chevron.up")
                            }.buttonStyle(.borderless).accessibilityLabel("Move exercise up")
                            Button { move(exercise.id, by: 1) } label: {
                                Image(systemName: "chevron.down")
                            }.buttonStyle(.borderless).accessibilityLabel("Move exercise down")
                        }
                        ForEach($exercise.sets) { $set in
                            RoutineSetEditor(set: $set, equipment: exercise.equipment, weightUnit: weightUnit)
                        }
                        .onDelete { exercise.sets.remove(atOffsets: $0) }
                        Button("Add Set") { exercise.sets.append(RoutineSet()) }
                        Button("Remove Exercise", role: .destructive) {
                            draft.exercises.removeAll { $0.id == exercise.id }
                        }
                    } header: { Text(exercise.name) }
                }
                Button("Add Exercise") { choosingExercise = true }
                if sessionRepository != nil {
                    Section {
                        Button("Review Next Targets") { reviewingProgression = true }
                            .disabled((try? draft.validate()) == nil || !draft.exercises.contains(where: { exercise in
                                exercise.sets.contains { $0.kind == .working }
                            }))
                    } footer: {
                        Text("Compare recent matching workouts before changing planned targets.")
                    }
                }
            }
            .navigationTitle("Edit Routine")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .sheet(isPresented: $choosingExercise) {
                StrengthExerciseSelectionView(
                    fetchExercisesUseCase: FetchStrengthExercisesUseCase(
                        repository: LocalStrengthExerciseCatalogRepository()),
                    onCancel: { choosingExercise = false },
                    onSelected: { exercise, equipment in
                        choosingExercise = false
                        guard !draft.exercises.contains(where: {
                            $0.matches(exerciseID: exercise.id, equipment: equipment)
                        }) else {
                            error = WorkoutRoutineValidationError.duplicateExercise.localizedDescription
                            return
                        }
                        draft.exercises.append(RoutineExercise(exerciseID: exercise.id,
                            name: exercise.name, equipment: equipment, sets: [RoutineSet()]))
                    }
                )
            }
            .sheet(isPresented: $reviewingProgression) {
                if let sessionRepository {
                    RoutineProgressionReviewView(routine: draft, sessionRepository: sessionRepository,
                                                 weightUnit: weightUnit, onApply: { draft = $0 })
                }
            }
            .alert("Check Routine", isPresented: Binding(
                get: { error != nil }, set: { if !$0 { error = nil } }
            )) { Button("OK", role: .cancel) { error = nil } }
            message: { Text(error ?? "") }
        }
    }

    private func move(_ id: UUID, by offset: Int) {
        guard let index = draft.exercises.firstIndex(where: { $0.id == id }),
              draft.exercises.indices.contains(index + offset) else { return }
        draft.exercises.swapAt(index, index + offset)
    }

    private func save() {
        var revised = draft
        revised.name = revised.name.trimmingCharacters(in: .whitespacesAndNewlines)
        revised.updatedAt = Date()
        do {
            try revised.validate()
            try onSave(revised)
            dismiss()
        } catch { self.error = error.localizedDescription }
    }
}

private struct RoutineSetEditor: View {
    @Binding var set: RoutineSet
    let equipment: StrengthEquipment
    let weightUnit: WorkoutWeightUnit

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Set type", selection: $set.kind) {
                ForEach(RoutineSetKind.allCases, id: \.self) { kind in
                    Text(kind.displayName).tag(kind)
                }
            }
            HStack {
                Text("Repetitions")
                Spacer()
                TextField("Reps", value: $set.repetitions, format: .number)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
            }
            if equipment.requiresWeightInput {
                HStack {
                    Text("Target weight (\(weightUnit.rawValue))")
                    Spacer()
                    TextField("Optional", value: Binding<Double?>(
                        get: { set.weightKilograms.map { weightUnit.fromKilograms($0) } },
                        set: { set.weightKilograms = $0.map { weightUnit.toKilograms($0) } }
                    ), format: .number)
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
            }
            RoutineEffortPicker(title: "Target effort", effort: $set.effort)
            Stepper("Rest: \(set.restSeconds) s", value: $set.restSeconds, in: 0...3600, step: 15)
        }
        .padding(.vertical, 6)
    }
}

extension RoutineSetKind {
    var displayName: String {
        switch self {
        case .warmup: return "Warm-up"
        case .working: return "Working"
        case .dropSet: return "Drop set"
        case .failure: return "Failure"
        }
    }
}

/// Explicit optional input: a planned target is never copied to actual effort.
struct RoutineEffortPicker: View {
    let title: String
    @Binding var effort: StrengthSetEffort?

    private var options: [String] {
        var values: [String] = ["None"]
        for step in 2...20 {
            values.append("RPE " + String(Double(step) / 2.0))
        }
        for repetitions in 0...20 {
            values.append("RIR " + String(repetitions))
        }
        let current = selected
        return values.contains(current) ? values : values + [current]
    }

    private var selected: String {
        if let rpe = effort?.rpe { return "RPE " + String(rpe) }
        if let rir = effort?.rir { return "RIR " + String(rir) }
        return "None"
    }

    var body: some View {
        Picker(title, selection: Binding(
            get: { selected },
            set: { value in
                if value.hasPrefix("RPE "), let rpe = Double(value.dropFirst(4)) {
                    effort = StrengthSetEffort(rpe: rpe)
                } else if value.hasPrefix("RIR "), let rir = Int(value.dropFirst(4)) {
                    effort = StrengthSetEffort(rir: rir)
                } else { effort = nil }
            }
        )) {
            ForEach(options, id: \.self) { value in Text(value).tag(value) }
        }
    }
}
