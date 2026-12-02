// Chip 'n Dale: Rescue Rangers (NES)
// #ID = 1463

// #section Memory Addresses
    FALSE = 0x00
    TRUE = 0x01

    function stageIdBonus() => byte(0x0037)
    function stageId() => byte(0x0031)
        ZONE_0 = 0x00
        ZONE_A = 0x01
        ZONE_B = 0x02
        ZONE_C = 0x03
        ZONE_D = 0x04
        ZONE_E = 0x05
        ZONE_F = 0x06
        ZONE_G = 0x07
        ZONE_H = 0x08
        ZONE_I = 0x09
        ZONE_J = 0x0a
        ZONE_BONUS = 0x0d
    function stageSection() => byte(0x006e)
        ZONE_SECTION = {
            ZONE_0: [0x00, 0x01, 0x02, 0x18],
            ZONE_A: [0x00, 0x03],
            ZONE_B: [0x00, 0x04, 0x05, 0x06],
            ZONE_C: [0x00, 0x07, 0x19],
            ZONE_D: [0x00, 0x08, 0x09, 0x0a],
            ZONE_E: [0x00, 0x0b, 0x0c, 0x0d],
            ZONE_F: [0x00, 0x0e, 0x019],
            ZONE_G: [0x00, 0x0f, 0x10, 0x11],
            ZONE_H: [0x00, 0x17, 0x19],
            ZONE_I: [0x00, 0x12, 0x13, 0x14],
            ZONE_J: [0x00, 0x15, 0x16]
        }
    function stageClearTimer() => byte(0x006d)
    function loadedMusic() => byte(0x00d9)
        MUSIC_ATTRACT_MODE = 0x07
        MUSIC_MAP = 0x09
        MUSIC_BONUS = 0x0c
        MUSIC_GAME_OVER = 0x0b
    function soundQueueIndex() => byte(0x00db)
    function soundQueue(index) => byte(0x00dc + index)
        ZONE_MUSIC = {
            ZONE_0: 0x00,
            ZONE_A: 0x05,
            ZONE_B: 0x01,
            ZONE_C: 0x05,
            ZONE_D: 0x02,
            ZONE_E: 0x05,
            ZONE_F: 0x06,
            ZONE_G: 0x03,
            ZONE_H: 0x06,
            ZONE_I: 0x06,
            ZONE_J: 0x04,
            ZONE_BONUS: 0x0c
        }
    function player1InvincibilityFrames() => byte(0x005e)
    function player2InvincibilityFrames() => byte(0x005f)
    function player1Lives() => low4(0x005b4) * 10 + low4(0x05b6)
    function player2Lives() => low4(0x005e4) * 10 + low4(0x05e6)

    function player1Stars() => low4(0x05b0) * 10 + low4(0x05b2)
    function player2Stars() => low4(0x05e0) * 10 + low4(0x05e2)
    function player1Flowers00X() => low4(0x05ae)
    function player2Flowers00X() => low4(0x05de)
    function player1Flowers() => low4(0x05aa) * 100 + low4(0x05ac) * 10 + low4(0x05ae)
    function player2Flowers() => low4(0x05da) * 100 + low4(0x05dc) * 10 + low4(0x05de)
    function twoPlayerGame() => byte(0x0050)
    function demoPlay() => byte(0x00b8)
    function player1Active() => byte(0x04d0)
    function player2Active() => byte(0x04d1)
        PLAYER_IS_ACTIVE = 0x80
    function player1Character() => byte(0x0340)
        CHARACTER_CHIP = 0x01
        CHARACTER_DALE = 0x0d
    function continuesLeft() => byte(0x00f8)
    function player1Heart00X() => byte(0x0208)
    function player1Heart0X0() => byte(0x020c)
    function player1HeartX00() => byte(0x0210)
    function player2Heart00X() => byte(0x021c)
    function player2Heart0X0() => byte(0x0220)
    function player2HeartX00() => byte(0x0224)
        HEART_ON = 0x18
        HEART_OFF = 0xf8
    function player1Hearts() => 3 - (bit7(0x0208) + bit7(0x020c) + bit7(0x0210))
    function player2Hearts() => 3 - (bit7(0x021c) + bit7(0x0220) + bit7(0x0224))
    function player2Input() => byte(0x0017)
// #endsection Memory Addresses

// #section Frames
    function frameStageCompleted() {
        return
            prev(stageClearTimer()) == 0x00
            && stageClearTimer() != 0x00
    }

    function framePlayerDamaged(player) {
        if (player == 1) {
            return 
                prev(player1InvincibilityFrames()) == 0x00
                && player1InvincibilityFrames() == 0x3b
        } else if (player == 2) {
            return 
                prev(player2InvincibilityFrames()) == 0x00 
                && player2InvincibilityFrames() == 0x3b
        }
    }

    function framePlayerDeath(player) {
        if (player == 1) {
            return
                prev(player1Lives()) > player1Lives() || 
                player1InvincibilityFrames() == 0x40 || 
                loadedMusic() == MUSIC_GAME_OVER

        } else if (player == 2) {
            return 
                prev(player2Lives()) > player2Lives() || 
                player2InvincibilityFrames() == 0x40 || 
                loadedMusic() == MUSIC_GAME_OVER
        }
    }

    function frameMusicChangedTo(music) {
        return prev(loadedMusic()) != music && loadedMusic() == music
    }

    function frameStageStarted(zoneId) {
        zoneMusic = ZONE_MUSIC[zoneId]

        zoneSections = ZONE_SECTION[zoneId]
        zoneFirstSection = zoneSections[0]

        return 
            stageSection() == zoneFirstSection
            && soundQueue(soundQueueIndex()) == zoneMusic
    }

    function frameStageEnded(zoneId) {
        zoneSections = ZONE_SECTION[zoneId]
        zoneLastSection = array_pop(zoneSections)

        return
            stageId() == zoneId
            && stageSection() == zoneLastSection
            && frameStageCompleted()
    }
// #endsection Frames

// #section Triggers
    function triggerZoneClear(zone) {
        zoneSections = ZONE_SECTION[zone]
        lastZoneSection = array_pop(zoneSections)

        return
            stageId() == zone
            && frameStageEnded(zone)
    }

    function triggerZoneDamageless(zoneId) {
        primingCondition =
            frameStageStarted(zoneId)

        targetCondition =
            frameStageEnded(zoneId)

        cancelConditions = 
            never(stageId() != zoneId)
            && never(framePlayerDamaged(1))
            && never(framePlayerDamaged(2))

        return once(primingCondition) && cancelConditions && trigger_when(targetCondition)
    }

    function triggerZoneDeathless(zoneId) {
        primingCondition =
            frameStageStarted(zoneId)

        targetCondition =
            frameStageEnded(zoneId)

        cancelConditions = 
            never(stageId() != zoneId)
            && never(framePlayerDeath(1))
            && never(framePlayerDeath(2))

        return once(primingCondition) && cancelConditions && trigger_when(targetCondition)
    }

    function triggerFlowers(zone, count) {
        primingCondition =
            frameStageStarted(zone)

        targetCondition =
            tally(count,
                prev(player1Flowers00X()) != player1Flowers00X(),
                prev(player2Flowers00X()) != player2Flowers00X()
            )

        cancelConditions = 
            never(stageId() != zone)
            && never(framePlayerDeath(1))
            && never(framePlayerDeath(2))

        return measured(targetCondition, once(primingCondition)) && cancelConditions
    }

    function triggerStars(targetCount) {
        return 
            measured(
                tally(targetCount,
                    prev(player1Stars()) < player1Stars(),
                    prev(player2Stars()) < player2Stars()
                )
            )
            && never(framePlayerDeath(1))
            && never(framePlayerDeath(2))
            && never(demoPlay() == TRUE)
    }

    function triggerLives(targetLives) {
        return
            demoPlay() == FALSE
            && (
                (
                    player1Active() == PLAYER_IS_ACTIVE
                    && prev(player1Lives()) == targetLives - 1 
                    && player1Lives() == targetLives
                ) || (
                    player2Active() == PLAYER_IS_ACTIVE
                    && prev(player2Lives()) == targetLives - 1 
                    && player2Lives() == targetLives
                )
            )
    }

    function triggerChipAndDoll(zone) {
        primingCondition =
            player2HeartX00() == HEART_ON
            && frameStageStarted(zone)

        targetCondition =
            frameStageEnded(zone)

        cancelConditions = 
            never(stageId() != zone)
            && never(twoPlayerGame() == FALSE)
            && never(player2Input() != FALSE)
            && never(framePlayerDeath(1))
            && never(framePlayerDamaged(2))

        return once(primingCondition) && cancelConditions && trigger_when(targetCondition)
    }
// #endsection Triggers

// #section Achievements
    // Progression Achievements
    achievement(id = 11394, title = "The Lab", description = "Clear Zone 0", points = 3, trigger = triggerZoneClear(ZONE_0), type = "progression")
    achievement(id = 11395, title = "The Tree", description = "Clear Zone A", points = 2, trigger = triggerZoneClear(ZONE_A))
    achievement(id = 11396, title = "The Diner", description = "Clear Zone B", points = 3, trigger = triggerZoneClear(ZONE_B))
    achievement(id = 11397, title = "The Library", description = "Clear Zone C", points = 4, trigger = triggerZoneClear(ZONE_C))
    achievement(id = 11398, title = "The Toy Store", description = "Clear Zone D", points = 4, trigger = triggerZoneClear(ZONE_D))
    achievement(id = 11399, title = "The Park", description = "Clear Zone E", points = 5, trigger = triggerZoneClear(ZONE_E))
    achievement(id = 11400, title = "The Factory", description = "Clear Zone F", points = 5, trigger = triggerZoneClear(ZONE_F))
    achievement(id = 11401, title = "The Casino", description = "Clear Zone G", points = 5, trigger = triggerZoneClear(ZONE_G), type = "progression")
    achievement(id = 11402, title = "The Sewers", description = "Clear Zone H", points = 5, trigger = triggerZoneClear(ZONE_H), type = "progression")
    achievement(id = 11403, title = "The Bureau", description = "Clear Zone I", points = 5, trigger = triggerZoneClear(ZONE_I), type = "progression")
    achievement(id = 11404, title = "The Post Office", description = "Clear Zone J", points = 5, trigger = triggerZoneClear(ZONE_J), type = "win_condition")

    // Deathless Achievements
    achievement(id = 11405, title = "Monty's Lab Challenge", description = "Clear Zone 0 without dying", points = 5, trigger = triggerZoneDeathless(ZONE_0))
    achievement(id = 11406, title = "Monty's Tree Challenge", description = "Clear Zone A without dying", points = 10, trigger = triggerZoneDeathless(ZONE_A))
    achievement(id = 11407, title = "Monty's Diner Challenge", description = "Clear Zone B without dying", points = 10, trigger = triggerZoneDeathless(ZONE_B))
    achievement(id = 11408, title = "Monty's Library Challenge", description = "Clear Zone C without dying", points = 10, trigger = triggerZoneDeathless(ZONE_C))
    achievement(id = 11409, title = "Monty's Toy Store Challenge", description = "Clear Zone D without dying", points = 10, trigger = triggerZoneDeathless(ZONE_D))
    achievement(id = 11410, title = "Monty's Park Challenge", description = "Clear Zone E without dying", points = 10, trigger = triggerZoneDeathless(ZONE_E))
    achievement(id = 11411, title = "Monty's Factory Challenge", description = "Clear Zone F without dying", points = 4, trigger = triggerZoneDeathless(ZONE_F))
    achievement(id = 11412, title = "Monty's Casino Challenge", description = "Clear Zone G without dying", points = 10, trigger = triggerZoneDeathless(ZONE_G))
    achievement(id = 11413, title = "Monty's Sewers Challenge", description = "Clear Zone H without dying", points = 10, trigger = triggerZoneDeathless(ZONE_H))
    achievement(id = 11414, title = "Monty's Bureau Challenge", description = "Clear Zone I without dying", points = 10, trigger = triggerZoneDeathless(ZONE_I))
    achievement(id = 11415, title = "Monty's Post Office Challenge", description = "Clear Zone J without dying", points = 10, trigger = triggerZoneDeathless(ZONE_J))

    // Damageless Achievements
    achievement(id = 11416, title = "Zipper's Lab Challenge", description = "Clear Zone 0 without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_0))
    achievement(id = 11417, title = "Zipper's Tree Challenge", description = "Clear Zone A without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_A))
    achievement(id = 11418, title = "Zipper's Diner Challenge", description = "Clear Zone B without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_B))
    achievement(id = 11419, title = "Zipper's Library Challenge", description = "Clear Zone C without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_C))
    achievement(id = 11420, title = "Zipper's Toy Store Challenge", description = "Clear Zone D without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_D))
    achievement(id = 11421, title = "Zipper's Park Challenge", description = "Clear Zone E without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_E))
    achievement(id = 11422, title = "Zipper's Factory Challenge", description = "Clear Zone F without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_F))
    achievement(id = 11423, title = "Zipper's Casino Challenge", description = "Clear Zone G without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_G))
    achievement(id = 11424, title = "Zipper's Sewers Challenge", description = "Clear Zone H without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_H))
    achievement(id = 11425, title = "Zipper's Bureau Challenge", description = "Clear Zone I without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_I))
    achievement(id = 11426, title = "Zipper's Post Office Challenge", description = "Clear Zone J without taking damage", points = 10, trigger = triggerZoneDamageless(ZONE_J))

    // Flower Collecting Achievements
    achievement(id = 41610, title = "The Lab Philatelist", description = "Collect 55 single and pairs of flower stamps in Zone 0 without dying", points = 5, trigger = triggerFlowers(ZONE_0, 55))
    achievement(id = 41611, title = "The Tree Philatelist", description = "Collect 20 single and pairs of flower stamps in Zone A without dying", points = 10, trigger = triggerFlowers(ZONE_A, 20))
    achievement(id = 41612, title = "The Diner Philatelist", description = "Collect 74 single and pairs of flower stamps in Zone B without dying", points = 10, trigger = triggerFlowers(ZONE_B, 74))
    achievement(id = 41613, title = "The Library Philatelist", description = "Collect 60 single and pairs of flower stamps in Zone C without dying", points = 10, trigger = triggerFlowers(ZONE_C, 60))
    achievement(id = 41614, title = "The Toy Store Philatelist", description = "Collect 98 single and pairs of flower stamps in Zone D without dying", points = 10, trigger = triggerFlowers(ZONE_D, 98))
    achievement(id = 41615, title = "The Park Philatelist", description = "Collect 55 single and pairs of flower stamps in Zone E without dying", points = 10, trigger = triggerFlowers(ZONE_E, 55))
    achievement(id = 41616, title = "The Factory Philatelist", description = "Collect 60 single and pairs of flower stamps in Zone F without dying", points = 10, trigger = triggerFlowers(ZONE_F, 60))
    achievement(id = 41617, title = "The Casino Philatelist", description = "Collect 130 single and pairs of flower stamps in Zone G without dying", points = 10, trigger = triggerFlowers(ZONE_G, 130))
    achievement(id = 41618, title = "The Sewers Philatelist", description = "Collect 110 single and pairs of flower stamps in Zone H without dying", points = 10, trigger = triggerFlowers(ZONE_H, 110))
    achievement(id = 41619, title = "The Bureau Philatelist", description = "Collect 65 single and pairs of flower stamps in Zone I without dying", points = 10, trigger = triggerFlowers(ZONE_I, 65))
    achievement(id = 41620, title = "The Post Office Philatelist", description = "Collect 55 single and pairs of flower stamps in Zone J without dying", points = 10, trigger = triggerFlowers(ZONE_J, 55))

    // Star Collection Achievements
    achievement(id = 41629, title = "One-Star Squirrel", description = "Pick up 7 stars without dying", points = 5, trigger = triggerStars(7))
    achievement(id = 41630, title = "Two-Star Squirrel", description = "Pick up 15 stars without dying", points = 5, trigger = triggerStars(15))
    achievement(id = 41631, title = "Three-Star Squirrel", description = "Pick up 25 stars without dying", points = 10, trigger = triggerStars(25))
    achievement(id = 41632, title = "Four-Star Squirrel", description = "Pick up 50 stars without dying", points = 25, trigger = triggerStars(50))
    achievement(id = 41633, title = "Five-Star Squirrel", description = "Pick up 75 stars without dying", points = 50, trigger = triggerStars(75))

    // Chip and Doll Achievements
    achievement(id = 41621, title = "The Adventures of Chip 'n Doll 0", description = "Clear Zone 0 as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 10, trigger = triggerChipAndDoll(ZONE_0))
    achievement(id = 41622, title = "The Adventures of Chip 'n Doll A", description = "Clear Zone A as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 25, trigger = triggerChipAndDoll(ZONE_A))
    achievement(id = 43809, title = "The Adventures of Chip 'n Doll B", description = "Clear Zone B as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 25, trigger = triggerChipAndDoll(ZONE_B))
    achievement(id = 41623, title = "The Adventures of Chip 'n Doll C", description = "Clear Zone C as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 25, trigger = triggerChipAndDoll(ZONE_C))
    achievement(id = 41624, title = "The Adventures of Chip 'n Doll D", description = "Clear Zone D as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 25, trigger = triggerChipAndDoll(ZONE_D))
    achievement(id = 41625, title = "The Adventures of Chip 'n Doll F", description = "Clear Zone F as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 25, trigger = triggerChipAndDoll(ZONE_F))
    achievement(id = 41626, title = "The Adventures of Chip 'n Doll G", description = "Clear Zone G as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 25, trigger = triggerChipAndDoll(ZONE_G))
    achievement(id = 41627, title = "The Adventures of Chip 'n Doll H", description = "Clear Zone H as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 25, trigger = triggerChipAndDoll(ZONE_H))
    achievement(id = 41628, title = "The Adventures of Chip 'n Doll I", description = "Clear Zone I as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 50, trigger = triggerChipAndDoll(ZONE_I))
    achievement(id = 43810, title = "The Adventures of Chip 'n Doll J", description = "Clear Zone J as Chip while carrying Dale through the stage without Dale taking damage nor pressing any buttons, or Chip dying", points = 50, trigger = triggerChipAndDoll(ZONE_J))

    achievement(id = 43811, title = "The Catmunk", description = "Have 9 lives", points = 10, trigger = triggerLives(9))
    
// #endsection Achievements

// #section Rich Presence
    stageLookup = {
        ZONE_0: "Zone 0", //: The Lab",
        ZONE_A: "Zone A", //: The Tree",
        ZONE_B: "Zone B", //: The Diner",
        ZONE_C: "Zone C", //: The Library",
        ZONE_D: "Zone D", //: The Toy Store",
        ZONE_F: "Zone F", //: The Factory",
        ZONE_G: "Zone G", //: The Casino",
        ZONE_H: "Zone H", //: The Sewers",
        ZONE_I: "Zone I", //: The Bureau",
        ZONE_J: "Zone J" //: The Post Office"
    }

    stageNameLookup = {
        ZONE_0: "The Lab",
        ZONE_A: "The Tree",
        ZONE_B: "The Diner",
        ZONE_C: "The Library",
        ZONE_D: "The Toy Store",
        ZONE_F: "The Factory",
        ZONE_G: "The Casino",
        ZONE_H: "The Sewers",
        ZONE_I: "The Bureau",
        ZONE_J: "The Post Office"
    }

    characterLookup = {
        CHARACTER_CHIP: "Chip",
        CHARACTER_DALE: "Dale"
    }

    rich_presence_conditional_display(
        loadedMusic() == MUSIC_ATTRACT_MODE,
        "In Attract Mode"
    )

    rich_presence_conditional_display(
        loadedMusic() == MUSIC_MAP && twoPlayerGame() == TRUE,
        "World Map · Chip: {0} Lives · Dale: {1} Lives",
        rich_presence_value("Lives", player1Lives()),
        rich_presence_value("Lives", player2Lives())
    )

    rich_presence_conditional_display(
        loadedMusic() == MUSIC_MAP && twoPlayerGame() == FALSE,
        "World Map · {0}: {1} Lives",
        rich_presence_lookup("Character", player1Character(), characterLookup, "Chip"),
        rich_presence_value("Lives", player1Lives())
    )

    rich_presence_conditional_display(
        loadedMusic() == MUSIC_BONUS && twoPlayerGame() == TRUE,
        "{0}: Bonus Stage · Chip: {1} Lives · Dale: {2} Lives",
        rich_presence_lookup("Zone", stageIdBonus(), stageLookup, "Unknown"),
        rich_presence_value("Lives", player1Lives()),
        rich_presence_value("Lives", player2Lives())
    )

    rich_presence_conditional_display(
        loadedMusic() == MUSIC_BONUS && twoPlayerGame() == FALSE,
        "{0}: Bonus Stage · {1}: {2} Lives",
        rich_presence_lookup("Zone", stageIdBonus(), stageLookup, "Unknown"),
        rich_presence_lookup("Character", player1Character(), characterLookup, "Chip"),
        rich_presence_value("Lives", player1Lives())
    )

    rich_presence_conditional_display(
        loadedMusic() != MUSIC_ATTRACT_MODE && twoPlayerGame() == TRUE,
        "{0}: {1} · Chip: {2} Lives · Dale: {3} Lives",
        rich_presence_lookup("Zone", stageId(), stageLookup, "Unknown"),
        rich_presence_lookup("ZoneName", stageId(), stageNameLookup, "Unknown"),
        rich_presence_value("Lives", player1Lives()),
        rich_presence_value("Lives", player2Lives())
    )

    rich_presence_conditional_display(
        loadedMusic() != MUSIC_ATTRACT_MODE && twoPlayerGame() == FALSE,
        "{0}: {1} · {2}: {3} Lives",
        rich_presence_lookup("Zone", stageId(), stageLookup, "Unknown"),
        rich_presence_lookup("ZoneName", stageId(), stageNameLookup, "Unknown"),
        rich_presence_lookup("Character", player1Character(), characterLookup, "Chip"),
        rich_presence_value("Lives", player1Lives())
    )

    rich_presence_display("Playing Chip 'n Dale: Rescue Rangers")
// #endsection Rich Presence

// #section Leaderboards
    // Leaderboard : Zipper's Challenge Any%
    leaderboard(
        id = 32020,
        title = "Zipper's Challenge Any%",
        description = "Beat the game losing as few hearts as possible",
        format = "VALUE",
        lower_is_better = true,
        start = 
            stageId() == ZONE_0 &&
            demoPlay() == FALSE &&
            twoPlayerGame() == FALSE &&
            prev(loadedMusic()) == MUSIC_ATTRACT_MODE && loadedMusic() == ZONE_MUSIC[ZONE_0]
            ,
        cancel = 
            loadedMusic() == MUSIC_ATTRACT_MODE
        ,
        submit =
            frameStageEnded(ZONE_J)
        ,
        value = 
            measured(
                tally(
                    0,
                    player1Heart00X() == HEART_OFF && prev(player1Heart00X()) == HEART_ON,
                    player1Heart0X0() == HEART_OFF && prev(player1Heart0X0()) == HEART_ON,
                    player1HeartX00() == HEART_OFF && prev(player1HeartX00()) == HEART_ON,
                    player1HeartX00() == HEART_ON && framePlayerDeath(1),
                    player1Heart0X0() == HEART_ON && framePlayerDeath(1),
                    player1Heart00X() == HEART_ON && framePlayerDeath(1)
                )
            ) && unless(loadedMusic() == MUSIC_BONUS)
    )

    // Leaderboard : Zipper's Challenge 100%
    leaderboard(
        id = 32021,
        title = "Zipper's Challenge 100%",
        description = "Beat every stage losing as few hearts as possible",
        format = "VALUE",
        lower_is_better = true,
        start = 
            stageId() == ZONE_0 &&
            demoPlay() == FALSE &&
            twoPlayerGame() == FALSE &&
            prev(loadedMusic()) == MUSIC_ATTRACT_MODE && loadedMusic() == ZONE_MUSIC[ZONE_0]
            ,
        cancel = 
            loadedMusic() == MUSIC_ATTRACT_MODE
        ,
        submit =
            once(frameStageEnded(ZONE_0)) &&
            once(frameStageEnded(ZONE_A)) &&
            once(frameStageEnded(ZONE_B)) &&
            once(frameStageEnded(ZONE_C)) &&
            once(frameStageEnded(ZONE_D)) &&
            once(frameStageEnded(ZONE_E)) &&
            once(frameStageEnded(ZONE_F)) &&
            once(frameStageEnded(ZONE_G)) &&
            once(frameStageEnded(ZONE_H)) &&
            once(frameStageEnded(ZONE_I)) &&
            once(frameStageEnded(ZONE_J)) &&
            never(loadedMusic() == MUSIC_ATTRACT_MODE)
        ,
        value = 
            measured(
                tally(
                    0,
                    player1Heart00X() == HEART_OFF && prev(player1Heart00X()) == HEART_ON,
                    player1Heart0X0() == HEART_OFF && prev(player1Heart0X0()) == HEART_ON,
                    player1HeartX00() == HEART_OFF && prev(player1HeartX00()) == HEART_ON,
                    player1HeartX00() == HEART_ON && framePlayerDeath(1),
                    player1Heart0X0() == HEART_ON && framePlayerDeath(1),
                    player1Heart00X() == HEART_ON && framePlayerDeath(1)
                )
            ) && unless(loadedMusic() == MUSIC_BONUS)
    )
// #endsection Leaderboards