ANDY = {
    registered = false
}

function ANDY:RegisterRole()
    if self.registered then return end

    self.registered = true

    -- Register Andy
    local role = {
        nameraw = "andy",
        name = "Andy",
        nameplural = "Andys",
        nameext = "an Andy",
        nameshort = "ady",
        team = ROLE_TEAM_INDEPENDENT,
        blockspawnconvars = true
    }
    CreateConVar("ttt_andy_starting_health", "100")
    CreateConVar("ttt_andy_max_health", "100")
    CreateConVar("ttt_andy_name", role.name, FCVAR_REPLICATED)
    CreateConVar("ttt_andy_name_plural", role.nameplural, FCVAR_REPLICATED)
    CreateConVar("ttt_andy_name_article", "", FCVAR_REPLICATED)
    RegisterRole(role)

    if CLIENT then
        -- Popup
        LANG.AddToLanguage("english", "info_popup_andy", [[You are {role}!

Whoever you get near goes blind and ragdolls!]])
        LANG.AddToLanguage("english", "hilite_andy_secondary", "AND ANDY WINS")
    end
end