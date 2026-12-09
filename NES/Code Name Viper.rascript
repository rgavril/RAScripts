// Code Name Viper (NES)
// #ID = 1626

// #region Memory Locations
    TRUE = 0x01
    FALSE = 0x00
    function tilesetLoaded() => word(0x00f4)
        TILESET_MAIN_MENU = 0x7a6a
        TILESET_PASSWORD_SCREEN = 0x7474
    function demoMode() => bit7(0x00b0)
    
    function playerActive() => byte(0x0302)
        PLAYER_ACTIVE_TRUE = 0xff
        PLAYER_ACTIVE_FALSE = 0x00
    function playerAction() => byte(0x0300)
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
    function bombsFound() => byte(0x06ee)
    function boyFound() => byte(0x06ec)
    function girlFound() => byte(0x06f0)
    function skeletonFound() => byte(0x06ea)
    function health() => byte(0x06f8)
    function maxHealth() => byte(0x06e4)
    function normalBullets() => word(0x06e0)
    function superBullets() => word(0x06e2)
    function score() => byte(0x0088)*10 + byte(0x0089)*100 + byte(0x008a)*1000 + byte(0x008b)*10000 + byte(0x008c)*100000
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
// #endregion Triggers

// #region Achievements
    // Bomb Achievements
        achievement(id=15369, points= 2, title="Stage 1 Bomb!", description="Get Bomb on Stage 1!", trigger=triggerFindBombArea(AREA_1))
        achievement(id=15370, points= 2, title="Stage 2 Bomb!", description="Get Bomb on Stage 2!", trigger=triggerFindBombArea(AREA_2))
        achievement(id=15371, points= 3, title="Stage 3 Bomb!", description="Get Bomb on Stage 3!", trigger=triggerFindBombArea(AREA_3))
        achievement(id=15372, points= 3, title="Stage 4 Bomb!", description="Get Bomb on Stage 4!", trigger=triggerFindBombArea(AREA_4))
        achievement(id=15373, points= 3, title="Stage 5 Bomb!", description="Get Bomb on Stage 5!", trigger=triggerFindBombArea(AREA_5))
        achievement(id=15374, points= 3, title="Stage 6 Bomb!", description="Get Bomb on Stage 6!", trigger=triggerFindBombArea(AREA_6))
        achievement(id=15375, points= 3, title="Stage 7 Bomb!", description="Get Bomb on Stage 7!", trigger=triggerFindBombArea(AREA_7))
    // Health Extended Achievements
        achievement(id=15376, points= 5, title="Energy Up!", description="Expand your max energy!", trigger=triggerMaxHealth(3))
        achievement(id=15377, points=10, title="Filled Energy!", description="Expand your max energy to 4!", trigger=triggerMaxHealth(4))
    // Boy, Girl, Skeleton Achievements
        achievement(id=15386, points= 2, title="Help a Boy!", description="Save the Boy!", trigger=triggerFindBoy()) 
        achievement(id=15387, points= 2, title="Help a Girl!", description="Save the Girl!", trigger=triggerFindGirl())
        achievement(id=15385, points= 1, title="Too Late!", description="The hostage is dead!", trigger=triggerFindSkeleton())
    // Rescue Achievements
        achievement(id=15378, points= 5, title="Rescue 4!", description="Rescue 4 hostages in total!", trigger=triggerRescueTotal(4))
        achievement(id=15379, points= 5, title="Rescue 7!", description="Rescue 7 hostages in total!", trigger=triggerRescueTotal(7))
        achievement(id=15380, points=10, title="Rescue 11!", description="Rescue 11 hostages in total!", trigger=triggerRescueTotal(11))
        achievement(id=15381, points=10, title="Rescue 15!", description="Rescue 15 hostages in total!", trigger=triggerRescueTotal(15))
        achievement(id=15382, points=10, title="Rescue 20!", description="Rescue 20 hostages in total!", trigger=triggerRescueTotal(20))
        achievement(id=15384, points=25, title="Rescue 29!", description="Rescue 29 hostages in total!", trigger=triggerRescueTotal(29))
    // Lives Achievements
        achievement(id=15391, points=25, title="Filled Lives!", description="Obtain 6 Lives!", trigger=triggerLives(6))
    // Bullet Achievements
        achievement(id=15394, points= 3, title="200 Bullets!", description="Get 200 Normal Bullets!", trigger=triggerNormalBullets(200))
        achievement(id=15395, points= 5, title="250 Bullets!", description="Get 250 Normal Bullets!", trigger=triggerNormalBullets(250))
        achievement(id=15396, points=10, title="300 Bullets!", description="Get 300 Normal Bullets!", trigger=triggerNormalBullets(300))
        achievement(id=15398, points= 3, title="200 Super Bullets!", description="Get 200 Super Bullets!", trigger=triggerSuperBullets(200))
        achievement(id=15399, points= 5, title="250 Super Bullets!", description="Get 250 Super Bullets!", trigger=triggerSuperBullets(250))
        achievement(id=15400, points=10, title="300 Super Bullets!", description="Get 300 Super Bullets!", trigger=triggerSuperBullets(300))
    // Score Achievements
        achievement(id=15401, points= 5, title="10k", description="Get 10.000 points!", trigger=triggerScore(10000))
        achievement(id=15405, points=25, title="90k", description="Get 90.000 points!", trigger=triggerScore(90000))
    // Progression Achievements
        achievement(id=15358, points= 5, type = "progression", title="Stage 1!", description="Finish Stage 1!", trigger=triggerClearArea(AREA_1))
        achievement(id=15359, points= 5, type = "progression", title="Stage 2!", description="Finish Stage 2!", trigger=triggerClearArea(AREA_2))
        achievement(id=15360, points=10, type = "progression", title="Stage 3!", description="Finish Stage 3!", trigger=triggerClearArea(AREA_3))
        achievement(id=15361, points=10, type = "progression", title="Stage 4!", description="Finish Stage 4!", trigger=triggerClearArea(AREA_4))
        achievement(id=15362, points=10, type = "progression", title="Stage 5!", description="Finish Stage 5!", trigger=triggerClearArea(AREA_5))
        achievement(id=15363, points=10, type = "progression", title="Stage 6!", description="Finish Stage 6!", trigger=triggerClearArea(AREA_6))
        achievement(id=15364, points=25, type = "progression", title="Stage 7!", description="Finish Stage 7!", trigger=triggerClearArea(AREA_7))
        achievement(id=15365, points=10, type = "progression", title="Confront Jones!", description="Reach last boss!", trigger=triggerClearArea(AREA_8))
        achievement(id=15366, points=25, type = "win_condition", title="Mission Completed!", description="Kill Jones and beat the game!", trigger=triggerClearArea(AREA_FINAL_BOSS))
    // Various Achievements
        achievement(id=15392, points=25, title="Prepared for Jones!", description="Play Final Stage With 6 Lives, 300 Bullets and 300 Super Bullets!", trigger=triggerBossPrepared())
// #endregion Achievements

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

    rich_presence_conditional_display(
        tilesetLoaded() == TILESET_MAIN_MENU || demoMode() == TRUE,
        "In Attract Mode"
    )

    rich_presence_conditional_display(
        tilesetLoaded() == TILESET_PASSWORD_SCREEN,
        "In Password Screen"
    )

    rich_presence_conditional_display(
        tilesetLoaded() == 0x0e74,
        "{0} · Game Over · {1} Credits",
        rich_presence_lookup("Area", area(), areaNameLookup, "Unknown Area"),
        rich_presence_value("Credits", credits())
    )

    rich_presence_conditional_display(
        area() == 0x09,
        "Game Ending · Score {0}",
        rich_presence_macro("Score", score())   
    )

    // Area 4: Castle Ruins · 3 Lives · 2 Credits · Score 123450
    rich_presence_display(
        "{0} · {1} Lives · {2} Credits · Score {3}",
        rich_presence_lookup("Area", area(), areaNameLookup, "Unknown Area"),
        rich_presence_value("Lives", lives()),
        rich_presence_value("Credits", credits()),
        rich_presence_macro("Score", score())
    )
// #endregion Rich Presence
