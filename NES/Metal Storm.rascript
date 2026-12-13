// Metal Storm (NES)
// #ID = 1832

// #region Memory Locations
    function gameState() => byte(0x0034)
        GAME_STATE_ATTRACT_MODE = 0x0a
        GAME_STATE_DAMAGE_ACTIONS = 0x02
        GAME_STATE_FADING = 0x03
    function gameStateAdvanced() => byte(0x0035)
        GAME_STATE_DAMAGE_ACTIONS__GAME_OVER_SCREEN = 0x05
    function stage() => byte(0x0051)
        STAGE_1_1 = 0x00
        STAGE_1_2 = 0x01
        STAGE_1_BOSS = 0x02
        STAGE_2_1 = 0x03
        STAGE_2_2 = 0x04
        STAGE_2_BOSS = 0x05
        STAGE_3_1 = 0x06
        STAGE_3_2 = 0x07
        STAGE_3_BOSS = 0x08
        STAGE_4_1 = 0x09
        STAGE_4_MIDBOSS = 0x0a
        STAGE_4_2 = 0x0b
        STAGE_4_BOSS = 0x0c
        STAGE_5_1 = 0x0d
        STAGE_5_2 = 0x0e
        STAGE_5_BOSS = 0x0f
        STAGE_6_1 = 0x10
        STAGE_6_2 = 0x11
        STAGE_6_BOSS = 0x12
        STAGE_7_1 = 0x13
        STAGE_7_BOSS_RUSH_1 = 0x14
        STAGE_7_2 = 0x15
        STAGE_7_BOSS_RUSH_2 = 0x16
        STAGE_7_3 = 0x17
        STAGE_7_BOSS_RUSH_3 = 0x18
        STAGE_7_4 = 0x19
        STAGE_7_BOSS_RUSH_4 = 0x1a
        STAGE_7_5 = 0x1b
        STAGE_7_BOSS_RUSH_5 = 0x1c
        STAGE_7_6 = 0x1d
        STAGE_7_BOSS_RUSH_6 = 0x1e
        STAGE_7_7 = 0x1f
        STAGE_7_BOSS = 0x20
    function lives() => byte(0x0716)
    function shield() => byte(0x0717)
    function score() => byte(0x0043) + byte(0x0044)*10 + byte(0x0045)*100 + byte(0x0046)*1000 + byte(0x0047)*10000 + byte(0x0048)*100000
// #endregion Memory Locations

// #region Rich Presence
    stageNameLookup = {
        STAGE_1_1: "1-1",
        STAGE_1_2: "1-2",
        STAGE_1_BOSS: "1 Boss",
        STAGE_2_1: "2-1",
        STAGE_2_2: "2-2",
        STAGE_2_BOSS: "2 Boss",
        STAGE_3_1: "3-1",
        STAGE_3_2: "3-2",
        STAGE_3_BOSS: "3 Boss",
        STAGE_4_1: "4-1",
        STAGE_4_MIDBOSS: "4-1",
        STAGE_4_2: "4-2",
        STAGE_4_BOSS: "4 Boss",
        STAGE_5_1: "5-1",
        STAGE_5_2: "5-2",
        STAGE_5_BOSS: "5 Boss",
        STAGE_6_1: "6-1",
        STAGE_6_2: "6-2",
        STAGE_6_BOSS: "6 Boss",
        STAGE_7_1: "7-1",
        STAGE_7_BOSS_RUSH_1: "7-1",
        STAGE_7_2: "7-2",
        STAGE_7_BOSS_RUSH_2: "7-2",
        STAGE_7_3: "7-3",
        STAGE_7_BOSS_RUSH_3: "7-3",
        STAGE_7_4: "7-4",
        STAGE_7_BOSS_RUSH_4: "7-4",
        STAGE_7_5: "7-5",
        STAGE_7_BOSS_RUSH_5: "7-5",
        STAGE_7_6: "7-6",
        STAGE_7_BOSS_RUSH_6: "7-6",
        STAGE_7_BOSS: "7 Boss"

    }

    rich_presence_conditional_display(
        gameState() == GAME_STATE_DAMAGE_ACTIONS && 
        gameStateAdvanced() >= GAME_STATE_DAMAGE_ACTIONS__GAME_OVER_SCREEN,

        "Stage {0} • Game Over",
        rich_presence_lookup("Stage", prior(stage()), stageNameLookup, "Unknown")
    )

    // Stage 1-2 • 3 Lives • Shield On • Score 123456
    rich_presence_conditional_display(
        gameState() != GAME_STATE_ATTRACT_MODE && 
        prior(gameState()) != GAME_STATE_ATTRACT_MODE,
        
        "Stage {0} • {1} Lives • Shield {2} • Score {3}",
        rich_presence_lookup("Stage", stage(), stageNameLookup, "Unknown"),
        rich_presence_value("Lives", lives()),
        rich_presence_lookup("Shield", shield(), { 0: "Off"}, "On"),
        rich_presence_macro("Score", score())
    )
    rich_presence_display("In Attract Mode")
// #endregion Rich Presence