import Testing
import WakTrainerCoreModels
import WakTrainerDomainWorkout

@testable import WakTrainerFeatureWorkout

@MainActor
struct StrengthExerciseSelectionViewModelTests {

    @Test
    func localCatalogIncludesFullLowerBodyAndUniqueIdentifiers() async throws {
        let exercises = try await LocalStrengthExerciseCatalogRepository().fetchExercises()
        let identifiers = Set(exercises.map(\.id))
        #expect(exercises.count == 146)
        #expect(identifiers.count == exercises.count)
        for id in ["squat", "leg_press", "leg_extension", "seated_leg_curl",
                   "lying_leg_curl", "romanian_deadlift", "hip_thrust",
                   "calf_raise", "walking_lunge", "hip_abduction", "hip_adduction",
                   "smith_machine_squat", "pec_deck", "t_bar_row",
                   "arnold_press", "rope_triceps_pushdown", "pallof_press"] {
            #expect(identifiers.contains(id))
        }
    }

    @Test
    func catalogHasValidMuscleTargetsForEveryExercise() async throws {
        let exercises = try await LocalStrengthExerciseCatalogRepository().fetchExercises()
        #expect(exercises.count == 146)
        for exercise in exercises {
            let targets = try #require(exercise.muscleTargets)
            #expect(!targets.primary.isEmpty)
            #expect(Set(targets.primary).count == targets.primary.count)
            #expect(Set(targets.secondary).count == targets.secondary.count)
            #expect(Set(targets.primary).isDisjoint(with: Set(targets.secondary)))
        }
    }

    @Test
    func representativeExerciseClassifications() async throws {
        let exercises = try await LocalStrengthExerciseCatalogRepository().fetchExercises()
        let byID = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
        let bench = try #require(byID["bench_press"]?.muscleTargets)
        #expect(bench.primary == [.chest])
        #expect(bench.secondary.contains(.triceps))
        #expect(byID["leg_extension"]?.muscleTargets?.primary == [.quadriceps])
        #expect(byID["seated_leg_curl"]?.muscleTargets?.primary == [.hamstrings])
        #expect(byID["lat_pulldown"]?.muscleTargets?.primary == [.lats])
        #expect(byID["lateral_raise"]?.muscleTargets?.primary == [.lateralDeltoids])
        #expect(byID["triceps_pushdown"]?.muscleTargets?.primary == [.triceps])
        #expect(byID["cable_crunch"]?.muscleTargets?.primary == [.abdominals])
    }

    @Test
    func loadExercisesReturnsStrengthExerciseCatalog()
        async {
        let expected = [
            StrengthExerciseDefinition(
                id: "squat",
                name: "Squat",
                supportedEquipment: [
                    .barbell,
                    .dumbbell,
                    .bodyweight
                ]
            ),
            StrengthExerciseDefinition(
                id: "bench_press",
                name: "Bench Press",
                supportedEquipment: [
                    .barbell,
                    .dumbbell
                ]
            )
        ]

        let viewModel =
            StrengthExerciseSelectionViewModel(
                fetchExercisesUseCase:
                    FetchStrengthExercisesUseCase(
                        repository:
                            TestStrengthExerciseRepository(
                                exercises:
                                    expected
                            )
                    )
            )

        await viewModel.loadExercises()

        #expect(viewModel.exercises == expected)
        #expect(!viewModel.isLoading)
        #expect(viewModel.errorMessage == nil)
    }
}

private struct TestStrengthExerciseRepository:
    StrengthExerciseCatalogRepository {

    let exercises:
        [StrengthExerciseDefinition]

    func fetchExercises() async throws
        -> [StrengthExerciseDefinition] {
        exercises
    }
}
