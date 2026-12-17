local EVENT = {}

EVENT.Title = "Midas Touch"
EVENT.Description = "Replaces everyone's melee weapon with a Golden Frying Pan"
EVENT.id = "midastouch"
EVENT.Type = EVENT_TYPE_WEAPON_OVERRIDE
EVENT.Categories = {"fun", "item", "largeimpact"}

CreateConVar("randomat_midastouch_pap", "0", FCVAR_NONE, "Whether to Pack-a-Punch the Golden Frying Pan (requires PAP addon)", 0, 1)

function EVENT:Begin()
    local pap = GetConVar("randomat_midastouch_pap"):GetBool()

    for _, ply in ipairs(self:GetAlivePlayers()) do
        for _, wep in ipairs(ply:GetWeapons()) do
            if wep.Kind ~= WEAPON_MELEE then continue end

            if wep == ply:GetActiveWeapon() then
                ply:SetFOV(0, 0.2)
            end

            if wep.AllowDrop then
                ply:DropWeapon(wep)
            else
                wep:Remove()
            end
        end

        local fryingpan = ply:Give("weapon_ttt_tf2_goldenfryingpan")
        if TTTPAP and pap and IsValid(fryingpan) then
            TTTPAP:ApplyRandomUpgrade(fryingpan)
        end
    end
end

function EVENT:Condition()
    -- Don't run this event when there's a killer so they don't lose their throwable crowbar
    if cvars.Bool("ttt_killer_crowbar_enabled") and player.IsRoleLiving(ROLE_KILLER) then return false, "Cannot run while there's a living Killer with a throwable crowbar" end

    local fryingpan = weapons.Get("weapon_ttt_tf2_goldenfryingpan")
    return IsValid(fryingpan), "Requires TF2 Weapon Collection to run"
end

function EVENT:GetConVars()
    local checks = {}
    for _, v in ipairs({"pap"}) do
        local name = "randomat_" .. self.id .. "_" .. v
        if ConVarExists(name) then
            local convar = GetConVar(name)
            table.insert(checks, {
                cmd = v,
                dsc = convar:GetHelpText()
            })
        end
    end
    return {}, checks
end

Randomat:register(EVENT)