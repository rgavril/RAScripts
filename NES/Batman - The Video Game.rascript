// Batman: The Video Game
// #ID = 1458

// #region Memory Addresses
    TRUE = 0x01
    FALSE = 0x00
    
    function gameStarted() => byte(0x00b6)
    function score() => word(0x00bb) * 100
    function lives() => byte(0x00be)
    function boss52Beaten() => bit7(0x0076)
    function weapon() => high4(0x00a6)
        WEAPON_PUNCH = 0x00
    function stage() => byte(0x0088)
        STAGE_1_1 = 0x00
        STAGE_1_2 = 0x02
        STAGE_1_3 = 0x04
        STAGE_2_1 = 0x06
        STAGE_2_2 = 0x08
        STAGE_2_3 = 0x0a
        STAGE_2_4 = 0x0c
        STAGE_3_1 = 0x0e
        STAGE_3_2 = 0x10
        STAGE_3_3 = 0x12
        STAGE_3_4 = 0x14
        STAGE_4_1 = 0x16
        STAGE_4_2 = 0x18
        STAGE_4_3 = 0x1a
        STAGE_4_4 = 0x1c
        STAGE_5_1 = 0x1e
        STAGE_5_2 = 0x20
        STAGE_5_3 = 0x22
        STAGE_ENDING = 0x24
// #endregion Memory Addresses

// #region Triggers
    function triggerCollectBonuses(quantity) {
        return
            gameStarted() == TRUE
            && measured(
                repeated(quantity,
                    score() == prev(score()) + 1000
                ),
                when = gameStarted() == TRUE
            )
            && never(lives() == 0xff)
    }

    function triggerClearStateWeaponless(stageNumber) {
        startConditions =
            // once(
            //     stage() == STAGE_5_1
            //     && prev(stage()) != STAGE_4_3
            // )
            tally(1,
                // Came from a different stage
                    stage() == STAGE_5_1
                    && prev(stage()) != STAGE_5_1,
                // Start of new life
                    stage() == STAGE_5_1
                    && boss52Beaten() == FALSE
                    && lives() != 0
                    && lives() < prev(lives())
            )
        
        cancelConditions =
            never(gameStarted() != TRUE)
            && never(weapon() != WEAPON_PUNCH)

        targetConditions =
            prev(stage()) == STAGE_5_3
            && stage() == STAGE_ENDING

        return startConditions && trigger_when(targetConditions) && cancelConditions
    }
// #endregion Triggers

// #region Achivements
    achievement(id = 18578, trigger = triggerClearStateWeaponless(5),
        title = "Caped Crusader V",
        description = "Complete Stage 5 without using any Batweapons",
        points = 25
    )

    achievement(id = 29553, trigger = triggerCollectBonuses(100),
        title = "Bat Credit Card",
        description = "Collect 100 bonus items in a single game",
        points = 5
    )
// #endregion Achievements