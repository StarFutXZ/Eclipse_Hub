
local DefaultConfig = {
  Team = "Pirates",
  FastTween = true,
  AutoHop = false,
  HopWhenIdle = false,
  FpsBoost = true,
  FpsCap = 60,
  RemoveSFX = true,
  BlockAcc = true,
  BlackScreen = false,
  DisableIslandLOD = false,
  ["Buy Haki"] = {
    Skyjump = true,
    Buso = true,
    Soru = true,
    Observation = true
  },
  CursedDualKatana = true,
  SoulGuitar = true,
  FarmBoneForx2EXP = false,
  ["Auto Hop API"] = {
    RipIndra = true,
    DoughKing = true,
    FullMoon = true,
    Darkbeard = true,
    SoulReaper = true,
    CakePrince = true,
    PirateRaid = true
  },
  WebhookEnabled = false,
  WebhookUrl = "",
  WebhookIntervalMinutes = 5
}
loadstring(game:HttpGet("https://raw.githubusercontent.com/StarFutXZ/Eclipse_Hub/refs/heads/main/Script/BloxFruits/Eclipse_Kaitun.lua"))()
