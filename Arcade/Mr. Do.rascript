// Mr. Do (Arcade)
// #ID = 12310

TRUE = 0x01
FALSE = 0x00

function stateAttractMode() => bit7(0x01a1)

function scene() => byte(0x009b)
function dinosRemaining() => byte(0x00a1)
function sceneClearMethod() => byte(0x00c7)
    SCENE_CLEAR_NONE = 0x00
    SCENE_CLEAR_DINOS = 0x01
    SCENE_CLEAR_CHERRIES = 0x02
    SCENE_CLEAR_DIAMOND = 0x03
    SCENE_CLEAR_EXTRA = 0x04
function appleBonus() => byte(0x0e2c)
    APPLE_BONUS_TRIGGERED = 0x03
function apple1Kills() => low4(0x00cd)
function apple2Kills() => low4(0x00d4)
function apple3Kills() => low4(0x00db)
function apple4Kills() => low4(0x00e2)
function apple5Kills() => low4(0x00e9)
function apple6Kills() => low4(0x00f0)
function score() => high4(0x0098)*100000 + low4(0x0098)*10000 + high4(0x0099)*1000 + low4(0x0099)*100 + high4(0x009a) * 10 + low4(0x009a)


function triggerOneAppleStageClear() {
    startCondition = 
        scene() == prev(scene()) +1
        || (
            prev(stateAttractMode()) == TRUE &&
            stateAttractMode() == FALSE
        )

    triggerCondition = 
        prev(sceneClearMethod()) == SCENE_CLEAR_NONE
        && sceneClearMethod() == SCENE_CLEAR_DINOS

    cancelConditions = 
        never(stateAttractMode() == TRUE)
        // More that 2 apple kills
        && never(tally(2,
            prev(apple1Kills()) == 0 && apple1Kills() > 0,
            prev(apple2Kills()) == 0 && apple2Kills() > 0,
            prev(apple3Kills()) == 0 && apple3Kills() > 0,
            prev(apple4Kills()) == 0 && apple4Kills() > 0,
            prev(apple5Kills()) == 0 && apple5Kills() > 0,
            prev(apple6Kills()) == 0 && apple6Kills() > 0
        ))
        // Monster killed by ball
        && never(
            dinosRemaining() == prev(dinosRemaining()) - 1
            && score() == prev(score()) + 500
        )
        
    return triggerCondition && once(startCondition) && cancelConditions
}

achievement(id=132389, trigger=triggerOneAppleStageClear(),
    title = "Apple Jacked",
    description = "Eliminate all mini-dinos of a scene with a single apple",
    points = 10
)
