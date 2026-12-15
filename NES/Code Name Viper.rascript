// Code Name Viper (NES)
// #ID = 1626

// #region Memory Locations
    TRUE = 0x01
    FALSE = 0x00
    function tilesetLoaded() => word(0x00f4)
        TILESET_MAIN_MENU = 0x7a6a
        TILESET_PASSWORD_SCREEN = 0x7474
        TILESET_GAME_OVER = 0x0e74
        TILESET_FIRST_CUTSCENE = 0x7872
    function demoMode() => bit7(0x00b0)
    function soundTrigger() => byte(0x00b6)
        SOUND_MUSIC_STAGE_1_AND_2 = 0x00
    function stageScrollX() => word(0x0032)
    function stageScrollY() => word(0x0034) 
    function difficulty() => byte(0x06de)
        DIFFICULTY_EASY = 0x00
        DIFFICULTY_NORMAL = 0x01
        DIFFICULTY_HARD = 0x02
    function password() => byte(0x00b4)
    function stageClearSequence() => byte(0x007e)

    function playerActive() => byte(0x0302)
        PLAYER_ACTIVE_TRUE = 0xff
        PLAYER_ACTIVE_FALSE = 0x00
    function playerAction() => byte(0x0300)
        PLAYER_ACTION_FIRST_CUTSCENE = 0x15
        PLAYER_ACTION_LEVEL_COMPLETED = 0x1e
        PLAYER_ACTION_THROW_BOMB = 0x1b
        PLAYER_ACTION_WALK_TO_EXIT = 0x1a

    function area() => byte(0x0031)
        AREA_1 = 0x00
        AREA_2 = 0x01
        AREA_3 = 0x02
        AREA_4 = 0x03
        AREA_5 = 0x04
        AREA_6 = 0x05
        AREA_7 = 0x06
        AREA_8 = 0x07
        AREA_FINAL_BOSS = 0x08
        AREA_GAME_ENDING = 0x09
    function lives() => byte(0x06e8)
    function credits() => byte(0x0756)
    function timeRemaining() => byte(0x06e6)
    function timeRemainingFrames() => byte(0x00ee)
    function bombsFound() => byte(0x06ee)
    function boyFound() => byte(0x06ec)
    function girlFound() => byte(0x06f0)
    function skeletonFound() => byte(0x06ea)
    function health() => byte(0x06f8)
    function maxHealth() => byte(0x06e4)
    function normalBullets() => word(0x06e0)
    function superBullets() => word(0x06e2)
    function score() => byte(0x0088)*10 + byte(0x0089)*100 + byte(0x008a)*1000 + byte(0x008b)*10000 + byte(0x008c)*100000 + byte(0x008d)*1000000
    function rescueTotal() => byte(0x0758)
// #endregion Memory Locations

// #region Triggers
    function triggerFindBombArea(area) {
        return
            demoMode() == FALSE &&
            playerActive() == PLAYER_ACTIVE_TRUE &&
            area() == area && 
            bombsFound() == prev(bombsFound()) + 1
    }

    function triggerFindBoy() {
        return
            demoMode() == FALSE &&
            playerActive() == PLAYER_ACTIVE_TRUE &&
            boyFound() == prev(boyFound()) + 1
    }

    function triggerFindGirl() {
        return
            demoMode() == FALSE &&
            playerActive() == PLAYER_ACTIVE_TRUE &&
            girlFound() == prev(girlFound()) + 1
    }

    function triggerFindSkeleton() {
        return
            demoMode() == FALSE &&
            playerActive() == PLAYER_ACTIVE_TRUE &&
            skeletonFound() == prev(skeletonFound()) + 1
    }

    function triggerMaxHealth(targetHealth) {
        return
            demoMode() == FALSE &&
            playerActive() == PLAYER_ACTIVE_TRUE &&
            prev(maxHealth()) != maxHealth() &&
            maxHealth() >= targetHealth
    }

    function triggerLives(targetLives) {
        return
            demoMode() == FALSE &&
            prev(lives()) != 0 &&
            prev(lives()) < targetLives &&
            lives() >= targetLives
    }

    function triggerRescueTotal(total) {
        return
            unless(demoMode() != FALSE) &&
            unless(playerActive() != PLAYER_ACTIVE_TRUE) &&
            prev(rescueTotal()) + prev(bombsFound()) + prev(girlFound()) + prev(boyFound()) == total - 1 &&
            measured(
                rescueTotal() + bombsFound() + girlFound() + boyFound() == total
            )
    }

    function triggerNormalBullets(count) {
        return
            unless(demoMode() != FALSE) &&
            unless(playerActive() != PLAYER_ACTIVE_TRUE) &&
            prev(normalBullets()) < count &&
            normalBullets() >= count
    }

    function triggerSuperBullets(count) {
        return
            unless(demoMode() != FALSE) &&
            unless(playerActive() != PLAYER_ACTIVE_TRUE) &&
            prev(superBullets()) < count &&
            superBullets() >= count
    }

    function triggerScore(score) {
        return
            demoMode() == FALSE &&
            lives() != 0 &&
            prev(score()) < score &&
            score() >= score
    }

    function triggerClearArea(area) {
        return
            demoMode() == FALSE &&
            playerActive() == PLAYER_ACTIVE_TRUE &&
            area() == area &&
            prev(playerAction()) != PLAYER_ACTION_LEVEL_COMPLETED &&
            playerAction() == PLAYER_ACTION_LEVEL_COMPLETED
    }

    function triggerBossPrepared() {
        return
            demoMode() == FALSE &&
            playerActive() == PLAYER_ACTIVE_TRUE &&
            lives() >= 6 &&
            normalBullets() >= 300 &&
            superBullets() >= 300 &&
            prev(area()) != AREA_8 &&
            area() == AREA_FINAL_BOSS
    }

    function triggerRescueTotalEnd(tagetRescue) {
        return
            demoMode() == FALSE &&
            playerActive() == PLAYER_ACTIVE_TRUE &&
            rescueTotal() >= tagetRescue &&
            area() == AREA_FINAL_BOSS &&
            prev(playerAction()) != PLAYER_ACTION_LEVEL_COMPLETED &&
            playerAction() == PLAYER_ACTION_LEVEL_COMPLETED
    }

    function triggerNoDeathRun() {
        return
            once(
                demoMode() == FALSE &&
                lives() != 0 &&
                area() == AREA_1 &&
                stageScrollX() == 0x0400 && 
                stageScrollY() == 0x09c0 &&
                timeRemaining() == 200 &&
                prev(timeRemainingFrames()) == 60 && timeRemainingFrames() == 59
            ) &&
            never(
                lives() < prev(lives())
            ) &&
            trigger_when(
                area() == AREA_FINAL_BOSS &&
                prev(playerAction()) != PLAYER_ACTION_LEVEL_COMPLETED &&
                playerAction() == PLAYER_ACTION_LEVEL_COMPLETED
            )
    }
// #endregion Triggers

// #region Achievements
    // Bomb Achievements
        achievement(id=15369, trigger=triggerFindBombArea(AREA_1),
            title="Jungle Ordnance", 
            description="Obtain the Bomb in Area 1",
            points=2
        )
        achievement(id=15370, trigger=triggerFindBombArea(AREA_2),
            title="Warehouse Cache", 
            description="Obtain the Bomb in Area 2",
            points=2
        )
        achievement(id=15371, trigger=triggerFindBombArea(AREA_3),
            title="Ruins Contraband", 
            description="Obtain the Bomb in Area 3",
            points=3
        )
        achievement(id=15372, trigger=triggerFindBombArea(AREA_4),
            title="Totem Armory", 
            description="Obtain the Bomb in Area 4",
            points=3
        )
        achievement(id=15373, trigger=triggerFindBombArea(AREA_5),
            title="Subterranean Stash", 
            description="Obtain the Bomb in Area 5",
            points=3
        )
        achievement(id=15374, trigger=triggerFindBombArea(AREA_6),
            title="Lab Payload", 
            description="Obtain the Bomb in Area 6",
            points=3
        )
        achievement(id=15375, trigger=triggerFindBombArea(AREA_7),
            title="Factory Charge", 
            description="Obtain the Bomb in Area 7",
            points=3
        )
    // Health Extended Achievements
        achievement(id=15376, trigger=triggerMaxHealth(3),
            title="Field Hardened", 
            description="Expand your max energy once",
            points=5
        )
        achievement(id=15377, trigger=triggerMaxHealth(4),
            title="Peak Conditioning", 
            description="Expand your max energy to 4 points",
            points=10
        )
    // Boy, Girl, Skeleton Achievements
        achievement(id=15386, points= 2, title="Child Protection", description="Open a door that has a boy behind it", trigger=triggerFindBoy()) 
        achievement(id=15387, points= 2, title="Ladies' Man", description="Open a door that has a girl behind it", trigger=triggerFindGirl())
        achievement(id=15385, points= 1, title="Grim Discovery", description="Open a door that has a skeleton behind it", trigger=triggerFindSkeleton())
    // Rescue Achievements
        achievement(id=15378, points= 5, title="Search and Rescue", description="Rescue 4 hostages in a single credit", trigger=triggerRescueTotal(4))
        achievement(id=15379, points= 5, title="Field Liberator", description="Rescue 7 hostages in a single credit", trigger=triggerRescueTotal(7))
        achievement(id=15380, points=10, title="Extraction Specialist", description="Rescue 11 hostages in a single credit", trigger=triggerRescueTotal(11))
        achievement(id=15381, points=10, title="Hostage Hero", description="Rescue 15 hostages in a single credit", trigger=triggerRescueTotal(15))
        achievement(id=15382, points=10, title="Guardian Angel", description="Rescue 20 hostages in a single credit", trigger=triggerRescueTotal(20))
        achievement(id=15384, points=25, title="No One Left Behind", description="Rescue 29 hostages in a single credit", trigger=triggerRescueTotal(29))
    // Lives Achievements
        achievement(id=15391, points=25, title="One-Man Army", description="Have 6 extra lives", trigger=triggerLives(7))
    // Bullet Achievements
        achievement(id=15394, points= 3, title="Handgun Ammo", description="Have 200 handgun bullets", trigger=triggerNormalBullets(200))
        achievement(id=15395, points= 5, title="More Handgun Ammo", description="Have 250 handgun bullets", trigger=triggerNormalBullets(250))
        achievement(id=15396, points=10, title="Lots of Handgun Ammo", description="Have 300 handgun bullets", trigger=triggerNormalBullets(300))
        achievement(id=15398, points= 3, title="Machine Gun Ammo", description="Have 200 machine gun bullets", trigger=triggerSuperBullets(200))
        achievement(id=15399, points= 5, title="More Machine Gun Ammo", description="Have 250 machine gun bullets", trigger=triggerSuperBullets(250))
        achievement(id=15400, points=10, title="Lots of Machine Gun Ammo", description="Have 300 machine gun bullets", trigger=triggerSuperBullets(300))
    // Score Achievements
        achievement(id=15401, points= 5, title="Junior Agent", description="Score 10,000 points", trigger=triggerScore(10000))
        achievement(id=15405, points=25, title="Special Agent", description="Score 90,000 points", trigger=triggerScore(90000))
    // Progression Achievements
        achievement(id=15358, points= 5, type = "progression", title="The Jungle", description="Clear Area 1", trigger=triggerClearArea(AREA_1))
        achievement(id=15359, points= 5, type = "progression", title="The Warehouse", description="Clear Area 2", trigger=triggerClearArea(AREA_2))
        achievement(id=15360, points=10, type = "progression", title="The Castle Ruins", description="Clear Area 3", trigger=triggerClearArea(AREA_3))
        achievement(id=15361, points=10, type = "progression", title="The Totems", description="Clear Area 4", trigger=triggerClearArea(AREA_4))
        achievement(id=15362, points=10, type = "progression", title="The Sewers", description="Clear Area 5", trigger=triggerClearArea(AREA_5))
        achievement(id=15363, points=10, type = "progression", title="The Laboratory", description="Clear Area 6", trigger=triggerClearArea(AREA_6))
        achievement(id=15364, points=25, type = "progression", title="The Factory", description="Clear Area 7", trigger=triggerClearArea(AREA_7))
        achievement(id=15365, points=10, type = "progression", title="The Stronghold", description="Clear Area 8", trigger=triggerClearArea(AREA_8))
        achievement(id=15366, points=25, type = "win_condition", title="The Final Battle", description="Kill Jones and beat the game", trigger=triggerClearArea(AREA_FINAL_BOSS))
    // Various Achievements
        achievement(id=15392, points=25, title="Overprepared", description="Face the final boss with at least 6 lives, 300 handgun bullets and 300 machine gun bullets", trigger=triggerBossPrepared())
        achievement(id=15367, points=50, title="We're Going Home", description="Complete the game with a total rescue count of 29", trigger=triggerRescueTotalEnd(29))
        achievement(id=15368, points=50, title="Viper Elite", description="Complete the game without dying", trigger=triggerNoDeathRun())
// #endregion Achievements

// #region Leaderboards
    // Score Attack
        leaderboard(
            id = 87677,
            title = "Score Attack [Normal]",
            description = "Earn the highest score possible by the end of the game on Normal mode.",
            format = "SCORE",
            start = 
                demoMode() == FALSE &&
                playerActive() == PLAYER_ACTIVE_TRUE &&
                difficulty() == DIFFICULTY_NORMAL &&
                lives() != 0 &&
                prev(area()) == AREA_FINAL_BOSS &&
                area() == AREA_GAME_ENDING,
            cancel = always_false(),
            submit = always_true(),
            value = score() + timeRemaining()*10
        )

        leaderboard(
            id = 87653,
            title = "Score Attack [Difficult]",
            description = "Earn the highest score possible by the end of the game on Difficult mode.",
            format = "SCORE",
            start = 
                demoMode() == FALSE &&
                playerActive() == PLAYER_ACTIVE_TRUE &&
                difficulty() == DIFFICULTY_HARD &&
                lives() != 0 &&
                prev(area()) == AREA_FINAL_BOSS &&
                area() == AREA_GAME_ENDING,
            cancel = always_false(),
            submit = always_true(),
            value = score() + timeRemaining()*10
        )
    
    // Time Attack
    leaderboard(
        id = 87678,
        title = "Time Attack [Normal]",
        description = "Finish the game in the fastest time possible on the Normal mode.",
        format = "FRAMES",
        lower_is_better = true,
        start = 
            demoMode() == FALSE &&
            area() == AREA_1 &&
            difficulty() == DIFFICULTY_NORMAL &&
            prev(tilesetLoaded()) == TILESET_MAIN_MENU && 
            tilesetLoaded() == TILESET_FIRST_CUTSCENE,
        cancel = 
            demoMode() == TRUE || 
            tilesetLoaded() == TILESET_MAIN_MENU,
        submit = 
            prev(area()) == AREA_FINAL_BOSS &&
            area() == AREA_GAME_ENDING,
        value = 
            measured(always_true()) &&
            unless(stageClearSequence() == 0xff)
    )

    leaderboard(
        id = 87679,
        title = "Time Attack [Difficult]",
        description = "Finish the game in the fastest time possible on the Difficult mode.",
        format = "FRAMES",
        lower_is_better = true,
        start = 
            demoMode() == FALSE &&
            area() == AREA_1 &&
            difficulty() == DIFFICULTY_HARD &&
            prev(tilesetLoaded()) == TILESET_MAIN_MENU && 
            tilesetLoaded() == TILESET_FIRST_CUTSCENE,
        cancel = 
            demoMode() == TRUE || 
            tilesetLoaded() == TILESET_MAIN_MENU,
        submit = 
            prev(area()) == AREA_FINAL_BOSS &&
            area() == AREA_GAME_ENDING,
        value = 
            measured(always_true())
    )

    // Precision Operative 
    leaderboard(
        id = 87651,
        title = "Precision Operative [Normal]",
        description = "Beat the game while firing as few bullets as possible on the Normal mode.",
        format = "VALUE",
        lower_is_better = true,
        start = 
            demoMode() == FALSE &&
            area() == AREA_1 &&
            difficulty() == DIFFICULTY_NORMAL &&
            area() == AREA_1 &&
            stageScrollX() == 0x0400 && 
            stageScrollY() == 0x09c0 &&
            timeRemaining() == 200 &&
            prev(timeRemainingFrames()) == 60 && timeRemainingFrames() == 59
        cancel = 
            demoMode() == TRUE || 
            tilesetLoaded() == TILESET_MAIN_MENU,
        submit = 
            prev(area()) == AREA_FINAL_BOSS &&
            area() == AREA_GAME_ENDING,
        value = 
            tally(0,
                prev(normalBullets()) > normalBullets(),
                prev(superBullets()) > superBullets()
            )
    )

    leaderboard(
        id = 87652,
        title = "Precision Operative [Difficult]",
        description = "Beat the game while firing as few bullets as possible on the Difficult mode.",
        format = "VALUE",
        lower_is_better = true,
        start = 
            demoMode() == FALSE &&
            area() == AREA_1 &&
            difficulty() == DIFFICULTY_HARD &&
            prev(tilesetLoaded()) == TILESET_MAIN_MENU && 
            tilesetLoaded() == TILESET_FIRST_CUTSCENE,
        cancel = 
            demoMode() == TRUE || 
            tilesetLoaded() == TILESET_MAIN_MENU,
        submit = 
            prev(area()) == AREA_FINAL_BOSS &&
            area() == AREA_GAME_ENDING,
        value = 
            tally(0,
                prev(normalBullets()) > normalBullets(),
                prev(superBullets()) > superBullets()
            )
    )
// #endregion Leaderboards

// #region Rich Presence
    areaNameLookup = {
        0x00: "Area 1: Jungle",
        0x01: "Area 2: Warehouse",
        0x02: "Area 3: Castle Ruins",
        0x03: "Area 4: Totems",
        0x04: "Area 5: Sewers",
        0x05: "Area 6: Laboratory",
        0x06: "Area 7: Factory",
        0x07: "Area 8: Stronghold",
        0x08: "Final Fight",
        0x09: "Game Ending"
    }

    // Password Screen
    rich_presence_conditional_display(
        tilesetLoaded() == TILESET_PASSWORD_SCREEN,
        "In Password Screen"
    )

    // Game Over Screen
    rich_presence_conditional_display(
        tilesetLoaded() == TILESET_GAME_OVER,
        "{0} · Game Over · {1} Credits",
        rich_presence_lookup("Area", area(), areaNameLookup, "Unknown Area"),
        rich_presence_value("Credits", credits())
    )

    rich_presence_conditional_display(
        area() == AREA_GAME_ENDING,
        "Game Ending · Score {0}",
        rich_presence_macro("Score", score())   
    )

    rich_presence_conditional_display(
        tilesetLoaded() != TILESET_MAIN_MENU && demoMode() != TRUE,
        "{0} · {1} Lives · {2} Credits · Score {3}",
        rich_presence_lookup("Area", area(), areaNameLookup, "Unknown Area"),
        rich_presence_value("Lives", lives()),
        rich_presence_value("Credits", credits()),
        rich_presence_macro("Score", score())
    )

    rich_presence_display("In Attract Mode")
// #endregion Rich Presence
