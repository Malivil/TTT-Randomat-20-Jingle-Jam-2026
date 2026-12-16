local EVENT = {}

EVENT.Title = "Glowworms"
EVENT.Description = "Players glow to show the team of one of the other players looking at them"
EVENT.id = "glowworms"
EVENT.Categories = {"biased_innocent", "smallimpact"}

util.AddNetworkString("RdmtGlowwormsSetLookers")

function EVENT:Begin()
    self:AddHook("TTTPlayerAliveThink", function(ply)
        local lookers = {}
        for _, p in player.Iterator() do
            if not IsPlayer(p) then continue end
            if p == ply then continue end
            if not p:Alive() or p:IsSpec() then return end

            -- Thanks to Joel for this logic
            local tr = util.TraceLine({
                start = p:EyePos(),
                endpos = p:EyePos() + (p:GetAimVector() * 32768),
                filter = p,
                mask = MASK_VISIBLE_AND_NPCS
            })

            if tr.Entity == ply then
                table.insert(lookers, p:SteamID64())
            end
        end

        net.Start("RdmtGlowwormsSetLookers")
            net.WriteString(ply:SteamID64())
            net.WriteTable(lookers, true)
        net.Broadcast()
    end)
end

function EVENT:Condition()
    -- Double negate to confirm truthy or falsy to specifically true/false
    return not not CR_VERSION, "This event is only available in the new Custom Roles"
end

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"min_lookers", "hold_time"}) do
        local name = "randomat_" .. self.id .. "_" .. v
        if ConVarExists(name) then
            local convar = GetConVar(name)
            table.insert(sliders, {
                cmd = v,
                dsc = convar:GetHelpText(),
                min = convar:GetMin(),
                max = convar:GetMax(),
                dcm = 0
            })
        end
    end
    return sliders
end

Randomat:register(EVENT)