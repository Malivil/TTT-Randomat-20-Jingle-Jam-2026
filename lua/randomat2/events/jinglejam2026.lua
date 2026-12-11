local EVENT = {}

EVENT.Title = "Jingle Jam 2026"
EVENT.Description = "Plays Jingle Bells while you walk!"
EVENT.id = "jinglejam2026"
EVENT.Categories = {"smallimpact"}

function EVENT:GetConVars()
    local sliders = {}
    for _, v in ipairs({"pitch_scale", "pitch_min", "pitch_max"}) do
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

    local checks = {}
    for _, v in ipairs({"pitch_enable", "play_backwards"}) do
        local name = "randomat_" .. self.id .. "_" .. v
        if ConVarExists(name) then
            local convar = GetConVar(name)
            table.insert(checks, {
                cmd = v,
                dsc = convar:GetHelpText()
            })
        end
    end
    return sliders, checks
end

Randomat:register(EVENT)