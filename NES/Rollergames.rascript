// Rollergames (NES)
// #ID = 1925

// #region Memory Locations
    function lives() => byte(0x0032)
    function team() => byte(0x0035)
        TEAM_TBIRD = 0x00
        TEAM_HOT_FLASH = 0x01
        TEAM_ROCKERS = 0x02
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
    function gameState() => byte(0x0018)
        GAME_STATE_BOOT = 0x00
        GAME_STATE_MAIN_MENU = 0x01
        GAME_STATE_GAME_START = 0x03
        GAME_STATE_SUBSTAGE_START = 0x04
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

    function triggerTeamClear(teamId) {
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
// #endregion Triggers

// #region Achievements
    // Progressions
        achievement(id = 29873, trigger = triggerClearStage(STAGE_1_2),
            title = "Downtown",
            description = "Finish Stage 1",
            points = 10,
            type = "progression"
        )
        achievement(id = 29874, trigger = triggerClearStage(STAGE_2),
            title = "The Night Highway",
            description = "Finish Stage 2",
            points = 10,
            type = "progression"
        )
        achievement(id = 29872, trigger = triggerClearStage(STAGE_3_2),
            title = "Automobile Pressing Plant",
            description = "Finish Stage 3",
            points = 10,
            type = "progression"
        )
        achievement(id = 29875, trigger = triggerClearStage(STAGE_4),
            title = "The Regional Freeway",
            description = "Finish Stage 4",
            points = 10,
            type = "progression"
        )
        achievement(id = 29876, trigger = triggerClearStage(STAGE_5_2),
            title = "The Jungle River",
            description = "Finish Stage 5",
            points = 10,
            type = "progression"
        )
        achievement(id = 29877, trigger = triggerClearStage(STAGE_6_4),
            title = "Roller Skating Heroes",
            description = "Complete the game",
            points = 25,
            type = "win_condition"
        )

    // Score
        achievement(id = 29878, trigger = triggerScore(100000),
            title = "Skating Parvemue",
            description = "Score at least 100000 points",
            points = 10
        )

    // Team Game Clears
        achievement(id = 29879, trigger = triggerTeamClear(TEAM_TBIRD),
            title = "The IceBox",
            description = "Walktrough the game choosing T-Birds for every stage",
            points = 10
        )
        achievement(id = 29880, trigger = triggerTeamClear(TEAM_HOT_FLASH),
            title = "The Rolling Thunder",
            description = "Walktrough the game choosing Hot Flash for every stage",
            points = 10
        )
        achievement(id = 29881, trigger = triggerTeamClear(TEAM_HOT_FLASH),
            title = "The California Kid",
            description = "Walktrough the game choosing Rockers for every stage",
            points = 10
        )
// #endregion Achievements