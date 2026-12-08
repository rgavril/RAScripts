// Kung Fu (NES)
// #ID = 1480

// #region Memory Locations
    function gameState() => byte(0x0051)
        GAME_STATE_MAIN_MENU = 0x00
        GAME_STATE_GAME_OVER = 0x04
        GAME_STATE_FLOOR_CLEAR = 0x03
    function gameMode() => byte(0x0053)
        GAME_MODE_A = 0x00
        GAME_MODE_B = 0x01
    function activePlayer() => byte(0x0055)
        ACTIVE_PLAYER_1 = 0x00
        ACTIVE_PLAYER_2 = 0x01
    function demoMode() => byte(0x0537)
        DEMO_MODE_OFF = 0x00
        DEMO_MODE_ON = 0x0f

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
// #endregion Frames

// #region Triggers
    function triggerClearFloor(floor, gameMode) {
        return
            demoMode() == DEMO_MODE_OFF &&
            gameMode() == gameMode &&
            floor() == floor &&
            frameFloorClear()
    }
// #endregion Triggers

// #region Achievements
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
// #endregion Achievements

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
        rich_presence_value("Loop", loop()),
        rich_presence_macro("Score", score())
    )

    rich_presence_conditional_display(
        gameState() != GAME_STATE_MAIN_MENU && demoMode() == DEMO_MODE_OFF && activePlayer() == ACTIVE_PLAYER_2,
        "Game {0} • 👨🏼‍🦰 {1} • 🪜 {2} • 🐲 {3} • 2️⃣ {4}",
        rich_presence_lookup("GameMode", gameMode(), {GAME_MODE_A: "A", GAME_MODE_B: "B"}),
        rich_presence_value("Lives", player2Lives()-1),
        rich_presence_value("Floor", floor()),
        rich_presence_value("Loop", loop()),
        rich_presence_macro("Score", score())
    )

    rich_presence_display("In Attract Mode")
// #endregion Rich Presence