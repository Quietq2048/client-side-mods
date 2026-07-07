local modname = core.get_current_modname()

local enabled = false
local trail_type = "heart"   -- heart, fire, smoke, rainbow, magic

local function spawn_trail()
    if not enabled then return end

    local player = core.localplayer
    if not player then return end

    local pos = player:get_pos()
    if not pos then return end

    local color = {r=255, g=100, b=255, a=200}

    if trail_type == "fire" then
        color = {r=255, g=140, b=0, a=255}
    elseif trail_type == "rainbow" then
        color = {r=math.random(100,255), g=math.random(100,255), b=math.random(100,255), a=200}
    end

    core.add_particle({
        pos = {x = pos.x, y = pos.y + 0.2, z = pos.z},
        velocity = {x = math.random(-1,1)*0.5, y = 1, z = math.random(-1,1)*0.5},
        acceleration = {x=0, y=-2, z=0},
        expirationtime = 1.2,
        size = 3,
        collisiondetection = false,
        vertical = false,
        texture = "heart.png",   -- change this if you want different look
        glow = 1,
        color = color
    })
end

core.register_chatcommand("trail", {
    params = "on | off | type <heart|fire|rainbow|smoke>",
    description = "Toggle particle trail",
    func = function(param)
        if param == "on" then
            enabled = true
            return true, "Trail enabled (" .. trail_type .. ")"
        elseif param == "off" then
            enabled = false
            return true, "Trail disabled"
        elseif param:find("type") then
            local t = param:match("type%s+(%S+)")
            if t then
                trail_type = t
                return true, "Trail type set to " .. t
            end
        end
        return false, "Usage: .trail on | off | type heart/fire/rainbow/smoke"
    end
})

core.register_globalstep(function(dtime)
    if enabled then
        spawn_trail()
    end
end)

print("[" .. modname .. "] Player Trail loaded!")
print("Commands: .trail on | .trail off | .trail type heart")
