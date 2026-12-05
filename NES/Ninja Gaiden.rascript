// Ninja Gaiden (NES)
// #ID = 1859

// #region Memory Addresses
    function gameState() => byte(0x002b)
        GAME_STATE_GAMEPLAY = 0x00
        GAME_STATE_NEW_START = 0x1e
        GAME_STATE_CUTSCENE_ANIMATION = 0xa0
        GAME_STATE_CUTSCENE_TEXT = 0xc3
        GAME_STATE_GAME_OVER = 0x71

    function gameState2() => byte(0x005c)
        GAME_STATE2_MAIN_MENU = 0x04

    function stage() => byte(0x006d)
    function lives() => byte(0x0076)
    function ninpo() => byte(0x0064)
    function score() => word(0x0060) * 100
    function weapon() => byte(0x00c9)
        WEAPON_NONE = 0x00
        WEAPON_FIRE_WHEEL = 0x80
        WEAPON_THROWING_STAR = 0x81
        WEAPON_WINDMILL_STAR = 0x82
        WEAPON_TIME_STOP = 0x83
        WEAPON_FIRE_WHEEL = 0x84
        WEAPON_SPINSPLASH = 0x85
// #endregion Memory Addresses

// #region RichPresence
    stageLookup = {
        0x00 : "1-1",
        0x01 : "1-2",
        0x02 : "2-1",
        0x03 : "2-2",
        0x04 : "2-3",
        0x05 : "3-1",
        0x06 : "3-2",
        0x07 : "3-3",
        0x08 : "4-1",
        0x09 : "4-2",
        0x0a : "4-3",
        0x0b : "4-4",
        0x0c : "5-1",
        0x0d : "5-2",
        0x0e : "5-3",
        0x0f : "5-4",
        0x10 : "6-1",
        0x11 : "6-2",
        0x12 : "6-3",
        0x13 : "6-4",
        0x14 : "6-4",
        0x15 : "6-4"
    }

    weaponLookup = {
        WEAPON_FIRE_WHEEL : "Fire Wheel",
        WEAPON_THROWING_STAR : "Throwing Star",
        WEAPON_WINDMILL_STAR : "Windmill Star",
        WEAPON_TIME_STOP : "Time Stop",
        WEAPON_SPINSPLASH : "Spin Splash"
    }
    
    rich_presence_conditional_display(
        gameState2() != GAME_STATE2_MAIN_MENU && gameState() != GAME_STATE_GAME_OVER,
        "Stage {0} ⸱ Lives: {1} ⸱ Special: {2} ⸱ Score: {3} ",
        rich_presence_lookup("Stage", stage(), stageLookup),
        rich_presence_value("Lives", lives()),
        rich_presence_lookup("Weapon", weapon(), weaponLookup, "None"),
        rich_presence_macro("Score", score())
    )
    
    rich_presence_conditional_display(
        gameState2() != GAME_STATE2_MAIN_MENU && gameState() == GAME_STATE_GAME_OVER,
        "Stage {0} ⸱ Game Over",
        rich_presence_lookup("Stage", stage(), stageLookup)
    )
    
    rich_presence_display("Playing Ninja Gaiden")
// #endregion RichPresence