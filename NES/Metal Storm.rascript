// Metal Storm (NES)
// #ID = 1832

// #region Memory Locations
    INACTIVE = 0x00
    ACTIVE = 0x80

    function gameState() => byte(0x0034)
        GAME_STATE_GAMEPLAY = 0x00
        GAME_STATE_DAMAGE_ACTIONS = 0x02
        GAME_STATE_FADING = 0x03
        GAME_STATE_ATTRACT_MODE = 0x0a
        GAME_STATE_STAGE_CLEAR = 0x08
        GAME_STATE_BOSS_DIED = 0x06
        GAME_STATE_PASSWORD = 0x09
        GAME_STATE_STAGE_START = 0x05
    function gameStateAdvanced() => byte(0x0035)
        GAME_STATE_DAMAGE_ACTIONS__GAME_OVER_SCREEN = 0x05
        GAME_STATE_STAGE_CLEAR__EXPLOSIONS_START = 0x00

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
        STAGE_GAME_END_CREDITS = 0xff
    function lives() => byte(0x0716)
    function timeRemaining() => byte(0x0054) + byte(0x0055)*10 + byte(0x0054)*100
    function shield() => byte(0x0717)
    function armour() => byte(0x05d0)
    function gravityFireball() => byte(0x043c)
    function powerBeam() => byte(0x0718)
    function score() => 
        0
        + byte(0x0043) - bit7(0x0043) * 0xf2
        + byte(0x0044)*10 - bit7(0x0044) * 0xf2 * 10
        + byte(0x0045)*100 - bit7(0x0045) * 0xf2 * 100
        + byte(0x0046)*1000 - bit7(0x0046) * 0xf2 * 1000
        + byte(0x0047)*10000 - bit7(0x0047) * 0xf2 * 10000
        + byte(0x0048)*100000 - bit7(0x0048) * 0xf2 * 100000
    function objectType(i) => byte(0x052c + i)
    function objectActive(i) => byte(0x0514 + i)
    function objectVariant(i) => byte(0x04e4 + i)
    function objectSubVariant(i) => byte(0x04fc + i)
    function objectXPosition(i) => byte(0x049c + i) * 0xff + byte(0x0484 + i)
    function objectYPosition(i) => byte(0x04cc + i) * 0xff + byte(0x04b4 + i)
    function playerXPosition() => byte(0x0498)*0xff + byte(0x0480)
    function playerYPosition() => byte(0x04c9)*0xff + byte(0x04b0)
// #endregion Memory Locations

// #region Helpers
    function disableWrongPasswords() {
        return 
            disable_when(
                gameState() == GAME_STATE_PASSWORD && lives() > 9 // Almost impossible to get to 9 lives in normal gameplay
                || powerBeam() + armour() + gravityFireball() > ACTIVE // Only one can be active at one time in normal play
                ,
                until = gameState() == GAME_STATE_ATTRACT_MODE // Reset when back in main menu
            ) 
    }

    function disableAllPasswords() {
        return
            disable_when(
                gameState() == GAME_STATE_PASSWORD && gameStateAdvanced() == 0x03 // Correct Password
                ,
                until = gameState() == GAME_STATE_ATTRACT_MODE // Reset when back in main menu
            )
    }
// #endregion Helpers

// #region Triggers
    function triggerClearStage(stageId) {
        return
            (stage() == stageId || stage() == stageId + 0x21) &&
            prev(gameState()) != GAME_STATE_STAGE_CLEAR && 
            gameState() == GAME_STATE_STAGE_CLEAR

            && disableAllPasswords()
    }

    function triggerExpertClearStage(stageId) {
        return
            stage() == stageId + 0x21 &&
            prev(gameState()) != GAME_STATE_STAGE_CLEAR && 
            gameState() == GAME_STATE_STAGE_CLEAR

            && disableWrongPasswords()
    }

    function triggerTimedLastBoss() {
        return
            stage() == STAGE_7_BOSS + 0x21 &&
            timeRemaining() >= 5 &&
            prev(gameState()) != GAME_STATE_STAGE_CLEAR && 
            gameState() == GAME_STATE_STAGE_CLEAR

            && disableWrongPasswords()
    }

    function triggerShieldBossWin(level) {
        bossDiedStatesByLevel = {
            1: 0x00,
            2: 0x01,
            3: 0x06,
            4: 0x04,
            5: 0x07,
            6: 0x05,
            7: 0x08
        }
        
        return
            stage() >= 0x21 &&
            armour() == ACTIVE &&
            prev(gameState() != GAME_STATE_BOSS_DIED) &&
            gameState() == GAME_STATE_BOSS_DIED &&
            gameStateAdvanced() == bossDiedStatesByLevel[level]

            && disableWrongPasswords()
    }

    function triggerCollectArmour() {
        return
            gameState() == GAME_STATE_GAMEPLAY &&
            stage() != STAGE_GAME_END_CREDITS &&
            prev(armour()) == INACTIVE &&
            armour() == ACTIVE
    }

    function triggerCollectGravityFireball() {
        return
            gameState() == GAME_STATE_GAMEPLAY &&
            stage() != STAGE_GAME_END_CREDITS &&
            prev(gravityFireball()) == INACTIVE &&
            gravityFireball() == ACTIVE
    }

    function triggerCollectShield() {
        return
            gameState() == GAME_STATE_GAMEPLAY &&
            stage() != STAGE_GAME_END_CREDITS &&
            prev(shield()) == INACTIVE &&
            shield() == ACTIVE
    }

    function triggerCollectPowerBeam() {
        return
            gameState() == GAME_STATE_GAMEPLAY &&
            stage() != STAGE_GAME_END_CREDITS &&
            prev(powerBeam()) == INACTIVE &&
            powerBeam() == ACTIVE  
    }

    function triggerScore(targetScore) {
        return
            stage() != STAGE_GAME_END_CREDITS &&
            gameState() != GAME_STATE_ATTRACT_MODE &&
            gameState() != GAME_STATE_PASSWORD &&
            prev(score()) < targetScore &&
            score() >= targetScore

            && disableAllPasswords()
    }

    function triggerCollectCrusher() {
        return
            gameState() == GAME_STATE_GAMEPLAY
            && any_of(range(0, 19), index =>
                // Object disappeared
                prev(objectActive(index)) != 0x00 && objectActive(index) == 0x00

                // Object is a crusher
                && (
                    // Crusher Variant 1
                    (objectType(index) == 0x24 && objectVariant(index) == 1 && objectSubVariant(index) == 0)
                    ||
                    // Crusher Variant 2
                    (objectType(index) == 0x68 && objectVariant(index) == 3 && objectSubVariant(index) == 0)
                )
                // Object is near player
                && prev(objectXPosition(index)) > prev(playerXPosition()) - 32
                && prev(objectXPosition(index)) < prev(playerXPosition()) + 32
                && prev(objectYPosition(index)) > prev(playerYPosition()) - 32
                && prev(objectYPosition(index)) < prev(playerYPosition()) + 32
            )
    }
// #endregion Triggers

// #region Achievements
    // Progressions
        achievement(id = 34259, type = "progression", trigger = triggerClearStage(STAGE_1_BOSS),
            title = "Access Corridor Alpha",
            description = "Clear Stage 1 without using passwords",
            points = 10
        )
        achievement(id = 34260, type = "progression", trigger = triggerClearStage(STAGE_2_BOSS),
            title = "Tesseract Tunnel",
            description = "Clear Stage 2 without using passwords",
            points = 10
        )
        achievement(id = 34261, type = "progression", trigger = triggerClearStage(STAGE_3_BOSS),
            title = "Gravitarian Access Corridor",
            description = "Clear Stage 3 without using passwords",
            points = 10
        )
        achievement(id = 34262, type = "progression", trigger = triggerClearStage(STAGE_4_BOSS),
            title = "The Cage",
            description = "Clear Stage 4 without using passwords",
            points = 25
        )
        achievement(id = 34263, type = "progression", trigger = triggerClearStage(STAGE_5_BOSS),
            title = "Laser Defence Corridor",
            description = "Clear Stage 5 without using passwords",
            points = 25
        )
        achievement(id = 34264, type = "progression", trigger = triggerClearStage(STAGE_6_BOSS),
            title = "Free Fall Corridor",
            description = "Clear Stage 6 without using passwords",
            points = 25
        )
        achievement(id = 34265, type = "win_condition", trigger = triggerClearStage(STAGE_7_BOSS),
            title = "The Core",
            description = "Clear Stage 7 and beat the game without using passwords",
            points = 25
        )
    
    // Expert Mode Stage Clears
        achievement(id = 34271, trigger = triggerExpertClearStage(STAGE_1_BOSS),
            title = "Fusion Frenzy - Expert",
            description = "Defeat the Fusion Reactor on Expert difficulty",
            points = 10
        )
        achievement(id = 34272, trigger = triggerExpertClearStage(STAGE_2_BOSS),
            title = "The Fourth Element - Expert",
            description = "Defeat the Plasma Cannons on Expert difficulty",
            points = 10
        )
        achievement(id = 34273, trigger = triggerExpertClearStage(STAGE_3_BOSS),
            title = "Satellite Fight - Expert",
            description = "Defeat the Laser Cannon Floater on Expert difficulty",
            points = 10
        )
        achievement(id = 34274, trigger = triggerExpertClearStage(STAGE_4_BOSS),
            title = "Frame of Reference - Expert",
            description = "Defeat the Beams of Doom on Expert difficulty",
            points = 25
        )
        achievement(id = 34275, trigger = triggerExpertClearStage(STAGE_5_BOSS),
            title = "More than Meets the Eye - Expert",
            description = "Defeat the Transformer Defense Unit on Expert difficulty",
            points = 25
        )
        achievement(id = 34276, trigger = triggerExpertClearStage(STAGE_6_BOSS),
            title = "Rotation Station - Expert",
            description = "Defeat the Whirling Modules on Expert difficulty",
            points = 25
        )
        achievement(id = 34277, trigger = triggerExpertClearStage(STAGE_7_BOSS),
            title = "Beyond Cyber-Space - Expert",
            description = "Defeat the Central Computer and beat the game on Expert difficulty",
            points = 50
        )

    // Collectibles
        achievement(id = 34266, trigger = triggerCollectArmour(),
            title = "Mech Insurance",
            description = "Collect the Armor",
            points = 5
        )
        achievement(id = 34267, trigger = triggerCollectGravityFireball(),
            title = "Cast-Iron Comet",
            description = "Collect the Gravity Fireball",
            points = 5
        )
        achievement(id = 34268, trigger = triggerCollectShield(),
            title = "The Bot That Bounces Back",
            description = "Collect the Shield Force",
            points = 5
        )
        achievement(id = 34270, trigger = triggerCollectPowerBeam(),
            title = "Gravity Gunner",
            description = "Collect the Power Beam",
            points = 5
        )
        achievement(id = 34269, trigger = triggerCollectCrusher(),
            title = "Out in a Flash",
            description = "Collect the Crusher",
            points = 5
        )

    // Score
        achievement(id = 34279, trigger = triggerScore(50000),
            title = "Beginner Trooper",
            description = "Score 50,000 points without using passwords",
            points = 10
        )
        achievement(id = 34280, trigger = triggerScore(100000),
            title = "Advanced Trooper",
            description = "Score 100,000 points without using passwords",
            points = 10
        )
        achievement(id = 34281, trigger = triggerScore(300000),
            title = "Veteran Trooper",
            description = "Score 300,000 points without using passwords",
            points = 25
        )
        achievement(id = 34282, trigger = triggerScore(700000),
            title = "Master Trooper",
            description = "Score 700,000 points without using passwords",
            points = 25
        )
    // Shielded Expert Boss Fights
        achievement(id = 34284, trigger = triggerShieldBossWin(level = 1),
            title = "Fusion Frenzy - M-308 Maniac",
            description = "Defeat the Fusion Reactor on Expert difficulty with Armor active",
            points = 25
        )
        achievement(id = 34285, trigger = triggerShieldBossWin(level = 2),
            title = "The Fourth Element - M-308 Maniac",
            description = "Defeat the Plasma Cannons on Expert difficulty with Armor active",
            points = 25
        )
        achievement(id = 34286, trigger = triggerShieldBossWin(level = 3),
            title = "Satellite Fight - M-308 Maniac",
            description = "Defeat the Laser Cannon Floater on Expert difficulty with Armor active",
            points = 25
        )
        achievement(id = 34287, trigger = triggerShieldBossWin(level = 4),
            title = "Frame of Reference - M-308 Maniac",
            description = "Defeat the Beams of Doom on Expert difficulty with Armor active",
            points = 25
        )
        achievement(id = 34288, trigger = triggerShieldBossWin(level = 5),
            title = "More than Meets the Eye - M-308 Maniac",
            description = "Defeat the Transformer Defense Unit on Expert difficulty with Armor active",
            points = 25
        )
        achievement(id = 34289, trigger = triggerShieldBossWin(level = 6),
            title = "Rotation Station - M-308 Maniac",
            description = "Defeat the Whirling Modules on Expert difficulty with Armor active",
            points = 25
        )
        achievement(id = 34290, trigger = triggerShieldBossWin(level = 7),
            title = "Beyond Cyber-Space - M-308 Maniac",
            description = "Defeat the Central Computer on Expert difficulty with Armor active",
            points = 100
        )

    // Unique Challanges
        achievement(id = 34278, trigger = triggerTimedLastBoss(),
            title = "Force Shutdown",
            description = "Defeat the Central Computer on Expert difficulty in under 5 seconds",
            points = 25
        )
// #endregion Achievements

// #region Leaderboards
    leaderboard(
        title = "High Score",
        description = "Highest score without passwords",
        format = "SCORE",
        start =
            ((
                // Game Over
                lives() == 0 &&
                prev(gameState()) == GAME_STATE_DAMAGE_ACTIONS && prev(gameStateAdvanced()) == 0x01 &&
                gameState() == GAME_STATE_DAMAGE_ACTIONS && gameStateAdvanced() == 0x02
            ) || (
                // Finish stage 7 on expert
                stage() == STAGE_7_BOSS + 0x21 &&
                prev(gameState() != GAME_STATE_BOSS_DIED) &&
                gameState() == GAME_STATE_BOSS_DIED
            ))
            && disableAllPasswords(),
        cancel = always_false(), 
        submit = always_true(),
        value = score()
    )
// #endregion Leaderboards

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
        rich_presence_lookup("Stage", stage() % 0x21, stageNameLookup, "Unknown"),
        rich_presence_value("Lives", lives()),
        rich_presence_lookup("Shield", shield(), { 0: "Off"}, "On"),
        rich_presence_macro("Score", score())
    )
    rich_presence_display("In Attract Mode")
// #endregion Rich Presence