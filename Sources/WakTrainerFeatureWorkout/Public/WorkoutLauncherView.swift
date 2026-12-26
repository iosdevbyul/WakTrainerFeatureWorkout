import SwiftUI
import WakTrainerCoreModels
import WakTrainerDomainWorkout
import WakTrainerServiceWorkoutStorage

@MainActor
public struct WorkoutLauncherView: View {

    @StateObject private var viewModel:
        WorkoutLauncherViewModel


    private let strengthLocationPolicy: StrengthWorkoutLocationPolicy
    private let weightUnit: WorkoutWeightUnit
    private let maximumHeartRate: Double?
    private let sessionRepository:
        (any WorkoutSessionRepository)?
    private let preferenceStore:
        any WorkoutLauncherPreferenceStore
    private let routineRepository: (any WorkoutRoutineRepository)?
    private let resumeRequestID: UUID?
    private let onFinished:
        (WorkoutSession) -> Void
    private let onWorkoutUpdate: ((WorkoutLiveSnapshot) -> Void)?

    public init(
        maximumHeartRate: Double? = nil,
        weightUnit: WorkoutWeightUnit = .kg,
        strengthLocationPolicy: StrengthWorkoutLocationPolicy = .singleLocation,
        ownerUserID: UUID? = nil,
        resumeRequestID: UUID? = nil,
        onFinished:
            @escaping (WorkoutSession) -> Void,
        onWorkoutUpdate: ((WorkoutLiveSnapshot) -> Void)? = nil
    ) {
        let catalogRepository =
            LocalWorkoutCatalogRepository()
        let useCase =
            FetchWorkoutsUseCase(
                repository:
                    catalogRepository
            )
        let sessionRepository =
            try?
            SwiftDataWorkoutSessionRepository(ownerUserID: ownerUserID)
        let preferenceStore =
            UserDefaultsWorkoutLauncherPreferenceStore()

        self.resumeRequestID = resumeRequestID
        self.maximumHeartRate =
            maximumHeartRate
        self.weightUnit = weightUnit
        self.strengthLocationPolicy = strengthLocationPolicy
        self.sessionRepository =
            sessionRepository
        self.preferenceStore =
            preferenceStore
        self.routineRepository = try? FileWorkoutRoutineRepository(ownerUserID: ownerUserID)
        self.onFinished =
            onFinished
        self.onWorkoutUpdate = onWorkoutUpdate

        _viewModel = StateObject(
            wrappedValue:
                WorkoutLauncherViewModel(
                    fetchWorkoutsUseCase:
                        useCase,
                    sessionRepository:
                        sessionRepository,
                    preferenceStore:
                        preferenceStore
                )
        )
    }

    public var body: some View {
        VStack(spacing: 12) {
            if viewModel.isExpanded {
                launcherMenu
                    .transition(
                        .move(
                            edge: .bottom
                        )
                        .combined(
                            with: .opacity
                        )
                    )
            }

            orbButton
        }
        .animation(
            .spring(
                response: 0.3,
                dampingFraction: 0.8
            ),
            value:
                viewModel.isExpanded
        )
        .task {
            // Automatically reopen any saved incomplete workout. The former
            // Resume/Delete UI is retained below but intentionally hidden.
            await viewModel.loadRecoverableWorkout(openDirectly: true)
            await viewModel.loadWorkouts()
        }
        .onChange(of: resumeRequestID) { _, newValue in
            guard newValue != nil else { return }
            viewModel.isRecoveryPromptPresented = false
            Task {
                await viewModel.loadRecoverableWorkout(openDirectly: true)
            }
        }
        .fullScreenCover(
            item:
                $viewModel.destination,
            onDismiss: {
                Task {
                    await viewModel
                        .loadWorkouts()
                }
            }
        ) { destination in
            workoutFlow(
                for: destination
            )
        }
        .confirmationDialog(
            "Resume Workout",
            // Keep existing recovery actions available in source for future use,
            // but do not present the legacy recovery confirmation.
            isPresented: .constant(false),
            titleVisibility: .visible
        ) {
            Button("Resume") {
                viewModel
                    .openRecoverableWorkout()
            }

            Button(
                "Delete Saved Workout",
                role: .destructive
            ) {
                // Only end the Live Activity once the saved workout
                // was actually deleted. A failed deletion leaves it intact.
                if let stored = viewModel.recoverableSession {
                    Task {
                        let deleted = await viewModel
                            .discardRecoverableWorkout()
                        guard deleted else { return }
                        onWorkoutUpdate?(
                            WorkoutLiveSnapshot(
                                kind: stored.session.workout.category == "strength" ? .strength : .cardio,
                                phase: .finished,
                                workoutName: stored.session.workout.name,
                                elapsedSeconds: stored.session.timing.activeDuration,
                                heartRateBPM: 0,
                                activeCalories: 0,
                                distanceMeters: 0,
                                steps: 0,
                                currentExerciseName: nil,
                                completedSets: 0
                            )
                        )
                    }
                }
            }

            Button(
                "Later",
                role: .cancel
            ) {
                viewModel
                    .dismissRecoveryPrompt()
            }
        } message: {
            if let stored =
                    viewModel
                        .recoverableSession {
                Text(
                    stored.session
                        .workout.name
                    + " · "
                    + formatDuration(
                        stored.session
                            .timing
                            .activeDuration
                    )
                )
            }
        }
        .alert(
            "Unable to Start Workout",
            isPresented: Binding(
                get: {
                    viewModel
                        .errorMessage != nil
                },
                set: { isPresented in
                    if !isPresented {
                        viewModel
                            .errorMessage = nil
                    }
                }
            )
        ) {
            Button(
                "OK",
                role: .cancel
            ) {
                viewModel
                    .errorMessage = nil
            }
        } message: {
            Text(
                viewModel.errorMessage
                ?? ""
            )
        }
    }
}

private extension WorkoutLauncherView {

    var launcherMenu: some View {
        VStack(
            alignment: .leading,
            spacing: 12
        ) {
            if let stored =
                    viewModel
                        .recoverableSession {
                recoveryButton(
                    stored
                )
            }

            HStack {
                Text("Quick Start")
                    .font(.headline)

                Spacer()

                if viewModel
                    .isLoadingWorkouts {
                    ProgressView()
                        .controlSize(
                            .small
                        )
                }
            }

            if !viewModel
                .quickStartItems
                .isEmpty {
                LazyVGrid(
                    columns: [
                        GridItem(
                            .flexible(),
                            spacing: 10
                        ),
                        GridItem(
                            .flexible(),
                            spacing: 10
                        )
                    ],
                    spacing: 10
                ) {
                    ForEach(
                        viewModel
                            .quickStartItems
                    ) { item in
                        quickButton(
                            item: item
                        )
                    }
                }
            } else if !viewModel
                .isLoadingWorkouts {
                Text(
                    "No quick workouts available."
                )
                .font(.footnote)
                .foregroundStyle(
                    .secondary
                )
            }

            Button {
                viewModel.openRoutines()
            } label: {
                Text("Workout Routines")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.bordered)

            Button {
                viewModel.openCatalog()
            } label: {
                Label(
                    "Browse All Workouts",
                    systemImage:
                        "square.grid.2x2"
                )
                .font(.headline)
                .frame(
                    maxWidth: .infinity
                )
                .padding(
                    .vertical,
                    12
                )
            }
            .buttonStyle(
                .borderedProminent
            )
            .buttonBorderShape(
                .capsule
            )
        }
        .padding(14)
        .frame(maxWidth: 360)
        .background(
            .regularMaterial,
            in: RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
        )
    }

    func recoveryButton(
        _ stored:
            StoredWorkoutSession
    ) -> some View {
        Button {
            viewModel
                .openRecoverableWorkout()
        } label: {
            HStack {
                Image(
                    systemName:
                        "arrow.clockwise.circle.fill"
                )

                VStack(
                    alignment: .leading,
                    spacing: 2
                ) {
                    Text(
                        "Resume Workout"
                    )
                    .fontWeight(
                        .semibold
                    )

                    Text(
                        stored.session
                            .workout.name
                        + " · "
                        + formatDuration(
                            stored.session
                                .timing
                                .activeDuration
                        )
                    )
                    .font(.caption)
                    .foregroundStyle(
                        .secondary
                    )
                }

                Spacer()
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(
                .vertical,
                8
            )
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(
            .roundedRectangle(
                radius: 16
            )
        )
    }

    var orbButton: some View {
        Button {
            viewModel.toggleLauncher()
        } label: {
            ZStack {
                Circle()
                    .fill(
                        viewModel
                            .isExpanded
                            ? Color
                                .secondary
                                .opacity(
                                    0.18
                                )
                            : Color
                                .accentColor
                    )
                    .frame(
                        width: 64,
                        height: 64
                    )

                if viewModel
                    .isExpanded {
                    Image(
                        systemName:
                            "xmark"
                    )
                    .font(
                        .system(
                            size: 22,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(
                        .primary
                    )
                } else {
                    Text("W")
                        .font(
                            .system(
                                size: 24,
                                weight: .black,
                                design:
                                    .rounded
                            )
                        )
                        .foregroundStyle(
                            .white
                        )
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            viewModel.isExpanded
                ? "Close workout menu"
                : "Start workout"
        )
    }

    func quickButton(
        item: WorkoutQuickStartItem
    ) -> some View {
        Button {
            viewModel.openWorkout(
                item.workout
            )
        } label: {
            VStack(spacing: 6) {
                Image(
                    systemName:
                        item.workout
                            .launcherSystemImage
                )
                .font(
                    .system(
                        size: 20,
                        weight: .semibold
                    )
                )

                Text(
                    item.workout.name
                )
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)
                .multilineTextAlignment(
                    .center
                )
            }
            .frame(
                maxWidth: .infinity,
                minHeight: 62
            )
            .padding(
                .horizontal,
                6
            )
            .overlay(
                alignment: .topTrailing
            ) {
                if item.source
                    == .favorite {
                    Image(
                        systemName:
                            "star.fill"
                    )
                    .font(.caption2)
                    .padding(6)
                }
            }
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(
            .roundedRectangle(
                radius: 16
            )
        )
    }

    @ViewBuilder
    func workoutFlow(
        for destination:
            WorkoutLauncherViewModel
                .Destination
    ) -> some View {
        switch destination {
        case .workout(
            let workout
        ):
            WorkoutFeatureView(
                initialWorkout:
                    workout,
                sessionRepository:
                    sessionRepository,
                preferenceStore:
                    preferenceStore,
                maximumHeartRate:
                    maximumHeartRate,
                weightUnit: weightUnit,
                strengthLocationPolicy: strengthLocationPolicy,
                onCancelled: {
                    viewModel
                        .dismissWorkoutFlow()
                },
                onFinished: {
                    session in
                    viewModel
                        .dismissWorkoutFlow()
                    onFinished(
                        session
                    )
                },
                onWorkoutUpdate: onWorkoutUpdate
            )

        case .routines:
            WorkoutRoutineFlowView(
                repository: routineRepository, sessionRepository: sessionRepository,
                preferenceStore: preferenceStore, weightUnit: weightUnit,
                maximumHeartRate: maximumHeartRate, strengthLocationPolicy: strengthLocationPolicy,
                onCancel: { viewModel.dismissWorkoutFlow() },
                onFinished: { session in
                    viewModel.dismissWorkoutFlow()
                    onFinished(session)
                }, onWorkoutUpdate: onWorkoutUpdate
            )

        case .catalog:
            WorkoutFeatureView(
                initialWorkout: nil,
                initialCategory:
                    .strength,
                sessionRepository:
                    sessionRepository,
                preferenceStore:
                    preferenceStore,
                maximumHeartRate:
                    maximumHeartRate,
                weightUnit: weightUnit,
                strengthLocationPolicy: strengthLocationPolicy,
                onCancelled: {
                    viewModel
                        .dismissWorkoutFlow()
                },
                onFinished: {
                    session in
                    viewModel
                        .dismissWorkoutFlow()
                    onFinished(
                        session
                    )
                },
                onWorkoutUpdate: onWorkoutUpdate
            )

        case .recovered(
            let workout,
            let storedSession
        ):
            WorkoutFeatureView(
                initialWorkout:
                    workout,
                restoredSession:
                    storedSession,
                sessionRepository:
                    sessionRepository,
                preferenceStore:
                    preferenceStore,
                maximumHeartRate:
                    maximumHeartRate,
                weightUnit: weightUnit,
                strengthLocationPolicy: strengthLocationPolicy,
                onCancelled: {
                    viewModel
                        .dismissWorkoutFlow()
                },
                onFinished: {
                    session in
                    viewModel
                        .dismissWorkoutFlow()
                    onFinished(
                        session
                    )
                },
                onWorkoutUpdate: onWorkoutUpdate
            )
        }
    }

    func formatDuration(
        _ duration: TimeInterval
    ) -> String {
        let totalSeconds =
            max(
                0,
                Int(duration)
            )
        let hours =
            totalSeconds / 3_600
        let minutes =
            (totalSeconds % 3_600)
            / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }

        return "\(minutes)m"
    }
}
