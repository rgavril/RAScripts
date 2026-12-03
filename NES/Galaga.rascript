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
    function scorePlayer1() => byte(0x00e5)*10 + byte(0x00e4)*100 + byte(0x00e3)*1000 + byte(0x00e2)*10000 + byte(0x00e1)*100000 + byte(0x00e0)*1000000
    function scorePlayer2() => byte(0x00ed)*10 + byte(0x00ec)*100 + byte(0x00eb)*1000 + byte(0x00ea)*10000 + byte(0x00e9)*100000 + byte(0x00e8)*1000000
    function totalHits() => byte(0x04ad)*100 + byte(0x04ae)*10 + byte(0x04af)
    function totalShots() => byte(0x04a5)*100 + byte(0x04a6)*10 + byte(0x04a7)
    function bullet1State() => bit7(0x02e0)
    function bullet2State() => bit7(0x02e8)
    function lives() => byte(0x0487)
    function lifeLostFlag() => byte(0x007b)
        LIFE_LOST_INACTIVE = 0x00
        LIFE_LOST_DAMAGE = 0x01
        LIFE_LOST_CAPTURE = 0x02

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

    function triggerScore(score) {
        return
            mainMenuHidden() == TRUE &&
            userPlaying() == TRUE &&
            prev(activePlayer()) == activePlayer() && 
            (
                (activePlayer() == 1 &&prev(scorePlayer1()) < score && scorePlayer1() >= score) ||
                (activePlayer() == 2 && prev(scorePlayer2()) < score && scorePlayer2() >= score)
            )
    }

    function triggerNoMiss() {
        return
            mainMenuHidden() == TRUE &&
            userPlaying() == TRUE &&
            prev(activePlayer()) == activePlayer() &&
            (totalHits() + 2) == (totalShots() + bullet1State() + bullet2State()) &&
            prev(stage()) == 1 && trigger_when(stage() == 2)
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

    achievement(
        id = 10069,
        title = "Default Score Clear",
        description = "Get a hi-score higher than the default hi-score.",
        points = 5,
        trigger = triggerScore(30000)
    )

    achievement(
        id = 10070,
        title = "Space's Scariest Sharpshooter",
        description = "Get to the second level without missing any shots.",
        points = 25,
        trigger = triggerNoMiss()
    )
// #endregion Achievements

// #region Rich Presence
    rich_presence_conditional_display(
        mainMenuHidden() == TRUE && userPlaying() == TRUE && activePlayer() == 1,
        "Player 1 · Stage {0} · {1} Lives · Score {2}",
        rich_presence_value("Stage", stage()),
        rich_presence_value("Lives", lives()),
        rich_presence_macro("Score", scorePlayer1())
    //    rich_presence_lookup("Weapon", capturedShipState(), {CAPTURED_SHIP_DOUBLE: "Double"}, "Single")
    )

    rich_presence_conditional_display(
        mainMenuHidden() == TRUE && userPlaying() == TRUE && activePlayer() == 2,
        "Player 2 · Stage {0} · {1} Lives · Score {2}",
        rich_presence_value("Stage", stage()),
        rich_presence_value("Lives", lives()),
        rich_presence_macro("Score", scorePlayer2())
    //  rich_presence_lookup("Weapon", capturedShipState(), {CAPTURED_SHIP_DOUBLE: "Double"}, "Single")
    )

    rich_presence_display(
        "In Main Menu"
    )
// #endregion Rich Presence

// #region Leaderboards
    leaderboard(
        id = 310,
        title = "Hi-Score",
        description = "Get the highest score possible.",
        format = "SCORE",
        start = 
            mainMenuHidden() == TRUE 
            && userPlaying() == TRUE
            && prev(activePlayer()) == activePlayer()
            && lives() == 0
            && prev(lifeLostFlag()) == LIFE_LOST_INACTIVE && lifeLostFlag() != LIFE_LOST_INACTIVE
            ,
        cancel = always_false(),
        submit = always_true(),
        value = 
            max_of(
                measured(scorePlayer1(), activePlayer() == 1),
                measured(scorePlayer2(), activePlayer() == 2)
            )
    )
// #endregion Leaderboards