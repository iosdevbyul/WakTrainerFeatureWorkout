import WakTrainerCoreModels
import WakTrainerDomainWorkout

struct LocalStrengthExerciseCatalogRepository:
    StrengthExerciseCatalogRepository {

    func fetchExercises() async throws
        -> [StrengthExerciseDefinition] {
        [
            StrengthExerciseDefinition(
                id: "leg_press",
                name: "Leg Press",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAdductors]
                )
            ),
            StrengthExerciseDefinition(
                id: "leg_extension",
                name: "Leg Extension",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "seated_leg_curl",
                name: "Seated Leg Curl",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hamstrings],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "lying_leg_curl",
                name: "Lying Leg Curl",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hamstrings],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "romanian_deadlift",
                name: "Romanian Deadlift",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hamstrings, .glutes],
                    secondary: [.spinalErectors, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "bulgarian_split_squat",
                name: "Bulgarian Split Squat",
                supportedEquipment: [.dumbbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAbductors, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "walking_lunge",
                name: "Walking Lunge",
                supportedEquipment: [.dumbbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAbductors, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "hip_thrust",
                name: "Hip Thrust",
                supportedEquipment: [.barbell, .machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.glutes],
                    secondary: [.hamstrings, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "calf_raise",
                name: "Calf Raise",
                supportedEquipment: [.machine, .dumbbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.calves],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "hack_squat",
                name: "Hack Squat",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAdductors]
                )
            ),
            StrengthExerciseDefinition(
                id: "goblet_squat",
                name: "Goblet Squat",
                supportedEquipment: [.kettlebell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hipAdductors, .abdominals, .spinalErectors]
                )
            ),
            StrengthExerciseDefinition(
                id: "chest_press",
                name: "Chest Press",
                supportedEquipment: [.machine, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "incline_bench_press",
                name: "Incline Bench Press",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "chest_fly",
                name: "Chest Fly",
                supportedEquipment: [.machine, .cable, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "push_up",
                name: "Push Up",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "seated_cable_row",
                name: "Seated Cable Row",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "pull_up",
                name: "Pull Up",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats],
                    secondary: [.biceps, .upperBack, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "assisted_pull_up",
                name: "Assisted Pull Up",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats],
                    secondary: [.biceps, .upperBack, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "single_arm_row",
                name: "Single Arm Row",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "lateral_raise",
                name: "Lateral Raise",
                supportedEquipment: [.dumbbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lateralDeltoids],
                    secondary: [.trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "rear_delt_fly",
                name: "Rear Delt Fly",
                supportedEquipment: [.machine, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.posteriorDeltoids],
                    secondary: [.upperBack, .trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "face_pull",
                name: "Face Pull",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.posteriorDeltoids, .upperBack],
                    secondary: [.trapezius, .rotatorCuff]
                )
            ),
            StrengthExerciseDefinition(
                id: "hammer_curl",
                name: "Hammer Curl",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps, .forearms],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "preacher_curl",
                name: "Preacher Curl",
                supportedEquipment: [.machine, .barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "triceps_pushdown",
                name: "Triceps Pushdown",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "skull_crusher",
                name: "Skull Crusher",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "cable_crunch",
                name: "Cable Crunch",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "hanging_leg_raise",
                name: "Hanging Leg Raise",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals, .hipFlexors],
                    secondary: [.obliques]
                )
            ),
            StrengthExerciseDefinition(
                id: "smith_machine_squat",
                name: "Smith Machine Squat",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hipAdductors, .abdominals, .spinalErectors]
                )
            ),
            StrengthExerciseDefinition(
                id: "front_squat",
                name: "Front Squat",
                supportedEquipment: [.barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hipAdductors, .abdominals, .spinalErectors]
                )
            ),
            StrengthExerciseDefinition(
                id: "sumo_squat",
                name: "Sumo Squat",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes, .hipAdductors],
                    secondary: [.abdominals, .hamstrings]
                )
            ),
            StrengthExerciseDefinition(
                id: "box_squat",
                name: "Box Squat",
                supportedEquipment: [.barbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hipAdductors, .abdominals, .spinalErectors]
                )
            ),
            StrengthExerciseDefinition(
                id: "split_squat",
                name: "Split Squat",
                supportedEquipment: [.dumbbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAbductors, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "reverse_lunge",
                name: "Reverse Lunge",
                supportedEquipment: [.dumbbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAbductors, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "lateral_lunge",
                name: "Lateral Lunge",
                supportedEquipment: [.dumbbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes, .hipAdductors],
                    secondary: [.abdominals, .hamstrings]
                )
            ),
            StrengthExerciseDefinition(
                id: "step_up",
                name: "Step Up",
                supportedEquipment: [.dumbbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAbductors, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "sissy_squat",
                name: "Sissy Squat",
                supportedEquipment: [.bodyweight, .machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "single_leg_press",
                name: "Single Leg Press",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAdductors]
                )
            ),
            StrengthExerciseDefinition(
                id: "vertical_leg_press",
                name: "Vertical Leg Press",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAdductors]
                )
            ),
            StrengthExerciseDefinition(
                id: "pendulum_squat",
                name: "Pendulum Squat",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAdductors]
                )
            ),
            StrengthExerciseDefinition(
                id: "belt_squat",
                name: "Belt Squat",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hamstrings, .hipAdductors]
                )
            ),
            StrengthExerciseDefinition(
                id: "hip_abduction",
                name: "Hip Abduction",
                supportedEquipment: [.machine, .cable, .resistanceBand],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hipAbductors],
                    secondary: [.glutes]
                )
            ),
            StrengthExerciseDefinition(
                id: "hip_adduction",
                name: "Hip Adduction",
                supportedEquipment: [.machine, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hipAdductors],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "cable_kickback",
                name: "Cable Glute Kickback",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.glutes],
                    secondary: [.hamstrings]
                )
            ),
            StrengthExerciseDefinition(
                id: "glute_bridge",
                name: "Glute Bridge",
                supportedEquipment: [.barbell, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.glutes],
                    secondary: [.hamstrings, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "single_leg_glute_bridge",
                name: "Single Leg Glute Bridge",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.glutes],
                    secondary: [.hamstrings, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "nordic_curl",
                name: "Nordic Hamstring Curl",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hamstrings],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "standing_leg_curl",
                name: "Standing Leg Curl",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hamstrings],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "single_leg_curl",
                name: "Single Leg Curl",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hamstrings],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "good_morning",
                name: "Good Morning",
                supportedEquipment: [.barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hamstrings, .glutes],
                    secondary: [.spinalErectors, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "cable_pull_through",
                name: "Cable Pull Through",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.glutes],
                    secondary: [.hamstrings, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "single_leg_romanian_deadlift",
                name: "Single Leg Romanian Deadlift",
                supportedEquipment: [.dumbbell, .kettlebell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hamstrings, .glutes],
                    secondary: [.spinalErectors, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "seated_calf_raise",
                name: "Seated Calf Raise",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.calves],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "standing_calf_raise",
                name: "Standing Calf Raise",
                supportedEquipment: [.machine, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.calves],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "donkey_calf_raise",
                name: "Donkey Calf Raise",
                supportedEquipment: [.machine, .bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.calves],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "tibialis_raise",
                name: "Tibialis Raise",
                supportedEquipment: [.bodyweight, .machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.tibialisAnterior],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "decline_bench_press",
                name: "Decline Bench Press",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "close_grip_bench_press",
                name: "Close Grip Bench Press",
                supportedEquipment: [.barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps, .chest],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "smith_machine_bench_press",
                name: "Smith Machine Bench Press",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "incline_machine_chest_press",
                name: "Incline Machine Chest Press",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "pec_deck",
                name: "Pec Deck",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "incline_dumbbell_fly",
                name: "Incline Dumbbell Fly",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "low_to_high_cable_fly",
                name: "Low to High Cable Fly",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "high_to_low_cable_fly",
                name: "High to Low Cable Fly",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "cable_chest_press",
                name: "Cable Chest Press",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "dumbbell_floor_press",
                name: "Dumbbell Floor Press",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "chest_dip",
                name: "Chest Dip",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest, .triceps],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "assisted_chest_dip",
                name: "Assisted Chest Dip",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest, .triceps],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "decline_push_up",
                name: "Decline Push Up",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "incline_push_up",
                name: "Incline Push Up",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "diamond_push_up",
                name: "Diamond Push Up",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps, .chest],
                    secondary: [.anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "dumbbell_pullover",
                name: "Dumbbell Pullover",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .chest],
                    secondary: [.triceps, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "wide_grip_lat_pulldown",
                name: "Wide Grip Lat Pulldown",
                supportedEquipment: [.cable, .machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats],
                    secondary: [.biceps, .upperBack, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "close_grip_lat_pulldown",
                name: "Close Grip Lat Pulldown",
                supportedEquipment: [.cable, .machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats],
                    secondary: [.biceps, .upperBack, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "single_arm_lat_pulldown",
                name: "Single Arm Lat Pulldown",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats],
                    secondary: [.biceps, .upperBack, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "straight_arm_pulldown",
                name: "Straight Arm Pulldown",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats],
                    secondary: [.posteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "chest_supported_row",
                name: "Chest Supported Row",
                supportedEquipment: [.machine, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "t_bar_row",
                name: "T Bar Row",
                supportedEquipment: [.barbell, .machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "landmine_row",
                name: "Landmine Row",
                supportedEquipment: [.barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "pendlay_row",
                name: "Pendlay Row",
                supportedEquipment: [.barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "inverted_row",
                name: "Inverted Row",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "machine_high_row",
                name: "Machine High Row",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "single_arm_cable_row",
                name: "Single Arm Cable Row",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "reverse_grip_row",
                name: "Reverse Grip Row",
                supportedEquipment: [.barbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "rack_pull",
                name: "Rack Pull",
                supportedEquipment: [.barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.spinalErectors, .glutes, .trapezius],
                    secondary: [.hamstrings, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "back_extension",
                name: "Back Extension",
                supportedEquipment: [.bodyweight, .machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.spinalErectors, .glutes],
                    secondary: [.hamstrings]
                )
            ),
            StrengthExerciseDefinition(
                id: "weighted_back_extension",
                name: "Weighted Back Extension",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.spinalErectors, .glutes],
                    secondary: [.hamstrings]
                )
            ),
            StrengthExerciseDefinition(
                id: "shrug",
                name: "Shrug",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.trapezius],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "cable_shrug",
                name: "Cable Shrug",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.trapezius],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "arnold_press",
                name: "Arnold Press",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.anteriorDeltoids, .lateralDeltoids],
                    secondary: [.triceps, .trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "seated_dumbbell_press",
                name: "Seated Dumbbell Shoulder Press",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.anteriorDeltoids, .lateralDeltoids],
                    secondary: [.triceps, .trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "machine_shoulder_press",
                name: "Machine Shoulder Press",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.anteriorDeltoids, .lateralDeltoids],
                    secondary: [.triceps, .trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "landmine_press",
                name: "Landmine Press",
                supportedEquipment: [.barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.anteriorDeltoids],
                    secondary: [.triceps, .chest, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "front_raise",
                name: "Front Raise",
                supportedEquipment: [.dumbbell, .barbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.anteriorDeltoids],
                    secondary: [.lateralDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "cable_lateral_raise",
                name: "Cable Lateral Raise",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lateralDeltoids],
                    secondary: [.trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "machine_lateral_raise",
                name: "Machine Lateral Raise",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lateralDeltoids],
                    secondary: [.trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "lean_away_lateral_raise",
                name: "Lean Away Lateral Raise",
                supportedEquipment: [.dumbbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lateralDeltoids],
                    secondary: [.trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "reverse_pec_deck",
                name: "Reverse Pec Deck",
                supportedEquipment: [.machine],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.posteriorDeltoids],
                    secondary: [.upperBack, .trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "bent_over_rear_delt_raise",
                name: "Bent Over Rear Delt Raise",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.posteriorDeltoids],
                    secondary: [.upperBack, .trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "upright_row",
                name: "Upright Row",
                supportedEquipment: [.barbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lateralDeltoids, .trapezius],
                    secondary: [.biceps, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "band_pull_apart",
                name: "Band Pull Apart",
                supportedEquipment: [.resistanceBand],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.posteriorDeltoids, .upperBack],
                    secondary: [.trapezius, .rotatorCuff]
                )
            ),
            StrengthExerciseDefinition(
                id: "external_rotation",
                name: "Cable External Rotation",
                supportedEquipment: [.cable, .resistanceBand],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.rotatorCuff],
                    secondary: [.posteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "incline_dumbbell_curl",
                name: "Incline Dumbbell Curl",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "concentration_curl",
                name: "Concentration Curl",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "spider_curl",
                name: "Spider Curl",
                supportedEquipment: [.dumbbell, .barbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "cable_biceps_curl",
                name: "Cable Biceps Curl",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "reverse_curl",
                name: "Reverse Curl",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps, .forearms],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "zottman_curl",
                name: "Zottman Curl",
                supportedEquipment: [.dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps, .forearms],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "bayesian_curl",
                name: "Bayesian Cable Curl",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "overhead_triceps_extension",
                name: "Overhead Triceps Extension",
                supportedEquipment: [.dumbbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "rope_triceps_pushdown",
                name: "Rope Triceps Pushdown",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "single_arm_triceps_pushdown",
                name: "Single Arm Triceps Pushdown",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "triceps_dip",
                name: "Triceps Dip",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: [.chest, .anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "bench_dip",
                name: "Bench Dip",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: [.chest, .anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "triceps_kickback",
                name: "Triceps Kickback",
                supportedEquipment: [.dumbbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "wrist_curl",
                name: "Wrist Curl",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.forearms],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "reverse_wrist_curl",
                name: "Reverse Wrist Curl",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.forearms],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "farmers_carry",
                name: "Farmer's Carry",
                supportedEquipment: [.dumbbell, .kettlebell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.forearms, .trapezius],
                    secondary: [.abdominals, .obliques, .glutes]
                )
            ),
            StrengthExerciseDefinition(
                id: "ab_wheel_rollout",
                name: "Ab Wheel Rollout",
                supportedEquipment: [.other],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals],
                    secondary: [.obliques, .lats]
                )
            ),
            StrengthExerciseDefinition(
                id: "reverse_crunch",
                name: "Reverse Crunch",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "bicycle_crunch",
                name: "Bicycle Crunch",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.obliques, .abdominals],
                    secondary: [.hipFlexors]
                )
            ),
            StrengthExerciseDefinition(
                id: "dead_bug",
                name: "Dead Bug",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals],
                    secondary: [.hipFlexors, .obliques]
                )
            ),
            StrengthExerciseDefinition(
                id: "bird_dog",
                name: "Bird Dog",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.spinalErectors, .abdominals],
                    secondary: [.glutes, .obliques]
                )
            ),
            StrengthExerciseDefinition(
                id: "russian_twist",
                name: "Russian Twist",
                supportedEquipment: [.bodyweight, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.obliques, .abdominals],
                    secondary: [.hipFlexors]
                )
            ),
            StrengthExerciseDefinition(
                id: "side_plank",
                name: "Side Plank",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.obliques],
                    secondary: [.abdominals, .hipAbductors]
                )
            ),
            StrengthExerciseDefinition(
                id: "pallof_press",
                name: "Pallof Press",
                supportedEquipment: [.cable, .resistanceBand],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.obliques],
                    secondary: [.abdominals, .hipAbductors]
                )
            ),
            StrengthExerciseDefinition(
                id: "woodchop",
                name: "Cable Woodchop",
                supportedEquipment: [.cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.obliques, .abdominals],
                    secondary: [.hipFlexors]
                )
            ),
            StrengthExerciseDefinition(
                id: "decline_sit_up",
                name: "Decline Sit Up",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals, .hipFlexors],
                    secondary: [.obliques]
                )
            ),
            StrengthExerciseDefinition(
                id: "captains_chair_leg_raise",
                name: "Captain's Chair Leg Raise",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals, .hipFlexors],
                    secondary: [.obliques]
                )
            ),
            StrengthExerciseDefinition(
                id: "hollow_body_hold",
                name: "Hollow Body Hold",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals],
                    secondary: [.obliques, .lats]
                )
            ),
            StrengthExerciseDefinition(
                id: "mountain_climber",
                name: "Mountain Climber",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.hipFlexors, .abdominals],
                    secondary: [.quadriceps, .anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "kettlebell_swing",
                name: "Kettlebell Swing",
                supportedEquipment: [.kettlebell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.glutes, .hamstrings],
                    secondary: [.spinalErectors, .abdominals, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "turkish_get_up",
                name: "Turkish Get Up",
                supportedEquipment: [.kettlebell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals, .obliques, .anteriorDeltoids],
                    secondary: [.glutes, .quadriceps, .rotatorCuff]
                )
            ),
            StrengthExerciseDefinition(
                id: "thruster",
                name: "Thruster",
                supportedEquipment: [.barbell, .dumbbell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes, .anteriorDeltoids],
                    secondary: [.triceps, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "clean_and_press",
                name: "Clean and Press",
                supportedEquipment: [.barbell, .kettlebell],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.glutes, .quadriceps, .anteriorDeltoids],
                    secondary: [.hamstrings, .trapezius, .triceps, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "burpee",
                name: "Burpee",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes, .chest],
                    secondary: [.triceps, .abdominals, .anteriorDeltoids]
                )
            ),
            StrengthExerciseDefinition(
                id: "squat",
                name: "Squat",
                supportedEquipment: [
                    .barbell,
                    .dumbbell,
                    .bodyweight
                ],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.quadriceps, .glutes],
                    secondary: [.hipAdductors, .abdominals, .spinalErectors]
                )
            ),
            StrengthExerciseDefinition(
                id: "bench_press",
                name: "Bench Press",
                supportedEquipment: [
                    .barbell,
                    .dumbbell,
                    .machine
                ],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.chest],
                    secondary: [.anteriorDeltoids, .triceps]
                )
            ),
            StrengthExerciseDefinition(
                id: "deadlift",
                name: "Deadlift",
                supportedEquipment: [
                    .barbell,
                    .dumbbell,
                    .kettlebell
                ],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.glutes, .hamstrings, .spinalErectors],
                    secondary: [.quadriceps, .trapezius, .forearms, .abdominals]
                )
            ),
            StrengthExerciseDefinition(
                id: "shoulder_press",
                name: "Shoulder Press",
                supportedEquipment: [
                    .barbell,
                    .dumbbell,
                    .machine
                ],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.anteriorDeltoids, .lateralDeltoids],
                    secondary: [.triceps, .trapezius]
                )
            ),
            StrengthExerciseDefinition(
                id: "lat_pulldown",
                name: "Lat Pulldown",
                supportedEquipment: [
                    .cable,
                    .machine
                ],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats],
                    secondary: [.biceps, .upperBack, .forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "biceps_curl",
                name: "Biceps Curl",
                supportedEquipment: [.dumbbell, .barbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.biceps],
                    secondary: [.forearms]
                )
            ),
            StrengthExerciseDefinition(
                id: "triceps_extension",
                name: "Triceps Extension",
                supportedEquipment: [.dumbbell, .cable],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.triceps],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "crunch",
                name: "Crunch",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals],
                    secondary: []
                )
            ),
            StrengthExerciseDefinition(
                id: "plank",
                name: "Plank",
                supportedEquipment: [.bodyweight],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.abdominals],
                    secondary: [.obliques, .lats]
                )
            ),
            StrengthExerciseDefinition(
                id: "barbell_row",
                name: "Row",
                supportedEquipment: [
                    .barbell,
                    .dumbbell,
                    .cable
                ],
                muscleTargets: StrengthMuscleTargets(
                    primary: [.lats, .upperBack],
                    secondary: [.biceps, .posteriorDeltoids, .forearms]
                )
            )
        ]
    }
}
