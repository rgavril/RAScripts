// Kung Fu (NES)
// #ID = 1480

// #region Memory Locations
    function gameState() => byte(0x0051)
        GAME_STATE_MAIN_MENU = 0x00
        GAME_STATE_GAME_OVER = 0x04
    function gameMode() => bit0(0x0054)
        GAME_MODE_A = 0
        GAME_MODE_B = 1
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