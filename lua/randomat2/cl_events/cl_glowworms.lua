local EVENT = {}
EVENT.id = "glowworms"

-- Taken from CR4TTT since it's not global
local modeCVar = nil
local overrideModeCVar = nil
local function GetColorMode()
    if not modeCVar then
        modeCVar = GetConVar("ttt_color_mode")
    end

    if not overrideModeCVar then
        overrideModeCVar = GetConVar("ttt_color_mode_override")
    end

    local overrideMode = overrideModeCVar and overrideModeCVar:GetString() or "none"
    if overrideMode ~= "none" then
        return overrideMode
    end
    return modeCVar and modeCVar:GetString() or "default"
end

function EVENT:Begin()
    local client = LocalPlayer()

    local lookersByPly = {}
    local colorByPly = {}
    local lookerByPly = {}
    local nextColor = {}
    net.Receive("RdmtGlowwormsSetLookers", function()
        local sid64 = net.ReadString()
        local lookers = net.ReadTable(true)
        lookersByPly[sid64] = lookers
    end)

    local min_lookers = GetConVar("randomat_glowworms_min_lookers"):GetInt()
    local hold_time = GetConVar("randomat_glowworms_hold_time"):GetInt()
    self:AddHook("TTTPlayerAliveClientThink", function(cli, ply)
        local sid64 = ply:SteamID64()
        local lookers = lookersByPly[sid64]
        if not lookers or #lookers < min_lookers then
            colorByPly[sid64] = nil
            lookerByPly[sid64] = nil
            nextColor[sid64] = nil
            return
        end

        -- If this player isn't looking anymore, don't lock the color anymore either
        if lookerByPly[sid64] and not table.HasValue(lookers, lookerByPly[sid64]) then
            print(sid64, "Looker isn't looking anymore")
            colorByPly[sid64] = nil
            lookerByPly[sid64] = nil
            nextColor[sid64] = nil
            return
        end

        local curTime = CurTime()
        -- Lock the color for hold_time
        if nextColor[sid64] and nextColor[sid64] < curTime then
            print(sid64, "color locked")
            return end

        -- Choose a random looker and use their team color
        local lookerSid64 = lookers[math.random(#lookers)]
        local looker = player.GetBySteamID64(lookerSid64)
        -- But make sure they exist first
        if not looker or not IsPlayer(looker) then
            table.RemoveByValue(lookersByPly[sid64], lookerSid64)
            return
        end

        -- Get the role team color and save everything
        local roleTeam = looker:GetRoleTeam()
        local mode = GetColorMode()

        -- Use this instead of GetRoleTeamColor so we use simplified colors regardless of the user's settings
        local roleTeamColor
        if roleTeam == ROLE_TEAM_DETECTIVE then roleTeamColor = COLOR_DETECTIVE[mode]
        elseif roleTeam == ROLE_TEAM_INNOCENT then roleTeamColor = COLOR_INNOCENT[mode]
        elseif roleTeam == ROLE_TEAM_TRAITOR then roleTeamColor = COLOR_TRAITOR[mode]
        elseif roleTeam == ROLE_TEAM_JESTER then roleTeamColor = COLOR_JESTER[mode]
        elseif roleTeam == ROLE_TEAM_INDEPENDENT then roleTeamColor = COLOR_INDEPENDENT[mode]
        elseif roleTeam == ROLE_TEAM_MONSTER then roleTeamColor = COLOR_MONSTER[mode]
        end

        colorByPly[sid64] = roleTeamColor
        lookerByPly[sid64] = lookerSid64
        nextColor[sid64] = curTime + hold_time
    end)

    local function GetPlayersByColor()
        local playersByColor = {}
        local hash = ""
        for _, v in player.Iterator() do
            local sid64 = v:SteamID64()
            if not colorByPly[sid64] then continue end

            local col = colorByPly[sid64]
            if not playersByColor[col] then
                playersByColor[col] = {}
            end
            table.insert(playersByColor[col], v)
            hash = hash .. sid64
        end
        return playersByColor, hash
    end

    local function EnableGlowwormHighlights(playersByColor)
        hook.Add("PreDrawHalos", "RdmtGlowworm_PreDrawHalos", function()
            for col, plys in pairs(playersByColor) do
                halo.Add(plys, col, 1, 1, 1, true, false)
            end
        end)
    end

    local vision_enabled = false
    local vision_hash = nil
    self:AddHook("Think", function()
        if IsPlayer(client) and client:Alive() and not client:IsSpec() then
            local playersByColor, hash = GetPlayersByColor()
            if table.Count(playersByColor) > 0 then
                if not vision_enabled or hash ~= vision_hash then
                    EnableGlowwormHighlights(playersByColor)
                    vision_hash = hash
                    vision_enabled = true
                end
            else
                vision_enabled = false
            end
        end

        if not vision_enabled then
            hook.Remove("PreDrawHalos", "RdmtGlowworm_PreDrawHalos")
        end
    end)
end

Randomat:register(EVENT)