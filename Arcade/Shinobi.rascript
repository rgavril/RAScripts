// Shinobi (Arcade)
// #ID = 11853

// #region Memory Addresses
    TRUE = 0x01
    FALSE = 0x00

    function dipSwitchEnemySpeed() => bit6(0x301a)
        ENEMY_SPEED_FAST = 0
        ENEMY_SPEED_SLOW = 1
    function dipSwitchLives() => byte(0x3018)
    function dipSwitchDifficulty() => byte(0x302f)
        DIFFICULTY_EASY = 0x01
        DIFFICULTY_NORMAL = 0x02
        DIFFICULTY_HARD = 0x03
        DIFFICULTY_HARDEST = 0x04

    function credits() => byte(0x3001)
    function creditsUsed() => byte(0x175a)
    function magicRemaining() => byte(0x1779)
    function lives() => byte(0x1751)
    function scoreXXXX0000() => word(0x1740)
    function score0000XXXX() => word(0x1742)
    function scoreBCD() => bcd(word(0x1740)) * 10000 + bcd(word(0x1742))
    function shotsFiredCount() => byte(0x0308f)
    function bonusNinjaKilled() => byte(0x1769)

    // From Game State
    function stateAttractMode() => bit0(0x3027)
    function stateActivePlayer() => bit1(0x3027) + 1
    function stateTwoPlayerGame() => bit2(0x3027)
    function stateLifeLost() => bit3(0x3027)
    function stateNonBossStageClear() => bit4(0x3027)
    function stageClearBonusScreen() => bit5(0x3027)

    // Button
    function buttonMagic() => bit0(0x1753)

    // Time in Stage
    function timeInStageSeconds() => word(0x1764)
    function timeInStageFrames() => byte(0x3029)

    function bossHealth() => byte(0x0890)

    function mission() => byte(0x1781) + 1
    function missionStage() => byte(0x1780)
        MISSION = {
            1: {
                "STAGE" : {1: 0x00, 2: 0x03 },
                "BOSS"  : 0x04,
                "BONUS" : 0x05
            },
            2: {
                "STAGE" : {1: 0x00, 2: 0x01, 3: 0x03 },
                "BOSS"  : 0x04,
                "BONUS" : 0x05
            },
            3: {
                "STAGE" : {1: 0x00, 2: 0x02, 3: 0x03 },
                "BOSS"  : 0x04,
                "BONUS" : 0x05
            },
            4: {
                "STAGE" : {1: 0x00, 2: 0x01, 3: 0x02 },
                "BOSS"  : 0x04,
                "BONUS" : 0x05
            },
            5: {
                "STAGE" : {1: 0x00, 2: 0x01, 3: 0x02 },
                "BOSS"  : 0x04
            }
        }

// #endregion Memory Address

// #region Frames
    function frameTimeInStageStarts() {
        return
            timeInStageSeconds() == 0x00
            && prev(timeInStageFrames()) == 0x00
            && timeInStageFrames() == 0x01
    }

    function frameBossHealthZeroed() {
        return
            prev(bossHealth()) > 0
            && bossHealth() == 0
            && timeInStageSeconds() > 0
    }

    function frameRegularStageCleared() {
        return
            prev(stateNonBossStageClear()) != TRUE
            && stateNonBossStageClear() == TRUE
    }

    function frameMagicUsed() {
        return
            prev(magicRemaining()) > magicRemaining()
            && buttonMagic() == TRUE
    }

    function frameShotsFiredCountIncreased() {
        return
            shotsFiredCount() > prev(shotsFiredCount())
    }

    function frameLivesDecreased() {
        return
            lives() < prev(lives())
    }
// #endregion Frames

// #region Triggers
    function triggerDeathlessMission(targetMission) {
        startConditions = 
            missionStage() == MISSION[targetMission]["STAGE"][1]
            && frameTimeInStageStarts()

        cancelConditions =
            never(dipSwitchDifficulty() < DIFFICULTY_NORMAL)
            && never(dipSwitchLives() > 3)
            && never(stateAttractMode() == TRUE)
            && never(lives() == 0)
            && never(stateTwoPlayerGame() == TRUE)
            && never(mission() != targetMission)
            && never(frameLivesDecreased())

        triggerConditions =
            missionStage() == MISSION[targetMission]["BOSS"]
            && frameBossHealthZeroed()

        return once(startConditions) && cancelConditions && trigger_when(triggerConditions)
    }

    function triggerMeeleeOnlyMission(targetMission) {
        startConditions = 
            missionStage() == MISSION[targetMission]["STAGE"][1]
            && frameTimeInStageStarts()

        cancelConditions =
            never(dipSwitchDifficulty() < DIFFICULTY_NORMAL)
            && never(dipSwitchLives() > 3)
            && never(stateAttractMode() == TRUE)
            && never(lives() == 0)
            && never(stateTwoPlayerGame() == TRUE)
            && never(mission() != targetMission)
            && never(frameShotsFiredCountIncreased())

        lastStageNumber = length(MISSION[targetMission]["STAGE"])
        triggerConditions =
            missionStage() == MISSION[targetMission]["STAGE"][lastStageNumber]
            && frameRegularStageCleared()

        return once(startConditions) && cancelConditions && trigger_when(triggerConditions)
    }

    function trigerMagiclessMission(targetMission) {
        startConditions = 
            missionStage() == MISSION[targetMission]["STAGE"][1]
            && frameTimeInStageStarts()

        cancelConditions =
            never(dipSwitchDifficulty() < DIFFICULTY_NORMAL)
            && never(dipSwitchLives() > 3)
            && never(stateAttractMode() == TRUE)
            && never(lives() == 0)
            && never(stateTwoPlayerGame() == TRUE)
            && never(mission() != targetMission)
            && never(frameMagicUsed())

        if (targetMission == 3) {
            triggerConditions = 
                missionStage() == MISSION[3]["STAGE"][3]
                && frameRegularStageCleared()
        } else {
            triggerConditions =
                missionStage() == MISSION[targetMission]["BOSS"]
                && frameBossHealthZeroed()
        }

        return once(startConditions) && cancelConditions && trigger_when(triggerConditions)
    }

    function triggerClearMission(targetMission) {
        return
            dipSwitchDifficulty() >= DIFFICULTY_NORMAL
            && dipSwitchLives() <= 3
            && stateAttractMode() != TRUE
            && mission() == targetMission
            && missionStage() == MISSION[targetMission]["BOSS"]
            && frameBossHealthZeroed()
    }

    function triggerMagicBonus() {
        return
            stateAttractMode() != TRUE
            && magicRemaining() > 0
            && (
                ( missionStage() < 0x04 && frameRegularStageCleared() ) 
                ||
                ( missionStage() == 0x04 && frameBossHealthZeroed() )
            )
    }

    function triggerMeleeBonus() {
        startConditions = 
            missionStage() < 0x04
            && frameTimeInStageStarts()

        cancelConditions =
            never(stateAttractMode() == TRUE)
            && never(lives() == 0)
            && never(stateTwoPlayerGame() == TRUE)
            && never(frameShotsFiredCountIncreased())

        triggerConditions =
            prev(stateNonBossStageClear()) != TRUE
            && stateNonBossStageClear() == TRUE

        return once(startConditions) && cancelConditions && trigger_when(triggerConditions)
    }

    function triggerBoss1MeleeOnly() {
        startConditions =
            frameTimeInStageStarts()

        cancelConditions =
            never(dipSwitchDifficulty() < DIFFICULTY_NORMAL)
            && never(dipSwitchLives() > 3)
            && never(stateAttractMode() == TRUE)
            && never(lives() == 0)
            && never(stateTwoPlayerGame() == TRUE)
            && never(mission() != 1)
            && never(missionStage() != MISSION[1]["BOSS"])
            && never(frameMagicUsed())
            && never(frameShotsFiredCountIncreased())

        triggerConditions =
            frameBossHealthZeroed()

        return once(startConditions) && cancelConditions && trigger_when(triggerConditions)
    }

    function triggerBoss3FristTry() {
        startConditions =
            prev(missionStage()) == MISSION[3]["STAGE"][3]
            && missionStage() == MISSION[3]["BOSS"]

        cancelConditions =
            never(dipSwitchDifficulty() < DIFFICULTY_NORMAL)
            && never(stateAttractMode() == TRUE)
            && never(lives() == 0)
            && never(stateTwoPlayerGame() == TRUE)
            && never(mission() != 3)
            && never(missionStage() != MISSION[3]["BOSS"])
            && never(frameLivesDecreased())

        triggerConditions =
            frameBossHealthZeroed()

        return once(startConditions) && cancelConditions && trigger_when(triggerConditions)
    }

    function triggerPerfectBonusStage() {
        return
            stateAttractMode() != TRUE
            && missionStage() == 0x05
            && prev(bonusNinjaKilled()) != 0xff
            && bonusNinjaKilled() == 0xff
    }

    function triggerScore100K() {
        return
            stateAttractMode() != TRUE
            && dipSwitchDifficulty() >= DIFFICULTY_NORMAL
            && creditsUsed() == 1
            && prev(scoreXXXX0000()) < 0x0010
            && scoreXXXX0000() >= 0x0010
    }

    function trigger1CC(minDiffculty, maxLives, enemySpeed) {
        startConditions = 
            mission() == 1
            && missionStage() == MISSION[1]["STAGE"][1]
            && frameTimeInStageStarts()

        cancelConditions =
            never(dipSwitchDifficulty() < minDiffculty)
            && never(dipSwitchLives() > maxLives)
            && never(stateAttractMode() == TRUE)
            && never(lives() == 0)
            && never(stateTwoPlayerGame() == TRUE)
            && never(creditsUsed() > 1)

        if (enemySpeed == ENEMY_SPEED_FAST) {
            cancelConditions = cancelConditions 
                && never(dipSwitchEnemySpeed() != ENEMY_SPEED_FAST)
        }

        triggerConditions =
            mission() == 5
            && missionStage() == MISSION[5]["BOSS"]
            && frameBossHealthZeroed()

        return once(startConditions) && cancelConditions && trigger_when(triggerConditions)
    }
// #endregion Triggers

// #region Achievements
    // Progression Achievements
        achievement( id = 214667, trigger = triggerClearMission(1), type="progression",
            title = "Defeat Ken-Oh",
            description = "Complete Mission 1 on Normal Difficulty or higher with 3 or fewer Lives",
            points = 5
        )
        achievement( id = 214666, trigger = triggerClearMission(2), type="progression",
            title = "Defeat Black Turtle",
            description = "Complete Mission 2 on Normal Difficulty or higher with 3 or fewer Lives",
            points = 5
        )
        achievement( id = 214670, trigger = triggerClearMission(3), type="progression",
            title = "Defeat Mandara",
            description = "Complete Mission 3 on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214669, trigger = triggerClearMission(4), type="progression",
            title = "Defeat Lobster",
            description = "Complete Mission 4 on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214672, trigger = triggerClearMission(5), type="win_condition",
            title = "Defeat Masked Ninja",
            description = "Complete Mission 5 and finish the game on Normal Difficulty or higher with 3 or fewer Lives",
            points = 25
        )

    // Deathless Mission Clear
        achievement( id = 214673, trigger = triggerDeathlessMission(1),
            title = "Mission 1 Deathless",
            description = "Complete Mission 1 without losing a life on Normal Difficulty or higher with 3 or fewer Lives",
            points = 5
        )
        achievement( id = 214676, trigger = triggerDeathlessMission(2),
            title = "Mission 2 Deathless",
            description = "Complete Mission 2 without losing a life on Normal Difficulty or higher with 3 or fewer Lives",
            points = 5
        )
        achievement( id = 214679, trigger = triggerDeathlessMission(3),
            title = "Mission 3 Deathless",
            description = "Complete Mission 3 without losing a life on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214682, trigger = triggerDeathlessMission(4),
            title = "Mission 4 Deathless",
            description = "Complete Mission 4 without losing a life on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214685, trigger = triggerDeathlessMission(5),
            title = "Mission 5 Deathless",
            description = "Complete Mission 5 without losing a life on Normal Difficulty or higher with 3 or fewer Lives",
            points = 25
        )
    // Magicless Mission Clear
        achievement( id = 214674, trigger = trigerMagiclessMission(1),
            title = "Mission 1 Magicless",
            description = "Complete Mission 1 without using Magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 5
        )
        achievement( id = 214677, trigger = trigerMagiclessMission(2),
            title = "Mission 2 Magicless",
            description = "Complete Mission 2 without using Magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 5
        )
        achievement( id = 214680, trigger = trigerMagiclessMission(3),
            title = "Mission 3 Magicless",
            description = "Reach the Boss of Mission 3 without using Magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214683, trigger = trigerMagiclessMission(4),
            title = "Mission 4 Magicless",
            description = "Complete Mission 4 without using Magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214686, trigger = trigerMagiclessMission(5),
            title = "Mission 5 Magicless",
            description = "Complete Mission 5 without using Magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 25
        )
    // Melee Mission Clear
        achievement( id = 214675, trigger = triggerMeeleeOnlyMission(1),
            title = "Mission 1 Melee Only",
            description = "Reach the boss of Mission 1 using only melee attacks and magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214678, trigger = triggerMeeleeOnlyMission(2),
            title = "Mission 2 Melee Only",
            description = "Reach the boss of Mission 2 using only melee attacks and magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214681, trigger = triggerMeeleeOnlyMission(3),
            title = "Mission 3 Melee Only",
            description = "Reach the boss of Mission 3 using only melee attacks and magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214684, trigger = triggerMeeleeOnlyMission(4),
            title = "Mission 4 Melee Only",
            description = "Reach the boss of Mission 4 using only melee attacks and magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 25
        )
        achievement( id = 214687, trigger = triggerMeeleeOnlyMission(5),
            title = "Mission 5 Melee Only",
            description = "Reach the boss of Mission 5 using only melee attacks and magic on Normal Difficulty or higher with 3 or fewer Lives",
            points = 25
        )
    // Limit Attack Stage Clears
        achievement( id = 214692, trigger = triggerMagicBonus(),
            title = "Magic Bonus",
            description = "Complete any round without using your magic",
            points = 3
        )
        achievement( id = 214693, trigger = triggerMeleeBonus(),
            title = "Melee Bonus",
            description = "Complete any round without firing a single shot",
            points = 5
        )
        achievement( id = 214668, trigger = triggerBoss1MeleeOnly(),
            title = "Defeat Ken-Oh Melee Only",
            description = "Defeat Ken-Oh using only melee attacks on Normal Difficulty or higher with 3 or fewer Lives",
            points = 10
        )
        achievement( id = 214671, trigger = triggerBoss3FristTry(),
            title = "Defeat Mandara Deathless",
            description = "Defeat Mandara on your first time entering the boss room on Normal Difficulty or higher",
            points = 10
        )
    // Other
        achievement( id = 214688, trigger = triggerPerfectBonusStage(),
            title = "Perfect Bonus Stage",
            description = "Hit every ninja during a bonus stage and earn an extra life",
            points = 10
        )
        achievement( id = 214689, trigger = triggerScore100K(),
            title = "Score 100,000",
            description = "Score 100,000 points on your very First Credit on Normal Difficulty or higher",
            points = 10
        )
    // One Credit Clears
        achievement( id = 214664, trigger = trigger1CC(DIFFICULTY_NORMAL, 3, ENEMY_SPEED_SLOW),
            title = "1 Credit Completion",
            description = "Beat the game without using a continue on Normal Difficulty or higher with 3 or fewer Lives",
            points = 25
        )
        achievement( id = 214665, trigger = trigger1CC(DIFFICULTY_HARDEST, 2, ENEMY_SPEED_FAST),
            title = "1 Credit Completion Hardest",
            description = "Beat the game without using a continue on Hardest difficulty with 2 Lives and Fast Enemy Bullets",
            points = 50
        )
// #endregion Achievements

// #region Leaderboards
    // High Score Default Settings
    leaderboard(
        id = 33751,
        title = "High Score Arcade",
        description = "Get the highest score on your First Credit on Normal Difficulty, 3 Lives, and Slow Bullet Speed",
        start = 
            stateAttractMode() == FALSE
            && dipSwitchDifficulty() == DIFFICULTY_NORMAL
            && dipSwitchLives() == 3
            && dipSwitchEnemySpeed() == ENEMY_SPEED_SLOW
            && stateTwoPlayerGame() != TRUE
            && creditsUsed() == 1
            && (
                ( prev(lives()) > 0 && lives() == 0 )
                ||
                ( mission() == 5 && missionStage() == MISSION[5]["BOSS"] && frameBossHealthZeroed() )
            )
        ,
        cancel = always_false(),
        submit = always_true(),
        value = scoreBCD(),
        format = "SCORE"
    )

    // High Score Hardest Settings
    leaderboard(
        id = 33752,
        title = "High Score Hardest",
        description = "Get the highest score on your First Credit on Hardest Difficulty, 2 Lives, and Fast Bullet Speed",
        start = 
            stateAttractMode() == FALSE
            && dipSwitchDifficulty() == DIFFICULTY_HARDEST
            && dipSwitchLives() == 2
            && dipSwitchEnemySpeed() == ENEMY_SPEED_FAST
            && stateTwoPlayerGame() != TRUE
            && creditsUsed() == 1
            && (
                ( prev(lives()) > 0 && lives() == 0 )
                ||
                ( mission() == 5 && missionStage() == MISSION[5]["BOSS"] && frameBossHealthZeroed() )
            )
        ,
        cancel = always_false(),
        submit = always_true(),
        value = scoreBCD(),
        format = "SCORE"
    )

    // Time Attack Default Settings
    leaderboard(
        id = 33753,
        title = "Time Attack Arcade",
        description = "Complete the game in the fastest time on Normal Difficulty with 3 Lives, and Slow Bullet Speed",
        start = 
            dipSwitchDifficulty() == DIFFICULTY_NORMAL
            && dipSwitchLives() == 3
            && dipSwitchEnemySpeed() == ENEMY_SPEED_SLOW
            && stateTwoPlayerGame() != TRUE
            && mission() == 1
            && missionStage() == MISSION[1]["STAGE"][1]
            && prev(stateAttractMode()) == TRUE && stateAttractMode() == FALSE
        ,
        cancel =
            prev(stateAttractMode()) == FALSE && stateAttractMode() == TRUE
        ,
        submit = 
            mission() == 5 
            && missionStage() == MISSION[5]["BOSS"] 
            && frameBossHealthZeroed()
        ,
        value = always_true(),
        format = "FRAMES",
        lower_is_better = true
    )

    // Time Attack Hardest
    leaderboard(
        id = 33754,
        title = "Time Attack Hardest",
        description = "Complete the game in the fastest time on Hardest Difficulty with 2 Lives, and Fast Bullet Speed",
        start = 
            dipSwitchDifficulty() == DIFFICULTY_HARDEST
            && dipSwitchLives() == 2
            && dipSwitchEnemySpeed() == ENEMY_SPEED_FAST
            && stateTwoPlayerGame() != TRUE
            && mission() == 1
            && missionStage() == MISSION[1]["STAGE"][1]
            && prev(stateAttractMode()) == TRUE && stateAttractMode() == FALSE
        ,
        cancel =
            prev(stateAttractMode()) == FALSE && stateAttractMode() == TRUE
        ,
        submit = 
            mission() == 5 
            && missionStage() == MISSION[5]["BOSS"] 
            && frameBossHealthZeroed()
        ,
        value = always_true(),
        format = "FRAMES",
        lower_is_better = true
    )
// #endregion Leaderboards

// #region RichPresence
    rich_presence_conditional_display(
        stateAttractMode() == FALSE && lives() == 0,
        "Mission {0} • Game Over • Used {2} Credits  • Score {3}",
        rich_presence_value("Mission", mission()),
        rich_presence_value("Lives", lives()-1),
        rich_presence_value("Credits", creditsUsed()),
        rich_presence_macro("Score", scoreBCD())
    )
    // Mission 2 • Lives 3 • Used 4 Credits • 12911000
    rich_presence_conditional_display(
        stateAttractMode() == FALSE,
        "Mission {0} • Lives {1} • Used {2} Credits  • Score {3}",
        rich_presence_value("Mission", mission()),
        rich_presence_value("Lives", lives()-1),
        rich_presence_value("Credits", creditsUsed()),
        rich_presence_macro("Score", scoreBCD())
    )

    rich_presence_display("In Attract Mode")
// #endregion RichPresence