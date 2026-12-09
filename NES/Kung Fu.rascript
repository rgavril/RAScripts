// Kung Fu (NES)
// #ID = 1480

// #region Memory Locations
    TRUE = 0x01
    FALSE = 0x00

    function gameState() => byte(0x0051)
        GAME_STATE_MAIN_MENU = 0x00
        GAME_STATE_START_LIFE_OR_FLOOR = 0x01
        GAME_STATE_FLOOR_CLEAR = 0x03
        GAME_STATE_GAME_OVER = 0x04
    function gameMode() => byte(0x0053)
        GAME_MODE_A = 0x00
        GAME_MODE_B = 0x01
    function activePlayer() => byte(0x0055)
        ACTIVE_PLAYER_1 = 0x00
        ACTIVE_PLAYER_2 = 0x01
    function demoMode() => byte(0x0537)
        DEMO_MODE_OFF = 0x00
        DEMO_MODE_ON = 0x0f

    function buttonB() => bit6(0x006a)

    function player1Lives() => byte(0x005c)
    function player2Lives() => byte(0x005d)
    function loop() => byte(0x0056)+1
    function floor() => byte(0x0058)+1
    function score() => byte(0x0536) + byte(0x0535)*10 + byte(0x0534)*100 + byte(0x0533)*1000 + byte(0x0532)*10000 + byte(0x0531)*100000
// #endregion Memory Locations

// #region Frames
    function frameFloorClear() {
        return
            prev(gameState()) != GAME_STATE_FLOOR_CLEAR &&
            gameState() == GAME_STATE_FLOOR_CLEAR
    }

    function frameStartGame() {
        return
            prev(gameState()) == GAME_STATE_MAIN_MENU &&
            gameState() == GAME_STATE_START_LIFE_OR_FLOOR
    }
// #endregion Frames

// #region Triggers
    function triggerClearFloor(floor, gameMode) {
        return
            demoMode() == DEMO_MODE_OFF &&
            gameMode() == gameMode &&
            floor() == floor &&
            frameFloorClear()
    }

    function triggerScore(score, gameMode) {
        return
            demoMode() == DEMO_MODE_OFF &&
            gameMode() == gameMode &&
            activePlayer() == prev(activePlayer()) &&
            prev(score()) < score && 
            score() >= score
    }

    function triggerDeathlessLoops(loops, gameMode) {
        return
            once( frameStartGame() ) &&
            
            never(demoMode() == DEMO_MODE_ON) &&
            never(gameMode() != gameMode) &&
            never(gameState() == GAME_STATE_MAIN_MENU) &&
            never(gameState() == GAME_STATE_GAME_OVER) &&
            never(activePlayer() != ACTIVE_PLAYER_1) &&
            never(player1Lives() < prev(player1Lives())) &&
            
            trigger_when(repeated(loops,
                floor() == 5 &&
                frameFloorClear()
            ))
    }

    function triggerNoFistsClear(gameMode) {
        return
            unless(activePlayer() == ACTIVE_PLAYER_2) &&
            
            once( frameStartGame() ) &&
            
            never(demoMode() == DEMO_MODE_ON) &&
            never(gameMode() != gameMode) &&
            never(gameState() == GAME_STATE_MAIN_MENU) &&
            never(gameState() == GAME_STATE_GAME_OVER) &&
            never(buttonB() == TRUE) &&
            
            trigger_when(
                floor() == 5 &&
                frameFloorClear()
            )
    }
// #endregion Triggers

// #region Achievements
    // Game A Floors 1-5 
        achievement(
            id = 3953,
            title = "Stick Fighter - Beginner",
            description = "Beat the 1st Floor on Game A",
            points = 10,
            trigger = triggerClearFloor(1, GAME_MODE_A)
        )

        achievement(
            id = 3954,
            title = "Boomerang Fighter - Beginner",
            description = "Beat the 2nd Floor on Game A",
            points = 10,
            trigger = triggerClearFloor(2, GAME_MODE_A)
        )

        achievement(
            id = 3955,
            title = "Giant - Beginner",
            description = "Beat the 3rd Floor on Game A",
            points = 10,
            trigger = triggerClearFloor(3, GAME_MODE_A)
        )

        achievement(
            id = 3956,
            title = "Black Magician - Beginner",
            description = "Beat the 4th Floor on Game A",
            points = 10,
            trigger = triggerClearFloor(4, GAME_MODE_A)
        )

        achievement(
            id = 3957,
            title = "Mr. X - Beginner",
            description = "Beat the 5th Floor on Game A",
            points = 25,
            trigger = triggerClearFloor(5, GAME_MODE_A),
            type = "win_condition"
        )

    // Game B Floors 1-5 
        achievement(
            id = 3958,
            title = "Stick Fighter - Expert",
            description = "Beat the 1st Floor on Game B",
            points = 10,
            trigger = triggerClearFloor(1, GAME_MODE_B)
        )

        achievement(
            id = 3959,
            title = "Boomerang Fighter - Expert",
            description = "Beat the 2nd Floor on Game B",
            points = 10,
            trigger = triggerClearFloor(2, GAME_MODE_B)
        )

        achievement(
            id = 3960,
            title = "Giant - Expert",
            description = "Beat the 3rd Floor on Game B",
            points = 10,
            trigger = triggerClearFloor(3, GAME_MODE_B)
        )

        achievement(
            id = 3961,
            title = "Black Magician - Expert",
            description = "Beat the 4th Floor on Game B",
            points = 10,
            trigger = triggerClearFloor(4, GAME_MODE_B)
        )

        achievement(
            id = 3962,
            title = "Mr. X - Expert",
            description = "Beat the 5th Floor on Game B",
            points = 25,
            trigger = triggerClearFloor(5, GAME_MODE_B),
            type = "win_condition"
        )
    
    // Game A Score
        achievement(
            id = 4022,
            title = "Nice Score",
            description = "Score 50,000 points on Game A",
            points = 5,
            trigger = triggerScore(50000, GAME_MODE_A)
        )

        achievement(
            id = 4023,
            title = "Good Score",
            description = "Score 150,000 points on Game A",
            points = 10,
            trigger = triggerScore(150000, GAME_MODE_A)
        )

        achievement(
            id = 4024,
            title = "Awesome Score",
            description = "Score 250,000 points on Game A",
            points = 10,
            trigger = triggerScore(250000, GAME_MODE_A)
        )
    // Game B Score
        achievement(
            id = 4030,
            title = "Nice Score II",
            description = "Score 50,000 points on Game B",
            points = 5,
            trigger = triggerScore(50000, GAME_MODE_B)
        )

        achievement(
            id = 4031,
            title = "Good Score II",
            description = "Score 150,000 points on Game B",
            points = 10,
            trigger = triggerScore(150000, GAME_MODE_B)
        )

        achievement(
            id = 4032,
            title = "Awesome Score II",
            description = "Score 250,000 points on Game B",
            points = 10,
            trigger = triggerScore(250000, GAME_MODE_B)
        )
    
    // Deathless Challenges
        achievement(
            id = 4019,
            title = "Kung Fu Beginner",
            description = "Beat the game without losing a life on Game A",
            points = 25,
            trigger = triggerDeathlessLoops(1, GAME_MODE_A)
        )

        achievement(
            id = 4020,
            title = "Kung Fu Beginner II",
            description = "Beat the game twice in a row on Game A without losing a life",
            points = 25,
            trigger = triggerDeathlessLoops(2, GAME_MODE_A)
        )

        achievement(
            id = 3963,
            title = "Kung Fu Expert",
            description = "Beat the game without losing a life on Game B",
            points = 25,
            trigger = triggerDeathlessLoops(1, GAME_MODE_B)
        )

        achievement(
            id = 4021,
            title = "Kung Fu Master",
            description = "Beat the game twice in a row on Game B without losing a life",
            points = 50,
            trigger = triggerDeathlessLoops(2, GAME_MODE_B)
        )

    // Fistless Challenges
        achievement(
            id = 7478,
            title = "Fists of Fury",
            description = "Beat the game using only your fists on Game A",
            points = 25,
            trigger = triggerNoFistsClear(GAME_MODE_A)
        )

        achievement(
            id = 7479,
            title = "Fists of Fury II",
            description = "Beat the game using only your fists on Game B",
            points = 25,
            trigger = triggerNoFistsClear(GAME_MODE_B)
        )
        
// #endregion Achievements

// #region Leaderboards
    leaderboard(
        id = 193,
        title = "High Score - Game A",
        description = "Get the highest score on Game A",
        format = "SCORE",
        start =
            gameMode() == GAME_MODE_A &&
            prev(gameState()    ) != GAME_STATE_GAME_OVER &&
            gameState() == GAME_STATE_GAME_OVER,
        cancel =
            always_false(),
        submit = 
           always_true(),
        value =
            score()
    )

    leaderboard(
        id = 194,
        title = "High Score - Game B",
        description = "Get the highest score on Game B",
        format = "SCORE",
        start =
            gameMode() == GAME_MODE_B &&
            prev(gameState()) != GAME_STATE_GAME_OVER &&
            gameState() == GAME_STATE_GAME_OVER,
        cancel =
            always_false(),
        submit =
           always_true(),
        value =
            score()
    )

    leaderboard(
        id = 240,
        title = "Dragon Counter - Game A",
        description = "Get the highest dragon count on Game A",
        format = "VALUE",
        start =
            gameMode() == GAME_MODE_A &&
            prev(gameState()) != GAME_STATE_GAME_OVER &&
            gameState() == GAME_STATE_GAME_OVER,
        cancel =
            always_false(),
        submit = 
           always_true(),
        value =
            loop()-1
    )
    leaderboard(
        id = 241,
        title = "Dragon Counter - Game B",
        description = "Get the highest dragon count on Game B",
        format = "VALUE",
        start =
            gameMode() == GAME_MODE_B &&
            prev(gameState()) != GAME_STATE_GAME_OVER &&
            gameState() == GAME_STATE_GAME_OVER,
        cancel =
            always_false(),
        submit = 
           always_true(),
        value =
            loop()-1
    )
// #endregion Leaderboards

// #region Rich Presence
    rich_presence_conditional_display(
        gameState() == GAME_STATE_GAME_OVER && demoMode() == DEMO_MODE_OFF,
        "Game Over • {0} {1}",
        rich_presence_lookup("ScoreIcon", activePlayer(), {ACTIVE_PLAYER_1: "1️⃣", ACTIVE_PLAYER_2: "2️⃣"}),
        rich_presence_macro("Score", score())
    )

    rich_presence_conditional_display(
        gameState() != GAME_STATE_MAIN_MENU && demoMode() == DEMO_MODE_OFF && activePlayer() == ACTIVE_PLAYER_1,
        "Game {0} • 👨🏼‍🦰 {1} • 🪜 {2} • 🐲 {3} • 1️⃣ {4}",
        rich_presence_lookup("GameMode", gameMode(), {GAME_MODE_A: "A", GAME_MODE_B: "B"}),
        rich_presence_value("Lives", player1Lives()-1),
        rich_presence_value("Floor", floor()),
        rich_presence_value("Loop", loop()-1),
        rich_presence_macro("Score", score())
    )

    rich_presence_conditional_display(
        gameState() != GAME_STATE_MAIN_MENU && demoMode() == DEMO_MODE_OFF && activePlayer() == ACTIVE_PLAYER_2,
        "Game {0} • 👨🏼‍🦰 {1} • 🪜 {2} • 🐲 {3} • 2️⃣ {4}",
        rich_presence_lookup("GameMode", gameMode(), {GAME_MODE_A: "A", GAME_MODE_B: "B"}),
        rich_presence_value("Lives", player2Lives()-1),
        rich_presence_value("Floor", floor()),
        rich_presence_value("Loop", loop()-1),
        rich_presence_macro("Score", score())
    )

    rich_presence_display("In Attract Mode")
// #endregion Rich Presence