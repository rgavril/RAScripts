// River Raid (Atari 2600)
// #ID = 11688

// #region Memory Locations
    glyph2hex = {
        "0": 0x00,
        "1": 0x08,
        "2": 0x10,
        "3": 0x18,
        "4": 0x20,
        "5": 0x28,
        "6": 0x30,
        "7": 0x38,
        "8": 0x40,
        "9": 0x48,
        "!": 0x50,
        " ": 0x58
    }

    function lives() => byte(0x0040)
        LIVES_0 = 0x59
        LIVES_1 = 0x08
        LIVES_2 = 0x10
        LIVES_3 = 0x18
        LIVES_4 = 0x20
        LIVES_5 = 0x28
        LIVES_6 = 0x30
        LIVES_7 = 0x36
        LIVES_8 = 0x40
        LIVES_9 = 0x48
        LIVES_OVER = 0x58

    function scoreX00000() => byte(0x004d)
    function score0X0000() => byte(0x004f)
    function score00X000() => byte(0x0051)
    function score000X00() => byte(0x0053)
    function score0000X0() => byte(0x0055)
    function score00000X() => byte(0x0057)
    function stage() => byte(0x003d)
    function activePlayer() => byte(0x0074) + 1
    function gameState() => byte(0x0046)
        GAME_STATE_GAME_OVER = 0xff
    function playerSprite() => byte(0x003a)
        SPRITE_PLANE_EXPLODING = 0xdf
// #endregion Memory Locations

// #region Triggers
    function triggerScore(targetScore) {
        if (targetScore == 5000)
            return
                lives() != LIVES_OVER
                && prev(activePlayer()) == activePlayer()
                && score0X0000() == glyph2hex[" "]
                && prev(score00X000()) == glyph2hex["4"]
                && score00X000() == glyph2hex["5"]

        if (targetScore == 15000)
            return
                lives() != LIVES_OVER
                && prev(activePlayer()) == activePlayer()
                && scoreX00000() == glyph2hex[" "]
                && score0X0000() == glyph2hex["1"]
                && prev(score00X000()) == glyph2hex["4"]
                && score00X000() == glyph2hex["5"]

        if (targetScore == 35000)
            return
                lives() != LIVES_OVER
                && prev(activePlayer()) == activePlayer()
                && scoreX00000() == glyph2hex[" "]
                && score0X0000() == glyph2hex["3"]
                && prev(score00X000()) == glyph2hex["4"]
                && score00X000() == glyph2hex["5"]

        if (targetScore == 30000)
            return
                lives() != LIVES_OVER
                && prev(activePlayer()) == activePlayer()
                && scoreX00000() == glyph2hex[" "]
                && prev(score0X0000()) == glyph2hex["2"]
                && score0X0000() == glyph2hex["3"]

        if (targetScore == 50000)
            return
                lives() != LIVES_OVER
                && prev(activePlayer()) == activePlayer()
                && scoreX00000() == glyph2hex[" "]
                && prev(score0X0000()) == glyph2hex["4"]
                && score0X0000() == glyph2hex["5"]

        return always_false()
    }

    function triggerScoreDeathless(targetScore) {
        return
            triggerScore(targetScore)
            && unless(
                once(
                    playerSprite() == SPRITE_PLANE_EXPLODING
                    && never(lives() == LIVES_OVER)
                )
            )
    }
// #endregion Triggers

// #region Achievements
    // High Score
        achievement(id = 135855, trigger = triggerScore(5000),
            title = "Those Are Rookie Numbers!",
            description = "Score 5000 points.",
            points = 5
        )
        achievement(id = 135856, trigger = triggerScore(15000),
            title = "Getting the Hang of It",
            description = "Score 15000 points.",
            points = 10
        )
        achievement(id = 135857, trigger = triggerScore(35000),
            title = "Practice Makes Perfect",
            description = "Score 35000 points.",
            points = 10
        )
        achievement(id = 135858, trigger = triggerScore(50000),
            title = "Veteran Pilot",
            description = "Score 50000 points.",
            points = 25
        )
    // Deathless Score
        achievement(id = 135859, trigger = triggerScoreDeathless(15000),
            title = "Dodge Master",
            description = "Score 15000 points without dying.",
            points = 10
        )
        achievement(id = 135860, trigger = triggerScoreDeathless(30000),
            title = "Pilot Samurai",
            description = "Score 30000 points without dying.",
            points = 25
        )
// #endregion Achievements

// #region Rich Presence
    scoreDigitLookup = {
        0x00: "0",
        0x08: "1",
        0x10: "2",
        0x18: "3",
        0x20: "4",
        0x28: "5",
        0x30: "6",
        0x38: "7",
        0x40: "8",
        0x48: "9" 
    }

    rich_presence_conditional_display(
        lives() <= glyph2hex["9"],
        "Player {0} • Stage: {1} • Lives: {2} • Score: {3}{4}{5}{6}{7}{8}",
        rich_presence_value("Player", activePlayer()),
        rich_presence_value("Stage", stage()),
        rich_presence_value("Lives", lives() / 8),
        rich_presence_lookup("ScoreDigit", scoreX00000(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score0X0000(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score00X000(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score000X00(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score0000X0(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score00000X(), scoreDigitLookup, "0")
    )

    rich_presence_conditional_display(
        lives() == LIVES_0,
        "Player {0} • Stage: {1} • Lives: 0 • Score: {3}{4}{5}{6}{7}{8}",
        rich_presence_value("Player", activePlayer()),
        rich_presence_value("Stage", stage()),
        rich_presence_value("Lives", lives() / 8),
        rich_presence_lookup("ScoreDigit", scoreX00000(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score0X0000(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score00X000(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score000X00(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score0000X0(), scoreDigitLookup, "0"),
        rich_presence_lookup("ScoreDigit", score00000X(), scoreDigitLookup, "0")
    )

    rich_presence_display("Preparing to start")
// #endregion Rich Presence