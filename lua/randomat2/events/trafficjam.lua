local EVENT = {}

EVENT.Title = "Traffic Jam"
EVENT.Description = "Gives everyone a Detective Toy Car"
EVENT.id = "trafficjam"
EVENT.Categories = {"fun", "moderateimpact"}

function EVENT:Begin()
    for _, ply in ipairs(self:GetAlivePlayers()) do
        local airboat = ply:Give("equip_airboat")
        if IsValid(airboat) then
            TTTPAP:ApplyRandomUpgrade(airboat)
        end
    end
end

local carModel = Model("models/simfphys_vehicle1/cozycoupe.mdl")
function EVENT:Condition()
    if not TTTPAP then return false end
    if not util.IsValidModel(carModel) then return false end

    local airboat = weapons.Get("equip_airboat")
    return IsValid(airboat)
end

Randomat:register(EVENT)