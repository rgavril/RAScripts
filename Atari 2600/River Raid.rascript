// River Raid (Atari 2600)
// #ID = 11688

glyph2hex = {
    "0": 0x00,
    "1": 0x08,
    "2": 0x10,
    "3": 0x18,
    "4": 0x20,
    "5": 0x28,
    "6": 0x30,
    "7": 0x38,
    "8": 0x40,
    "9": 0x48,
    "!": 0x50,
    " ": 0x58
}

function lives() => byte(0x0040)
    LIVES_0 = 0x59
    LIVES_1 = 0x08
    LIVES_2 = 0x10
    LIVES_3 = 0x18
    LIVES_4 = 0x20
    LIVES_5 = 0x28
    LIVES_6 = 0x30
    LIVES_7 = 0x36
    LIVES_8 = 0x40
    LIVES_9 = 0x48
    LIVES_OVER = 0x58

function scoreX00000() => byte(0x004d)
function score0X0000() => byte(0x004f)
function score00X000() => byte(0x0051)
function score000X00() => byte(0x0053)
function score0000X0() => byte(0x0055)
function score00000X() => byte(0x0057)
function stage() => byte(0x003d)
function activePlayer() => byte(0x0074) + 1


scoreDigitLookup = {
    0x00: "0",
    0x08: "1",
    0x10: "2",
    0x18: "3",
    0x20: "4",
    0x28: "5",
    0x30: "6",
    0x38: "7",
    0x40: "8",
    0x48: "9" 
}

rich_presence_conditional_display(
    lives() <= glyph2hex["9"],
    "Player {0} • Stage: {1} • Lives: {2} • Score: {3}{4}{5}{6}{7}{8}",
    rich_presence_value("Player", activePlayer()),
    rich_presence_value("Stage", stage()),
    rich_presence_value("Lives", lives() / 8),
    rich_presence_lookup("ScoreDigit", scoreX00000(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score0X0000(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score00X000(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score000X00(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score0000X0(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score00000X(), scoreDigitLookup, "0")
)

rich_presence_conditional_display(
    lives() == LIVES_0,
    "Player {0} • Stage: {1} • Lives: 0 • Score: {3}{4}{5}{6}{7}{8}",
    rich_presence_value("Player", activePlayer()),
    rich_presence_value("Stage", stage()),
    rich_presence_value("Lives", lives() / 8),
    rich_presence_lookup("ScoreDigit", scoreX00000(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score0X0000(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score00X000(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score000X00(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score0000X0(), scoreDigitLookup, "0"),
    rich_presence_lookup("ScoreDigit", score00000X(), scoreDigitLookup, "0")
)

rich_presence_display("Preparing to start")