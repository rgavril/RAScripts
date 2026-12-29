// Robocop (NES)
// #ID = 1497

// Refactoring:
// - Achievement 41763 is good for DQ single trigger

// #section Memory Locations
    function gameState() => byte(0x0010)
        GAME_STATE_DEVELOPER_CREDITS = 0x01
        GAME_STATE_GAME_OVER = 0x10
        GAME_STATE_STAGE_FINISHED = 0x0f
        GAME_STATE_GAME_ENDING = 0x12
        GAME_STATE_START_STAGE_AND_TRAINING = 0x13
        GAME_STATE_GAME_START_STEP_1 = 0x06
        GAME_STATE_GAME_START_STEP_2 = 0x07
        GAME_STATE_MAIN_MENU = 0x04
        GAME_STATE_REGULAR_PLAY = 0x0a

    function stage() => byte(0x0066)
        STAGE_1 = 0x00
        STAGE_2 = 0x01
        STAGE_3 = 0x02
        STAGE_4 = 0x03
        STAGE_5 = 0x04
        STAGE_6 = 0x05
        STAGE_ENDING = 0x06
    function stageSection() => tbyte(0x008f)
        SECTION_STAGE_1_BOSS = 0x0cc00c
        SECTION_STAGE_2_BOSS = 0x008000
        SECTION_STAGE_2_SECRET_PASAGE = 0x0c600c
        SECTION_STAGE_2_SPIKE_WALL = 0x006000
        SECTION_STAGE_3_BOSS = 0x0c600c
        SECTION_STAGE_4_BOSS = 0x008000
        SECTION_STAGE_4_TURRET = 0x00c000
        SECTION_STAGE_5_BOSS = 0x00d000
        SECTION_STAGE_6_TURRET = 0x00e000
        SECTION_STAGE_6_BOSS = 0x18c018
    function score() => tbyte(0x0085)
    function damage() => byte(0x006e)
        DAMAGE_MAX = 0x17
    function timer() => byte(0x0082)
        TIMER_MAX = 0x17
    function gun() => byte(0x05df)
        GUN_AUTO_9 = 0x00
        GUN_MACHINE = 0x01
        GUN_COBRA = 0x02
    function machineGunAmmo() => byte(0x05ef)
    function cobraGunAmmo() => byte(0x05f0)
    function continuesUsed() => byte(0x040c)
    function continueActive() => byte(0x0043)
    function trainingStageHits() => byte(0x06ab)
    function trainingStageTimer() => word(0x06af)
    function currentAction() => byte(0x00016)
        ACTION_BLOCK = 0x60
        ACTION_MACHINE_GUN = 0x64
        ACTION_AUTO9_GUN = 0x65
        ACTION_COBRA_GUN = 0x66
    function hasExtraLife() => byte(0x06b7)


    function objectType(index) => byte(0x0587 + index*24) & 0x7f
        OBJECT_STAGE_1_BOSS = 0x01
        OBJECT_STAGE_2_BOSS = 0x0a
        OBJECT_STAGE_3_BOSSES = 0x0f
        OBJECT_STAGE_4_BOSS = 0x12
        OBJECT_STAGE_5_BOSS = 0x0e
        OBJECT_STAGE_6_BOSS = 0x12
        OBJECT_FIRE_TURRET = 0x16
        OBJECT_SPIKE_WALL = 0x21
        OBJECT_KNIFE_THROWER_ENEMY = 0x10
    function objectActive(index) => bit7(0x0587 + index*24)
    function objectState(index) => byte(0x0588 + index*24)
        OSTATE_SPIKE_WALL_EXPLODING = 0x02
        OSTATE_TURRET_RETRACTING = 0x02
        OSTATE_KNIFE_THROWER_KILLED = 0x83
    function objectProjectileActive(index) => byte(0x0597 +index*24)
// #endsection Memory Locations

// #section Triggers
    function triggerClearStage(stageId) {
        return
            stage() == stageId
            && prev(gameState()) != GAME_STATE_STAGE_FINISHED
            && gameState() == GAME_STATE_STAGE_FINISHED
    }

    function triggerScore(targetScore) {
        return
            gameState() > 0x07
            && prev(score()) < targetScore
            && score() >= targetScore
    }

    function triggerContinueStartCheat() {
        return
            prev(gameState()) == GAME_STATE_GAME_OVER
            && gameState() == GAME_STATE_DEVELOPER_CREDITS

            && measured(
                prev(continuesUsed()) == 255,
                when = prev(continuesUsed()) > 2,
                format = "percent"
            )
            && continuesUsed() == 0
    }

    function triggerDamagelessFight(stageId, sectionId, objectId) {
        startConditions =
            stage() == stageId
            && prev(stageSection()) != sectionId
            && stageSection() == sectionId
    
        cancelConditions =
            never(gameState() <= 0x07)
            && never(stage() != stageId)
            && never(stageSection() != sectionId)
            && never(prev(damage()) < damage())

        targetConditions =
            any_of(range(0,2), index =>
                prev(objectType(index)) == objectId
                && prev(objectActive(index)) == 1 && objectActive(index) == 0
            )

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerDamagelessAuto9Fight(stageId, sectionId, objectId) {
        startConditions =
            stage() == stageId
            && prev(stageSection()) != sectionId
            && stageSection() == sectionId
    
        cancelConditions =
            never(gameState() <= 0x07)
            && never(stage() != stageId)
            && never(stageSection() != sectionId)
            && never(prev(damage()) < damage())
            && never(prev(machineGunAmmo()) > machineGunAmmo())
            && never(prev(cobraGunAmmo()) > cobraGunAmmo())

        targetConditions =
            any_of(range(0,2), index =>
                objectType(index) == objectId
                && prev(objectState(index)) != OSTATE_TURRET_RETRACTING
                && objectState(index) == OSTATE_TURRET_RETRACTING
            )

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerDamagelessBoss3Fight() {
        startConditions =
            stage() == STAGE_3
            && stageSection() == SECTION_STAGE_3_BOSS
            && any_of(range(0,2), index =>
                prev(objectType(index)) != OBJECT_STAGE_3_BOSSES
            )
            && all_of(range(0,2), index =>
                objectActive(index) == 1
                && objectType(index) == OBJECT_STAGE_3_BOSSES
            )

        cancelConditions =
            never(gameState() <= 0x07)
            && never(stage() != STAGE_3)
            && never(stageSection() != SECTION_STAGE_3_BOSS)
            && never(prev(damage()) < damage())

        targetConditions =
            prev(objectActive(0)) + prev(objectActive(1)) + objectActive(2) >= 0
            && objectActive(0) + objectActive(1) + objectActive(2) == 0

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerStageTargets(stageId, targetHits) {
        return
            stage() == stageId
            && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
            && trainingStageTimer() > 0
            
            && prev(trainingStageHits()) < targetHits
            && measured(
                trainingStageHits() >= targetHits,
                when = 
                    stage() == stageId
                    && trainingStageTimer() > 0
            )
    }

    function triggerPerfectTargetPractice() {
        return
            once(
                stage() == STAGE_3
                && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
                && trainingStageTimer() > 0
                && prev(trainingStageHits()) < 32
                && trainingStageHits() >= 32
            )
            && once(
                stage() == STAGE_5
                && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
                && trainingStageTimer() > 0
                && prev(trainingStageHits()) < 32
                && trainingStageHits() >= 32 
            )
            && never(gameState() == GAME_STATE_GAME_OVER)
            && never(gameState() <= 0x07)
    }

    function triggerSecretPassage() {
        return
            stage() == STAGE_2
            && prev(stageSection()) != SECTION_STAGE_2_SECRET_PASAGE
            && stageSection() == SECTION_STAGE_2_SECRET_PASAGE
    }

    function triggerDestroySpikeWall() {
        return
            stage() == STAGE_2
            && stageSection() == SECTION_STAGE_2_SPIKE_WALL
            && any_of(range(0,2), index =>
                objectType(index) == OBJECT_SPIKE_WALL
                && prev(objectState(index)) == OSTATE_SPIKE_WALL_EXPLODING
                && objectState(index) == OSTATE_SPIKE_WALL_EXPLODING
            )

    }

    function triggerKillKnifeTrowingGuy() {
        return
            gameState() > 0x07
            && stage() == STAGE_5
            && any_of(range(0,2), index =>
                objectType(index) == OBJECT_KNIFE_THROWER_ENEMY
                && objectProjectileActive(index) == 0x00
                && prev(objectState(index)) != OSTATE_KNIFE_THROWER_KILLED
                && objectState(index) == OSTATE_KNIFE_THROWER_KILLED
            )
    }

    function triggerCobraGunBullets(quantity) {
        return
            gameState() > 7
            && prev(cobraGunAmmo()) < quantity
            && measured(cobraGunAmmo() >= quantity)
    }

    function triggerGameClearNoContinues() {
        startConditions =
            prev(gameState()) == GAME_STATE_GAME_START_STEP_2
            && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
            && continueActive() == 0x00
            && stage() == STAGE_1

        cancelConditions = 
            never(gameState() == GAME_STATE_GAME_OVER)
            && never(gameState() < GAME_STATE_GAME_START_STEP_1)

        targetConditions =
            stage() == STAGE_6
            && prev(gameState()) != GAME_STATE_STAGE_FINISHED
            && gameState() == GAME_STATE_STAGE_FINISHED
        
        return once(startConditions) && trigger_when(targetConditions) && cancelConditions
    }

    function triggerClearGameNoContinueExtraLife() {
        requiredConditions = 
            hasExtraLife() == 0x80
        
        startConditions =
            prev(gameState()) == GAME_STATE_GAME_START_STEP_2
            && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
            && continueActive() == 0x00
            && stage() == STAGE_1

        cancelConditions = 
            never(gameState() == GAME_STATE_GAME_OVER)
            && never(gameState() < GAME_STATE_GAME_START_STEP_1)

        targetConditions =
            stage() == STAGE_6
            && prev(gameState()) != GAME_STATE_STAGE_FINISHED
            && gameState() == GAME_STATE_STAGE_FINISHED
        
        return once(startConditions) && requiredConditions && trigger_when(targetConditions) && cancelConditions   
    }

    function triggerGameNoBlocking() {
        startConditions =
            prev(gameState()) == GAME_STATE_GAME_START_STEP_2
            && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
            && stage() == STAGE_1

        cancelConditions = 
            never(currentAction() == ACTION_BLOCK)

        targetConditions =
            stage() == STAGE_6
            && prev(gameState()) != GAME_STATE_STAGE_FINISHED
            && gameState() == GAME_STATE_STAGE_FINISHED
        
        return once(startConditions) && trigger_when(targetConditions) && cancelConditions
    }

    function triggerClearGameLimitedGuns() {
        startConditions =
            prev(gameState()) == GAME_STATE_GAME_START_STEP_2
            && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
            && stage() == STAGE_1

        cancelConditions = 
            never(
                gameState() == GAME_STATE_REGULAR_PLAY
                && cobraGunAmmo() < prev(cobraGunAmmo())
            )
            && never(repeated(3, 
                gameState() == GAME_STATE_REGULAR_PLAY
                && machineGunAmmo() < prev(machineGunAmmo())
            ))

        targetConditions =
            stage() == STAGE_6
            && prev(gameState()) != GAME_STATE_STAGE_FINISHED
            && gameState() == GAME_STATE_STAGE_FINISHED
        
        return once(startConditions) && trigger_when(targetConditions) && cancelConditions
    }

    function triggerClearGameNoGunsNoContinue() {
        startConditions =
            prev(gameState()) == GAME_STATE_GAME_START_STEP_2
            && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
            && stage() == STAGE_1

        cancelConditions = 
            never(
                gameState() == GAME_STATE_REGULAR_PLAY
                && cobraGunAmmo() < prev(cobraGunAmmo())
            )
            && never(
                gameState() == GAME_STATE_REGULAR_PLAY
                && machineGunAmmo() < prev(machineGunAmmo())
            )
            && never(gameState() == GAME_STATE_GAME_OVER)
            && never(gameState() < GAME_STATE_GAME_START_STEP_1)

        targetConditions =
            stage() == STAGE_6
            && prev(gameState()) != GAME_STATE_STAGE_FINISHED
            && gameState() == GAME_STATE_STAGE_FINISHED
        
        return once(startConditions) && trigger_when(targetConditions) && cancelConditions
    }

    function triggerClearGameNoAuto9() {
        startConditions =
            prev(gameState()) == GAME_STATE_GAME_START_STEP_2
            && gameState() == GAME_STATE_START_STAGE_AND_TRAINING
            && stage() == STAGE_1

        cancelConditions = 
            never(
                gameState() == GAME_STATE_REGULAR_PLAY
                && currentAction() == ACTION_AUTO9_GUN
            )

        targetConditions =
            stage() == STAGE_6
            && prev(gameState()) != GAME_STATE_STAGE_FINISHED
            && gameState() == GAME_STATE_STAGE_FINISHED
        
        return once(startConditions) && trigger_when(targetConditions) && cancelConditions
    }
// #endsection Triggers

// #section Achievements
    // Progressions
        achievement(id = 41748, trigger = triggerClearStage(STAGE_1),
            title = "Low-Life Scum...",
            description = "Your task is simple, clean up the streets and clear \"Welcome to Old Detroit\"",
            points = 1,
            type = "progression"
        )
        achievement(id = 41750, trigger = triggerClearStage(STAGE_2),
            title = "Should've Accepted the Offer, Ron",
            description = "Prosecute the suspect to save Mayor Waldo Gibson and clear \"City Hall\"",
            points = 2,
            type = "progression"
        )
        achievement(id = 41752, trigger = triggerClearStage(STAGE_3),
            title = "You're Going to Need More Firepower",
            description = "Seize the illegal narcotics and clear \"The Warehouse\"",
            points = 5,
            type = "progression"
        )
        achievement(id = 41754, trigger = triggerClearStage(STAGE_4),
            title = "No, Dick, I'm the Military",
            description = "Investigate Dick Jones' murder charge and clear \"O.C.P. Headquarters\"",
            points = 5,
            type = "progression"
        )
        achievement(id = 41756, trigger = triggerClearStage(STAGE_5),
            title = "Prison Time... Just Isn't Enough",
            description = "Leave a path of dead thugs on the way to apprehend Clarence Boddicker and clear \"Steelworks\"",
            points = 10,
            type = "progression"
        )
        achievement(id = 41758, trigger = triggerClearStage(STAGE_6),
            title = "Directive 4, Cleared",
            description = "Confront Dick Jones to save the Old Man and clear \"Board Room\"",
            points = 10,
            type = "win_condition"
        )
    // Damageless Fights
        achievement(id = 41749, trigger = triggerDamagelessFight(STAGE_1, SECTION_STAGE_1_BOSS, OBJECT_STAGE_1_BOSS),
            title = "Low Quality Steel Can't Protect You",
            description = "Arrest the Armored Thug without taking damage",
            points = 5
        )
        achievement(id = 41751, trigger = triggerDamagelessFight(STAGE_2, SECTION_STAGE_2_BOSS, OBJECT_STAGE_2_BOSS),
            title = "Careful Ron, Coffee's Hot",
            description = "Arrest Ron Miller without taking damage",
            points = 10
        )
        achievement(id = 41753, trigger = triggerDamagelessBoss3Fight(),
            title = "You Have the Right to an Attorney...",
            description = "Arrest the gang members without taking damage",
            points = 10
        )
        achievement(id = 41755, trigger = triggerDamagelessFight(STAGE_4, SECTION_STAGE_4_BOSS, OBJECT_STAGE_4_BOSS),
            title = "I'll Be the One You Hear",
            description = "Drive ED-209 off without taking damage",
            points = 10
        )
        achievement(id = 41757, trigger = triggerDamagelessFight(STAGE_5, SECTION_STAGE_5_BOSS, OBJECT_STAGE_5_BOSS),
            title = "Sayonara, Clarence Boddicker...",
            description = "Arrest Clarence Boddicker without taking damage",
            points = 25
        )
        achievement(id = 41759, trigger = triggerDamagelessFight(STAGE_6, SECTION_STAGE_6_BOSS, OBJECT_STAGE_6_BOSS),
            title = "Should've Taken the Stairs...",
            description = "Destroy the flawed project, ED-209, without taking damage",
            points = 25
        )
        achievement(id = 65660, trigger = triggerDamagelessAuto9Fight(STAGE_4, SECTION_STAGE_4_TURRET, OBJECT_FIRE_TURRET),
            title = "Fireproof Cop",
            description = "Destroy the flame turret in \"O.C.P. Headquarters\" using only the Auto-9 and without taking damage",
            points = 10
        )
        achievement(id = 65661, trigger = triggerDamagelessAuto9Fight(STAGE_6, SECTION_STAGE_6_TURRET, OBJECT_FIRE_TURRET),
            title = "Turning Up the Heat",
            description = "Destroy the flame turret in \"Board Room\" using only the Auto-9 and without taking damage",
            points = 25
        )
    // Score Achievements
        achievement(id = 41766, trigger = triggerScore(50000),
            title = "Stacking Up Bodies",
            description = "Earn 50,000 points",
            points = 5
        )
        achievement(id = 41767, trigger = triggerScore(100000),
            title = "Overqualified",
            description = "Earn 100,000 points",
            points = 10
        )
    // Target Practice Stages
        achievement(id = 41760, trigger = triggerStageTargets(STAGE_3, 30),
            title = "Robotic Precision",
            description = "Shoot at least 30 targets in the first training stage",
            points = 10
        )
        achievement(id = 41761, trigger = triggerStageTargets(STAGE_5, 30),
            title = "A Little More Fine-Tuning",
            description = "Shoot at least 30 targets in the second training stage",
            points = 10
        )
        achievement(id = 65659, trigger = triggerPerfectTargetPractice(),
            title = "Precision Level 100",
            description = "Shoot at least 32 targets in each training stage without using continues",
            points = 25
        )
    // Game Clear Achievements
        achievement(id = 65654, trigger = triggerGameClearNoContinues(),
            title = "RoboCop Overtime",
            description = "Clear the game without using a continue",
            points = 25
        )
        achievement(id = 41765, trigger = triggerGameNoBlocking(),
            title = "Your Guns Mean Nothing to Me",
            description = "Clear the game without blocking",
            points = 25
        )
        achievement(id = 65657, trigger = triggerClearGameLimitedGuns(),
            title = "I'm Somewhat Old-Fashioned...",
            description = "Clear the game using only the Auto-9 and without firing more than 2 shots from the Machine Gun",
            points = 10
        )
        achievement(id = 65658, trigger = triggerClearGameNoGunsNoContinue(),
            title = "RoboCop 2014",
            description = "Clear the game without using the Machine Gun or the Cobra Gun and without using a continue",
            points = 25
        )
        achievement(id = 65712, trigger = triggerClearGameNoAuto9(),
            title = "Auto-9 Collector's Edition",
            description = "Clear the game without using the Auto-9",
            points = 25
        )
        achievement(id = 65662, trigger = triggerClearGameNoContinueExtraLife(),
            title = "Sweet, Sweet Revenge",
            description = "Clear the game with an extra life and without using a continue",
            points = 25
        )
    // Various
        achievement(id = 41764, trigger = triggerContinueStartCheat(),
            title = "Manual Override",
            description = "Encourage RoboCop to bypass the three-continue limit by repeatedly pressing Start on the Game Over screen",
            points = 1
        )
        achievement(id = 41762, trigger = triggerSecretPassage(),
            title = "Infrared Vision Activated",
            description = "In \"City Hall\", find the secret passage",
            points = 1
        )
        achievement(id = 65655, trigger = triggerDestroySpikeWall(),
            title = "Glorified Punching Bag",
            description = "In \"City Hall\", destroy the spiked wall",
            points = 5
        )
        achievement(id = 65656, trigger = triggerKillKnifeTrowingGuy(),
            title = "Inhuman Reaction Time",
            description = "In \"Steelworks\", kill the knife-wielding thug before he throws it",
            points = 10
        )
        achievement(id = 41763, trigger = triggerCobraGunBullets(6),
            title = "Bullet by Bullet...",
            description = "Acquire full ammunition for your Cobra Gun",
            points = 5
        )
// #endsection Achievements

// #section Rich Presence
    gunLookup = {
        GUN_AUTO_9: "Auto-9 Gun",
        GUN_MACHINE: "Machine Gun",
        GUN_COBRA: "Cobra Gun"
    }
    
    // Stage 2 • Machine Gun • 32% Time • 22% Power • Score 000140 
    rich_presence_conditional_display(
        gameState() > 0x07 
        && gameState() != GAME_STATE_GAME_OVER
        && damage() != DAMAGE_MAX
        && timer() != TIMER_MAX,

        "Stage {0} • Power {2}% • {3} • Score {4}",
        rich_presence_value("Stage", stage()+1),
        rich_presence_value("Time", (TIMER_MAX-timer())*100 / TIMER_MAX),
        rich_presence_value("Health", (DAMAGE_MAX-damage())*100 / DAMAGE_MAX),
        rich_presence_lookup("Weapon", gun(), gunLookup, "Unknown"),
        rich_presence_macro("Score", score())
    )

    // Stage 3 • Game Over • Score 000140
    rich_presence_conditional_display(
        gameState() > 0x07 
        && (
            gameState() == GAME_STATE_GAME_OVER
            || damage() == DAMAGE_MAX
            || timer() == TIMER_MAX
        ),

        "Stage {0} • Game Over • Score {1}",
        rich_presence_value("Stage", stage()+1),
        rich_presence_macro("Score", score())
    )

    rich_presence_display("In Attract Mode")
// #endsection Rich Presence

// #section Leaderboards
    leaderboard(
        id = 4282,
        title = "Hi Score",
        description = "Beat the game with most points",
        start = 
            score() > 0
            && prev(gameState()) != GAME_STATE_GAME_ENDING
            && gameState() == GAME_STATE_GAME_ENDING
            ,
        cancel = always_false(),
        submit = always_true(),
        value = score(),
        format = "POINTS"
    )
// #endsection Leaderboards