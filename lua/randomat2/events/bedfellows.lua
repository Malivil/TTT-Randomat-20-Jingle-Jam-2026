local EVENT = {}

EVENT.Title = "Strange Bedfellows"
EVENT.Description = "If the Detective dies while a Traitor lives, the Traitors win\nPerhaps someone else would be willing to ally against the Traitors..."
EVENT.id = "bedfellows"
EVENT.Categories = {"moderateimpact"}

function EVENT:Begin()
    self:AddHook("DoPlayerDeath", function(victim, attacker, dmginfo)
        if not Randomat:IsDetectiveTeam(victim) then return end

        local traitors, _, _, _, _ = player.AreTeamsLiving()
        if traitors then
            -- If we're debugging, don't end the round
            if GetConVar("ttt_debug_preventwin"):GetBool() then
                return
            end

            -- Stop the win checks so someone else doesn't steal the traitors' win
            StopWinChecks()
            EndRound(WIN_TRAITOR)
        end
    end)
end

function EVENT:Condition()
    if not CR_VERSION then return false, "This event is only available in the new Custom Roles" end

    local detCount = 0
    local tCount = 0
    local indepCount = 0
    for _, ply in ipairs(self:GetAlivePlayers()) do
        if Randomat:IsDetectiveTeam(ply) then
            detCount = detCount + 1
        elseif Randomat:IsTraitorTeam(ply) then
            tCount = tCount + 1
        elseif Randomat:IsIndependentTeam(ply) and not  ROLE_HAS_PASSIVE_WIN[ply:GetRole()] then
            indepCount = indepCount + 1
        end
    end

    return detCount == 1 and tCount > 0 and indepCount > 0, "Requires 1 detective and at least 1 traitor and 1 independent to be alive"
end

Randomat:register(EVENT)