// Pacman (NES)
// #ID = 1491

// #region Memory Addresses
    function activePlayer() => byte(0x0046)+1
    function attractMode() => byte(0x0048)
        ATTRACT_MODE_ON = 0xff
        ATTRACT_MODE_OFF = 0x00
    function gameState() => byte(0x003f)
        GAME_STATE_LEVEL_COMPLETED = 0x0c
    function level() => byte(0x0068) + 1
    function lives() => byte(0x0067)
    function score() => byte(0x0070)*10 + byte(0x0071)*100 + byte(0x0072)*1000 + byte(0x0073)*10000 + byte(0x0074)*100000
    function remainingPellets() => byte(0x006a)

    function fruitSprite() => byte(0x0037)
        FRUIT_CHERRY = 0x24
        FRUIT_CHERRY_POINTS = 0x2c
    function powerPelletTimeout() => byte(0x0089)
        POWER_PELLET_TIMEOUT_INACTIVE = 0xff
    function powerPelletBonus() => byte(0x00d9)
        POWER_PELLET_BONUS_0 = 0x00
        POWER_PELLET_BONUS_200 = 0x01
        POWER_PELLET_BONUS_400 = 0x02
        POWER_PELLET_BONUS_800 = 0x03
        POWER_PELLET_BONUS_1600 = 0x04
// #endregion Memory Addresses

// #region Frames
    function framePlayerGameOvered() {
        return
            prev(lives()) == 1 && lives() == 0
    }
// #endregion Frames

// #region Triggers
    function triggerRoundCleared(round) {
        return
            attractMode() == ATTRACT_MODE_OFF && 
            level() == round &&
            prev(gameState()) != GAME_STATE_LEVEL_COMPLETED &&
            gameState() == GAME_STATE_LEVEL_COMPLETED
    }

    function triggerScore(targetScore) {
        return
            attractMode() == ATTRACT_MODE_OFF &&
            prev(score()) < targetScore &&
            score() >= targetScore
    }

    function triggerTwoCherries() {
        return
            never(attractMode() == ATTRACT_MODE_ON) &&(
            (
                unless(activePlayer() != 1) && 
                tally(2, prev(fruitSprite()) == FRUIT_CHERRY && fruitSprite() == FRUIT_CHERRY_POINTS)
            ) || (
                unless(activePlayer() != 2) &&
                tally(2, prev(fruitSprite()) == FRUIT_CHERRY && fruitSprite() == FRUIT_CHERRY_POINTS)
            )
            )
    }

    function triggerMaxGhostBonus() {
        return
            attractMode() == ATTRACT_MODE_OFF &&
            prev(powerPelletBonus()) != POWER_PELLET_BONUS_800 &&
            powerPelletBonus() == POWER_PELLET_BONUS_1600
    }

    function triggerNoPowerPellets() {
        startConditions =
            once(remainingPellets() == 192)

        cancelConditions =
            never(attractMode() == ATTRACT_MODE_ON) &&
            never(powerPelletTimeout() != POWER_PELLET_TIMEOUT_INACTIVE)

        targetConditions =
            prev(remainingPellets()) == 5 &&
            remainingPellets() == 4

        return startConditions && cancelConditions && targetConditions
    }
// #endregion Triggers

// #region Achievements
    // #region Progressions
        achievement(
            id = 6720,
            title = "Narrow Escape",
            description = "Clear Round 2",
            points = 5,
            trigger = triggerRoundCleared(2),
            type = "progression"
        )

        achievement(
            id = 6721,
            title = "What a Ripoff",
            description = "Clear Round 5",
            points = 10,
            trigger = triggerRoundCleared(5),
            type = "progression"
        )

        achievement(
            id = 6723,
            title = "Pac-Man Fever",
            description = "Clear Round 8",
            points = 10,
            trigger = triggerRoundCleared(8),
            type = "progression"
        )

        achievement(
            id = 6722,
            title = "Embarrassing My Enemy",
            description = "Clear Round 9",
            points = 10,
            trigger = triggerRoundCleared(9),
            type = "progression"
        )

        achievement(
            id = 7235,
            title = "I've Seen That Already",
            description = "Clear Round 13",
            points = 25,
            trigger = triggerRoundCleared(13),
            type = "progression"
        )

        achievement(
            id = 7236,
            title = "Getting Bored",
            description = "Clear Round 17",
            points = 25,
            trigger = triggerRoundCleared(17),
            type = "progression"
        )

        achievement(
            id = 7237,
            title = "Keeper of the Ninth Key",
            description = "Clear Round 20",
            points = 25,
            trigger = triggerRoundCleared(20),
            type = "win_condition"
        )
    // #endregion Progressions

    // #region Score Achievements
        achievement(
            id = 6718,
            title = "Eating to the Top",
            description = "Beat the initial high score of 10,000 points",
            points = 5,
            trigger = triggerScore(10000)
        )

        achievement(
            id = 6719,
            title = "No Extra Life for You",
            description = "Score 20,000 points",
            points = 5,
            trigger = triggerScore(20000)
        )
    // #endregion Score Achievements

    achievement(
        id = 6717,
        title = "Cherry Cherry Lady",
        description = "Eat a cherry twice",
        points = 5,
        trigger = triggerTwoCherries()
    )

    achievement(
        id = 48000,
        title = "Eat All Ghosts!",
        description = "Eat a Power Pellet, then eat every ghost before it runs out",
        points = 10,
        trigger = triggerMaxGhostBonus()
    )

    achievement(
        id = 6724,
        title = "Refuse, Resist",
        description = "Eat every pellet in a maze except for the Power Pellets",
        points = 5,
        trigger = triggerNoPowerPellets()
    )
// #endregion Achievements

// #region Leaderboards
    // Leaderboard : High Score
    leaderboard(
        id = 2042,
        title = "Hi-Score",
        description = "Score the highest score!",
        format = "SCORE",
        start =
            attractMode() == ATTRACT_MODE_OFF &&
            prev(lives()) == 1 && lives() == 0
            ,
        cancel =
            always_false(),
        submit = 
           always_true(),
        value =
            score()
    )
// #endregion Leaderboards

// #region RichPresence
    rich_presence_conditional_display(
        attractMode() == ATTRACT_MODE_OFF,
        "Player {0} • Maze {1} • Lives {2} • Score {3}",
        rich_presence_value("Player", activePlayer()),
        rich_presence_value("Maze", level()),
        rich_presence_value("Lives", lives()),
        rich_presence_macro("Score", score())
    )

    rich_presence_display("In Attract Mode")
// #endregion RichPresence