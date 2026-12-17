
local EVENT = {}

EVENT.Title = "Potato Tag Scramble"
EVENT.Description = "Playing a big game of tag with exploding Hot Potatoes? What could go wrong?"
EVENT.id = "potatotag"
EVENT.Type = EVENT_TYPE_WEAPON_OVERRIDE
EVENT.Categories = {"biased_traitor", "gamemode", "item", "largeimpact"}
EVENT.MinPlayers = 3

CreateConVar("randomat_potatotag_explode_time", "30", FCVAR_NONE, "How long (in seconds) before the Hot Potato should explode", 1, 120)

local function GivePotato(ply)
    local potato = ply:Give("weapon_ttt_hotpotato")
    if not IsValid(potato) then return end

    potato.TTDetonation = 999
    potato.ExplodesAt = CurTime() + 999
    potato.PotatoChef = ply
    hook.Add("TTTPrepareRound", ply:Name().."_RoundRestartCleanup", function() fn_CleanUpAll() end)
    potato:PotatoTime(ply, potato.PotatoChef)
end

function EVENT:Begin()
    -- Stop win checks so the only way to win is by being the last person alive
    StopWinChecks()

    for i, p in player.Iterator() do
        -- Convert everyone to innocents
        Randomat:SetRole(p, ROLE_INNOCENT)
        -- Remove their credits
        p:SetCredits(0)
    end
    SendFullStateUpdate()

    local owners = {}
    local count = math.random(2)
    for i, v in ipairs(self:GetAlivePlayers(true)) do
        Randomat:RemovePhdFlopper(v)
        -- Give the first "count" random players potatoes
        if i <= count then
            GivePotato(v)
            table.insert(owners, v)
        end
    end

    local explode_time = GetConVar("randomat_potatotag_explode_time"):GetInt()
    timer.Create("RdmtPotatoTag", explode_time, 0, function()
        for _, p in ipairs(owners) do
            local potato = p:GetWeapon("weapon_ttt_hotpotato")
            if IsValid(potato) then
                potato:Detonate(p)
            end
        end

        -- Wait a frame for deaths and weapon strips to take effect
        timer.Simple(0, function()
            local newOwners = {}
            local livingPlayers = self:GetAlivePlayers(true)
            if #livingPlayers <= 1 then
                timer.Remove("RdmtPotatoTag")
                -- Short delay for effect
                timer.Simple(0.25, function()
                    EndRound(WIN_INNOCENT)
                end)
                return
            end

            count = #livingPlayers == 2 and 1 or math.random(2)
            for i, v in ipairs(livingPlayers) do
                -- Give the first "count" random players potatoes
                if i <= count then
                    GivePotato(v)
                    table.insert(newOwners, v)
                end
            end

            owners = newOwners
        end)
    end)

    self:AddHook("TTTCanOrderEquipment", function(ply, id, is_item)
        if not IsValid(ply) then return end
        if id == "hoff_perk_phd" or (is_item and is_item == EQUIP_PHD) then
            ply:ChatPrint("PHD Floppers are disabled while '" .. Randomat:GetEventTitle(EVENT) .. "' is active!\nYour purchase has been refunded.")
            return false
        elseif not is_item then
            ply:ChatPrint("You can only buy passive items during '" .. Randomat:GetEventTitle(EVENT) .. "'!\nYour purchase has been refunded.")
            return false
        end
    end)

    -- Disable karma
    self:AddHook("TTTKarmaShouldGivePenalty", function()
        return false
    end)
end

function EVENT:End()
    timer.Remove("RdmtPotatoTag")
end

function EVENT:Condition()
    if not weapons.Get("weapon_ttt_hotpotato") then return false, "Requires Hot Potato weapon" end
    return ConVarExists("ttt_hotpotato_duration"), "Hot Potato weapon version not compatible with event"
end

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"explode_time"}) do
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