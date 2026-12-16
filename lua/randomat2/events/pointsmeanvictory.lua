local EVENT = {}

EVENT.Title = "Points Mean Victory"
EVENT.Description = "Free-for-all where whoever is the first to 25 kills wins"
EVENT.id = "pointsmeanvictory"
EVENT.Categories = {"gamemode", "rolechange", "item", "largeimpact"}

CreateConVar("randomat_pointsmeanvictory_protect_time", 15, FCVAR_NONE, "How long after player respawns that they are immune to damage", 0, 60)
CreateConVar("randomat_pointsmeanvictory_respawn_time", 5, FCVAR_NONE, "How long before a dead player respawns", 0, 60)
CreateConVar("randomat_pointsmeanvictory_point_limit", 25, FCVAR_NONE, "How many points a player must get to win")

function EVENT:BeforeEventTrigger(ply, options, ...)
    self.Description = "Free-for-all where whoever is the first to " .. GetConVar("randomat_pointsmeanvictory_point_limit"):GetInt() .. " kills wins"
end

local function StopInvulnerability(ply)
    ply.RdmtPMVRespawnTime = nil
    if ply.SetInvulnerable then
        ply:SetInvulnerable(false, false)
    end
end

function EVENT:Begin()
    -- Stop win checks so the only way to win is if someone gets the points
    StopWinChecks()

    -- Set up each player with their first weapon
    for i, p in player.Iterator() do
        -- Convert everyone to innocents
        Randomat:SetRole(p, ROLE_INNOCENT)
        -- Remove their credits
        p:SetCredits(0)
    end
    SendFullStateUpdate()

    local respawnTime = GetConVar("randomat_pointsmeanvictory_respawn_time"):GetInt()
    local pointLimit = GetConVar("randomat_pointsmeanvictory_point_limit"):GetInt()
    local roundOver = false
    self:AddHook("DoPlayerDeath", function(victim, attacker, dmginfo)
        if roundOver then return end
        if not IsPlayer(victim) then return end

        local delay = respawnTime
        if respawnTime > 0 then
            Randomat:PrintMessage(victim, MSG_PRINTBOTH, "Don't worry, you'll respawn in " .. respawnTime .. " second(s)")
        else
            Randomat:PrintMessage(victim, MSG_PRINTBOTH, "Don't worry, you'll respawn shortly")
            delay = 0.1
        end

        -- Death is not an escape
        timer.Create("PointMeanVictoryRespawn_" .. victim:SteamID64(), delay, 1, function()
            if not IsPlayer(victim) then return end

            victim:SpawnForRound(true)
            local body = victim.server_ragdoll or victim:GetRagdollEntity()
            if IsValid(body) then
                body:Remove()
            end
        end)

        if not IsPlayer(attacker) then return end

        local points = attacker:GetNWInt("RdmtPMVPoints", 0) + 1
        attacker:SetNWInt("RdmtPMVPoints", points)

        if points >= pointLimit then
            roundOver = true
            -- Short delay to make sure the NWInt above has had time to send
            timer.Simple(0.25, function()
                EndRound(WIN_INNOCENT)
            end)
        end
    end)

    local protect_time = GetConVar("randomat_pointsmeanvictory_protect_time"):GetInt()
    local lastUpdate = nil
    self:AddHook("Think", function()
        local curTime = CurTime()
        if lastUpdate == nil or curTime >= lastUpdate then
            lastUpdate = curTime + 1
            -- Change the round time so it effectively never ends
            SetGlobalFloat("ttt_round_end", curTime + 90000)
            SetGlobalFloat("ttt_haste_end", curTime + 90000)
        end

        if protect_time > 0 then
            for _, p in player.Iterator() do
                if not p.RdmtPMVRespawnTime then continue end

                -- Remove invulnerability based on time
                if curTime >= (p.RdmtPMVRespawnTime + protect_time) then
                    StopInvulnerability(p)
                end
            end
        end
    end)

    -- Disable karma
    self:AddHook("TTTKarmaShouldGivePenalty", function()
        return false
    end)

    -- Anyone who spawns should be locked in too
    self:AddHook("PlayerSpawn", function(ply)
        -- "PlayerSpawn" also gets called when a player is moved to AFK
        if not IsPlayer(ply) or not ply:Alive() or ply:IsSpec() then return end

        if protect_time > 0 then
            ply.RdmtPMVRespawnTime = CurTime()
            if ply.SetInvulnerable then
                ply:SetInvulnerable(true, false)
            end
        end
    end)

    if protect_time > 0 then
        self:AddHook("EntityTakeDamage", function(ent, dmginfo)
            if not IsPlayer(ent) or not ent:Alive() or ent:IsSpec() then return end

            -- If the target has respawn protection, don't let them get damaged
            if ent.RdmtPMVRespawnTime then
                dmginfo:SetDamage(0)
                dmginfo:ScaleDamage(0)
            end

            local attacker = dmginfo:GetAttacker()
            -- If the attacker in the damage info in not valid, check if we have ignition info with a valid attacker
            if not IsPlayer(attacker) or not attacker:Alive() or attacker:IsSpec() then
                local ignite_info = ent.ignite_info
                if not ignite_info and ent.ignite_info_ext and ent.ignite_info_ext.end_time > CurTime() then
                    ignite_info = ent.ignite_info_ext
                end

                if ignite_info then
                    attacker = ignite_info.att
                end
                -- If that one isn't valid either, just bail
                if not IsPlayer(attacker) or not attacker:Alive() or attacker:IsSpec() then return end
            end

            -- If the attacker was a player, reset their respawn time marker so they aren't immune anymore
            StopInvulnerability(attacker)
        end)
    end

    -- Disable shops by removing credits
    timer.Create("PointMeanVictoryNoCreditsTimer", 0, 0, function()
        for _, ply in player.Iterator() do
            ply:SetCredits(0)
        end
    end)
end

function EVENT:End()
    timer.Remove("PointMeanVictoryNoCreditsTimer")
    for _, p in player.Iterator() do
        if not IsPlayer(p) then continue end
        if p.RdmtPMVRespawnTime then
            StopInvulnerability(p)
        end
        timer.Remove("PointMeanVictoryRespawn_" .. p:SteamID64())
    end
end

function EVENT:Condition()
    -- Double negate to confirm truthy or falsy to specifically true/false
    return not not CR_VERSION, "This event is only available in the new Custom Roles"
end

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"respawn_time", "round_limit", "point_limit"}) do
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