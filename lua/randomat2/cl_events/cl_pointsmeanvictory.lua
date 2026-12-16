local EVENT = {}
EVENT.id = "pointsmeanvictory"

local pointsframe
function EVENT:Begin()
    self:AddHook("TTTScoringWinTitle", function(wintype, wintitles, title)
        local maxPly
        local maxPoints = 0
        for _, ply in player.Iterator() do
            if not ply:Alive() or ply:IsSpec() then continue end
            local points = ply:GetNWInt("RdmtPMVPoints", 0)
            if points > maxPoints then
                maxPoints = points
                maxPly = ply
            end
        end

        if not maxPly then return end

        -- Credit goes to Stig for this idea
        LANG.AddToLanguage("english", "win_pointsmeanvictory", string.upper(maxPly:Nick() .. " wins!"))
        return {
            txt = "win_pointsmeanvictory",
            c = ROLE_COLORS[ROLE_INNOCENT]
        }
    end)

    pointsframe = vgui.Create("DFrame")
    pointsframe:SetPos(10, ScrH() - 800)
    pointsframe:SetSize(200, 300)
    pointsframe:SetTitle("Points")
    pointsframe:SetDraggable(false)
    pointsframe:ShowCloseButton(false)
    pointsframe:SetVisible(true)
    pointsframe:SetDeleteOnClose(true)

    -- Player List
    local listView = vgui.Create("DListView", pointsframe)
    listView:Dock(FILL)
    listView:SetMultiSelect(false)
    local playerColumn = listView:AddColumn("Players")
    listView:AddColumn("Points")

    for _, v in player.Iterator() do
        -- Don't allow dead people, spectators, and detective-like players to get nominated
        if v:Alive() and not v:IsSpec() and not Randomat:IsDetectiveLike(v) then
            listView:AddLine(v:Nick(), 0)
        end
    end

    listView:OnRequestResize(playerColumn, 125)

    self:AddHook("TTTPlayerAliveClientThink", function(cli, ply)
        for _, v in ipairs(listView:GetLines()) do
            if v:GetColumnText(1) == ply:Nick() then
                v:SetColumnText(2, ply:GetNWInt("RdmtPMVPoints", 0))
                return
            end
        end
    end)
end

function EVENT:End()
    if IsValid(pointsframe) then
        pointsframe:Close()
    end
end

Randomat:register(EVENT)