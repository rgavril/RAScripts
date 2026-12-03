// Galaga (NES)
// #ID = 1701

// #region Memory Addresses
    TRUE = 0x01
    FALSE = 0x00

    function mainMenuHidden() => bit1(0x0040)
    function activePlayer() => byte(0x0061)
    function userPlaying() => byte(0x0062)
    function stage() => byte(0x0483)
    function bonusStageHits() => byte(0x00c4)
    function capturedShipState() => byte(0x0079)
        CAPTURED_SHIP_NONE = 0x00
        CAPTURED_SHIP_DOUBLE = 0x01
        CAPTURED_SHIP_TRACTED = 0x02
        CAPTURED_SHIP_FLY_UP = 0x03
        CAPTURER_SHIP_ON_GALAGA = 0x04
        CAPTURED_SHIP_RECOVERED = 0x05
        CAPTURED_SHIP_FLY_DOWN = 0x06
// #endregion Memory Addresses

// #region Triggers
    function triggerStageClear(level) {
        return
            mainMenuHidden() == TRUE &&
            userPlaying() == TRUE &&
            prev(activePlayer()) == activePlayer() &&
            prev(stage()) == level && stage() == level + 1
    }

    function triggerPerfectBonusStage(stage) {
        return
            mainMenuHidden() == TRUE &&
            userPlaying() == TRUE &&
            prev(activePlayer()) == activePlayer() &&
            stage() == stage &&
            prev(bonusStageHits()) < 40 && bonusStageHits() == 40
    }

    function triggerShipTaken() {
        return
            mainMenuHidden() == TRUE &&
            userPlaying() == TRUE &&
            prev(activePlayer()) == activePlayer() &&
            prev(capturedShipState()) == CAPTURED_SHIP_TRACTED && capturedShipState() == CAPTURED_SHIP_FLY_UP
    }

    function triggerShipRecover() {
        return
            mainMenuHidden() == TRUE &&
            userPlaying() == TRUE &&
            prev(activePlayer()) == activePlayer() &&
            prev(capturedShipState()) == CAPTURED_SHIP_FLY_DOWN && capturedShipState() == CAPTURED_SHIP_DOUBLE
    }
// #endregion Triggers


// #region Achievements
    // #region Progressions 
        achievement(
            id = 10055,
            title = "Novice Galaxy Defender",
            description = "Reach level 5.",
            points = 5,
            type = "progression",
            trigger = triggerStageClear(4)
        )

        achievement(
            id = 10056,
            title = "Advanced Galaxy Defender",
            description = "Reach level 10.",
            points = 10,
            type = "progression",
            trigger = triggerStageClear(9)
        )

        achievement(
            id = 10057,
            title = "Expert Galaxy Defender",
            description = "Reach level 20.",
            points = 25,
            type = "progression",
            trigger = triggerStageClear(19)
        )

        achievement(
            id = 10058,
            title = "Galaxy's Legendary Defender",
            description = "Reach level 30.",
            points = 50,
            type = "win_condition",
            trigger = triggerStageClear(29)
        )
    // #endregion Progressions


    // #region Perfect Bonus
        achievement(
            id = 10059,
            title = "Perfect Pilot I: Stage 3",
            description = "Get a perfect on Stage 3.",
            points = 10,
            trigger = triggerPerfectBonusStage(3)
        )

        achievement(
            id = 10060,
            title = "Perfect Pilot II: Stage 7",
            description = "Get a perfect on Stage 7.",
            points = 25,
            trigger = triggerPerfectBonusStage(7)
        )

        achievement(
            id = 10061,
            title = "Perfect Pilot III: Stage 11",
            description = "Get a perfect on Stage 11.",
            points = 25,
            trigger = triggerPerfectBonusStage(11)
        )

        achievement(
            id = 10062,
            title = "Perfect Pilot IV: Stage 15",
            description = "Get a perfect on Stage 15.",
            points = 25,
            trigger = triggerPerfectBonusStage(15)
        )

        achievement(
            id = 10063,
            title = "Perfect Pilot V: Stage 19",
            description = "Get a perfect on Stage 19.",
            points = 50,
            trigger = triggerPerfectBonusStage(19)
        )

        achievement(
            id = 10064,
            title = "Perfect Pilot VI: Stage 23",
            description = "Get a perfect on Stage 23.",
            points = 50,
            trigger = triggerPerfectBonusStage(23)
        )

        achievement(
            id = 10065,
            title = "Perfect Pilot VII: Stage 27",
            description = "Get a perfect on Stage 27.",
            points = 50,
            trigger = triggerPerfectBonusStage(27)
        )

        achievement(
            id = 10066,
            title = "Perfect Pilot VIII: Stage 31",
            description = "Get a perfect on Stage 31.",
            points = 50,
            trigger = triggerPerfectBonusStage(31)
        )
    // #endregion Perfect Bonus

        achievement(
            id = 10067,
            title = "Small Tiny Miniscule Mishap",
            description = "Get one of your ships captured by the enemy.",
            points = 1,
            trigger = triggerShipTaken()
        )

    achievement(
        id = 10068,
        title = "Double the Fire!",
        description = "Save a captured ship and double your firepower.",
        points = 4,
        trigger = triggerShipRecover()
    )
// #endregion Achievements