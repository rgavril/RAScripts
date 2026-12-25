// Rollergames (NES)
// #ID = 1925

// #region Memory Locations
    function lives() => byte(0x0032)
    function health() => byte(0x04ce)
    function stageFightCount() => byte(0x0076)
    function fightProgress() => byte(0x0078)
    function team() => byte(0x0035)
        TEAM_TBIRD = 0x00
        TEAM_HOT_FLASH = 0x01
        TEAM_ROCKERS = 0x02
    function specialAttacksLeft() => byte(0x0094)
    function score() => 
        low4(0x007e5)*100 + high4(0x007e5)*1000 +
        low4(0x007e6)*10000 + high4(0x007e6)*100000 +
        low4(0x007e7)*1000000 + high4(0x007e7)*10000000
    function stage() => byte(0x0030)
        STAGE_1_1 = 0x00
        STAGE_1_2 = 0x01
        STAGE_2 = 0x02
        STAGE_3_1 = 0x03
        STAGE_3_2 = 0x04
        STAGE_4 = 0x05
        STAGE_5_1 = 0x06
        STAGE_5_2 = 0x07
        STAGE_6_1 = 0x08
        STAGE_6_2 = 0x09
        STAGE_6_3 = 0x0a
        STAGE_6_4 = 0x0b
        STAGE_ENDING = 0x0c
    function stageLocation() => word(0x0060)
    function gameState() => byte(0x0018)
        GAME_STATE_BOOT = 0x00
        GAME_STATE_MAIN_MENU = 0x01
        GAME_STATE_GAME_START = 0x03
        GAME_STATE_STAGE_START = 0x04
        GAME_STATE_GAMEPLAY_NORMAL = 0x05
        GAME_STATE_GAMEPLAY_FIGHTING = 0x06
        GAME_STATE_GAMEPLAY_AUTOSCROLL = 0x07
        GAME_STATE_LIFE_LOST = 0x08
        GAME_STATE_STAGE_COMPLETED = 0x09
        GAME_STATE_END_CREDITS = 0x0a
        GAME_STATE_BOOT_CREDITS = 0x0b
// #endregion Memory Locations

// #region Triggers
    function triggerClearStage(stageId) {
        return
            stage() == stageId
            && prev(gameState()) != GAME_STATE_STAGE_COMPLETED
            && gameState() == GAME_STATE_STAGE_COMPLETED
    }

    function triggerScore(targetScore) {
        return
            lives() >= 0
            && prev(score()) < targetScore
            && score() >= targetScore
    }

    function triggerGameTeam(teamId) {
        startConditions = 
            stage() == STAGE_1_1 &&
            prev(gameState()) != GAME_STATE_GAMEPLAY_NORMAL &&
            gameState() == GAME_STATE_GAMEPLAY_NORMAL

        cancelConditions = 
            never(gameState() == GAME_STATE_GAMEPLAY_NORMAL && team() != teamId)
            && never(gameState() == GAME_STATE_GAMEPLAY_AUTOSCROLL && team() != teamId)
            && never(gameState() == GAME_STATE_GAMEPLAY_FIGHTING && team() != teamId)

        targetConditions =
            stage() == STAGE_6_4
            && prev(gameState()) != GAME_STATE_STAGE_COMPLETED
            && gameState() == GAME_STATE_STAGE_COMPLETED

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerGameNoContinues() {
        startConditions = 
            prev(gameState()) == GAME_STATE_MAIN_MENU
            && gameState() == GAME_STATE_GAME_START

        cancelConditions =
            never(
                gameState() == GAME_STATE_LIFE_LOST
                && lives() == 0
            )

        targetConditions = 
            stage() == STAGE_6_4
            && prev(gameState()) != GAME_STATE_STAGE_COMPLETED
            && gameState() == GAME_STATE_STAGE_COMPLETED

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerGameNoSpecial() {
        startConditions = 
            stage() == STAGE_1_1 &&
            prev(gameState()) != GAME_STATE_GAMEPLAY_NORMAL &&
            gameState() == GAME_STATE_GAMEPLAY_NORMAL

        cancelConditions = 
            never(
                gameState() == GAME_STATE_GAMEPLAY_FIGHTING
                && specialAttacksLeft() != 3
            )

        targetConditions =
            stage() == STAGE_6_4
            && prev(gameState()) != GAME_STATE_STAGE_COMPLETED
            && gameState() == GAME_STATE_STAGE_COMPLETED

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerDamagelessSkating(stageId) {
        startConditions =
            prev(gameState()) == GAME_STATE_STAGE_START
            && (
                gameState() == GAME_STATE_GAMEPLAY_NORMAL ||
                gameState() == GAME_STATE_GAMEPLAY_AUTOSCROLL
            )

        cancelConditions =
            never(
                stage() != stageId
                && prev(stage()) != stageId
            )
            && never(
                prev(health()) > health()
                && (
                    gameState() == GAME_STATE_GAMEPLAY_NORMAL
                    ||
                    gameState() == GAME_STATE_GAMEPLAY_AUTOSCROLL
                )
            )

        targetConditions =
            prev(stage()) == stageId
            && stage() == stageId + 1

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerDeathlessStages(startStageId, endStageId) {
        startConditions =
            stage() == startStageId
            && prev(gameState()) == GAME_STATE_STAGE_START
            && (
                gameState() == GAME_STATE_GAMEPLAY_NORMAL ||
                gameState() == GAME_STATE_GAMEPLAY_AUTOSCROLL
            )
        
        cancelConditions = 
            never(gameState() == GAME_STATE_LIFE_LOST)

        targetConditions =
            prev(stage()) == endStageId
            && stage() == endStageId + 1

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerDamagelessBossFight(stageId) {
        bossFightNumber = {
            STAGE_1_2: 0x01,
            STAGE_3_2: 0x02,
            STAGE_5_2: 0x01,
            STAGE_6_4: 0x01
        }

        startConditions = 
            stageFightCount() == bossFightNumber[stageId]
            && prev(fightProgress()) > 0x00
            && fightProgress() == 0x00

        cancelConditions = 
            never(stage() != stageId)
            && never(prev(health()) > health())

        targetConditions =
            prev(gameState()) != GAME_STATE_STAGE_COMPLETED
            && gameState() == GAME_STATE_STAGE_COMPLETED

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerDamagelessBeforeCheckpoint(stageId, checkpointId) {
        startConditions =
            prev(gameState()) == GAME_STATE_STAGE_START
            && (
                gameState() == GAME_STATE_GAMEPLAY_NORMAL ||
                gameState() == GAME_STATE_GAMEPLAY_AUTOSCROLL
            )

        cancelConditions = 
            never(stage() != stageId)
            && never(prev(health()) > health())

        targetConditions = 
            prev(stageLocation()) != checkpointId
            && stageLocation() == checkpointId

        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }

    function triggerDamagelessAfterCheckpoint(stageId, checkpointId) {
        startConditions =
            prev(stageLocation()) != checkpointId
            && stageLocation() == checkpointId
        
        cancelConditions = 
            never(stage() != stageId)
            && never(prev(health()) > health())

        targetConditions = 
            prev(gameState()) != GAME_STATE_STAGE_COMPLETED
            && gameState() == GAME_STATE_STAGE_COMPLETED
    
        return once(startConditions) && cancelConditions && trigger_when(targetConditions)
    }
// #endregion Triggers

// #region Achievements
    // Progressions
        achievement(id = 29873, trigger = triggerClearStage(STAGE_1_2),
            title = "Downtown",
            description = "Complete Stage 1",
            points = 10,
            type = "progression"
        )
        achievement(id = 29874, trigger = triggerClearStage(STAGE_2),
            title = "The Night Highway",
            description = "Complete Stage 2",
            points = 10,
            type = "progression"
        )
        achievement(id = 29872, trigger = triggerClearStage(STAGE_3_2),
            title = "Automobile Pressing Plant",
            description = "Complete Stage 3",
            points = 10,
            type = "progression"
        )
        achievement(id = 29875, trigger = triggerClearStage(STAGE_4),
            title = "The Regional Freeway",
            description = "Complete Stage 4",
            points = 10,
            type = "progression"
        )
        achievement(id = 29876, trigger = triggerClearStage(STAGE_5_2),
            title = "The Jungle River",
            description = "Complete Stage 5",
            points = 10,
            type = "progression"
        )
        achievement(id = 29877, trigger = triggerClearStage(STAGE_6_4),
            title = "Roller Skating Heroes",
            description = "Complete Stage 6 and finish the game",
            points = 25,
            type = "win_condition"
        )

    // Score
        achievement(id = 29878, trigger = triggerScore(100000),
            title = "Skating Parvemue",
            description = "Score at least 100,000 points",
            points = 10
        )

    // Team Game Clears
        achievement(id = 29879, trigger = triggerGameTeam(TEAM_TBIRD),
            title = "The IceBox",
            description = "Walktrough the game choosing T-Birds for every stage",
            points = 10
        )
        achievement(id = 29880, trigger = triggerGameTeam(TEAM_HOT_FLASH),
            title = "The Rolling Thunder",
            description = "Walktrough the game choosing Hot Flash for every stage",
            points = 10
        )
        achievement(id = 29881, trigger = triggerGameTeam(TEAM_HOT_FLASH),
            title = "The California Kid",
            description = "Walktrough the game choosing Rockers for every stage",
            points = 10
        )
    
    // No Special Attack Game Clear
        achievement(id = 29882, trigger = triggerGameNoSpecial(),
            title = "No Tricks Are Allowed",
            description = "Complete the game without using the special attacks",
            points = 25
        )

    // Damageless Bosses
        achievement(id = 29883, trigger = triggerDamagelessBossFight(STAGE_1_2),
            title = "Bad Attitude",
            description = "Defeat the main force of Bad Attitude gang without being damaged",
            points = 10
        )
        achievement(id = 29885, trigger = triggerDamagelessBossFight(STAGE_3_2),
            title = "Maniacs",
            description = "Defeat the main force of Maniacs gang without being damaged",
            points = 10
        )
        achievement(id = 29887, trigger = triggerDamagelessBossFight(STAGE_5_2),
            title = "Violators",
            description = "Defeat the main force of Violators gang without being damaged",
            points = 10
        )
        achievement(id = 29888, trigger = triggerDamagelessBossFight(STAGE_6_4),
            title = "The V.I.P.E.R.",
            description = "Defeat the V.I.P.E.R. without being damaged",
            points = 10
        )
    // Damageless Skating Stages
        achievement(id = 29889, trigger = triggerDamagelessSkating(STAGE_1_1),
            title = "Flawless Skating 1-1",
            description = "Run through Stage 1-1 without being damaged, fights excluded",
            points = 10
        )
        achievement(id = 29890, trigger = triggerDamagelessSkating(STAGE_1_2),
            title = "Flawless Skating 1-2",
            description = "Run through Stage 1-2 without being damaged, fights excluded",
            points = 10
        )
        achievement(id = 29891, trigger = triggerDamagelessSkating(STAGE_3_1),
            title = "Flawless Skating 3-1",
            description = "Run through Stage 3-1 without being damaged, fights excluded",
            points = 10
        )
        achievement(id = 29892, trigger = triggerDamagelessSkating(STAGE_3_2),
            title = "Flawless Skating 3-2",
            description = "Run through Stage 3-2 without being damaged, fights excluded",
            points = 10
        )
        achievement(id = 29893, trigger = triggerDamagelessSkating(STAGE_5_1),
            title = "Flawless Skating 5-1",
            description = "Run through Stage 5-1 without being damaged, fights excluded",
            points = 10
        )
        achievement(id = 29894, trigger = triggerDamagelessSkating(STAGE_5_2),
            title = "Flawless Skating 5-2",
            description = "Run through Stage 5-2 without being damaged, fights excluded",
            points = 10
        )
        achievement(id = 29895, trigger = triggerDamagelessSkating(STAGE_6_1),
            title = "Flawless Skating 6-1",
            description = "Run through Stage 6-1 without being damaged, fights excluded",
            points = 25
        )
        achievement(id = 29896, trigger = triggerDamagelessSkating(STAGE_6_2),
            title = "Flawless Skating 6-2",
            description = "Run through Stage 6-2 without being damaged, fights excluded",
            points = 25
        )
        achievement(id = 29899, trigger = triggerDamagelessSkating(STAGE_6_3),
            title = "Flawless Skating 6-3",
            description = "Reach the exit on Stage 6-3 without being damaged",
            points = 25
        )
    // Deathless Stages
        achievement(id = 32080, trigger = triggerDeathlessStages(STAGE_1_1, STAGE_1_2),
            title = "Attitude Tamed",
            description = "Finish Stage 1 without losing a life",
            points = 10
        )
        achievement(id = 32081, trigger = triggerDeathlessStages(STAGE_3_1, STAGE_3_2),
            title = "Mania Suppressed",
            description = "Finish Stage 3 without losing a life",
            points = 10
        )
        achievement(id = 32082, trigger = triggerDeathlessStages(STAGE_5_1, STAGE_5_2),
            title = "Violation Interrupted",
            description = "Finish Stage 5 without losing a life",
            points = 25
        )
        achievement(id = 29901, trigger = triggerDeathlessStages(STAGE_6_1, STAGE_6_4),
            title = "The Action Is Real Not Only from TV",
            description = "Finish Stage 6 without losing a life",
            points = 25
        )
    // No Continue Challenge
        achievement(id = 29900, trigger = triggerGameNoContinues(),
            title = "Road to the Championship",
            description = "Complete the game without using continues",
            points = 50
        )
    // Damegeless Sections
        achievement(id = 29897, trigger = triggerDamagelessBeforeCheckpoint(STAGE_2, 0x3407),
            title = "Urban Course Survival",
            description = "Reach the Combat Copter on Stage 2 without being damaged",
            points = 10
        )
        achievement(id = 29884, trigger = triggerDamagelessAfterCheckpoint(STAGE_2, 0x3407),
            title = "Combat Copter",
            description = "Get trough the strike of Combat Copter without being damaged",
            points = 10
        )
        achievement(id = 29898, trigger = triggerDamagelessBeforeCheckpoint(STAGE_4, 0x3307),
            title = "Country Course Survival",
            description = "Reach the Muck Truck on Stage 4 without being damaged",
            points = 10
        )
        achievement(id = 29886, trigger = triggerDamagelessAfterCheckpoint(STAGE_4, 0x3307),
            title = "Muck Truck",
            description = "Get trough the strike of Muck Truck without being damaged",
            points = 25
        )
// #endregion Achievements

// #region Rich Presence
    stageLookup = {
        STAGE_1_1: "Stage 1",
        STAGE_1_2: "Stage 1",
        STAGE_2: "Stage 2",
        STAGE_3_1: "Stage 3",
        STAGE_3_2: "Stage 3",
        STAGE_4: "Stage 4",
        STAGE_5_1: "Stage 5",
        STAGE_5_2: "Stage 5",
        STAGE_6_1: "Stage 6",
        STAGE_6_2: "Stage 6",
        STAGE_6_3: "Stage 6",
        STAGE_6_4: "Stage 6",
        STAGE_ENDING: "End Credits"
    }

    teamLookup = {
        TEAM_HOT_FLASH: "Hot Flash",
        TEAM_ROCKERS: "Rockers",
        TEAM_TBIRD: "T-Birds"
    }

    rich_presence_conditional_display(
        gameState() != GAME_STATE_MAIN_MENU
        && gameState() != GAME_STATE_BOOT
        && gameState() != GAME_STATE_BOOT_CREDITS,
        "{1} • Team {0} • {2} Lives • Score {3}",
        rich_presence_lookup("Team", team(), teamLookup, "Unknown"),
        rich_presence_lookup("Stage", stage(), stageLookup, "Unknown Stage"),
        rich_presence_value("Lives", lives()),
        rich_presence_macro("Score", score())
    )

    rich_presence_display("In Main Menu")
// #endregion Rich Presence

// #region Leaderboard
    leaderboard(
        title = "High Score",
        description = "Get the highest score possible",
        start = 
            lives() == 1
            && prev(gameState()) != GAME_STATE_LIFE_LOST
            && gameState() == GAME_STATE_LIFE_LOST,
        cancel = always_false(),
        submit = always_true(),
        value = score(),
        format = "POINTS"
    )
// #endregion Leaderboard