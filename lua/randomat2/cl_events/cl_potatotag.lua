local EVENT = {}
EVENT.id = "potatotag"

function EVENT:Begin()
    self:AddHook("TTTScoringWinTitle", function(wintype, wintitles, title)
        local plyName
        -- The only remaining alive player wins
        for _, p in player.Iterator() do
            if not IsPlayer(p) then continue end
            if not p:Alive() or p:IsSpec() then continue end
            plyName = p:Nick()
            break
        end

        -- Or nobody, if there was mutually-assured destruction
        if not plyName then
            plyName = "nobody"
        end

        -- Credit goes to Stig for this idea
        LANG.AddToLanguage("english", "win_potatotag", string.upper(plyName .. " wins!"))
        return {
            txt = "win_potatotag",
            c = ROLE_COLORS[ROLE_INNOCENT]
        }
    end)
end

Randomat:register(EVENT)