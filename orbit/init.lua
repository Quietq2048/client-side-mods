local modname = core.get_current_modname()

local center = {x=0, y=80, z=0}
local target_player = nil
local radius = 25
local h_speed = 0.08
local v_speed = 0.05
local orbiting = false
local mode = "horizontal"

local h_angle = 0
local v_angle = 0

local function get_target_pos()
    if target_player then
        local p = core.get_player_by_name(target_player)
        if p then return p:get_pos() end
        target_player = nil
    end
    return center
end

local function orbit_step()
    if not orbiting then return end

    local pos = get_target_pos()
    if not pos then return end

    h_angle = h_angle + h_speed
    v_angle = v_angle + v_speed

    local player = core.localplayer
    if not player then return end

    local x, y, z

    if mode == "horizontal" or mode == "player" then
        x = pos.x + radius * math.cos(h_angle)
        z = pos.z + radius * math.sin(h_angle)
        y = pos.y + 5

    elseif mode == "vertical" then
        x = pos.x + radius * math.cos(h_angle)
        z = pos.z
        y = pos.y + radius * math.sin(h_angle)

    elseif mode == "sphere" then
        x = pos.x + radius * math.cos(v_angle) * math.cos(h_angle)
        z = pos.z + radius * math.cos(v_angle) * math.sin(h_angle)
        y = pos.y + radius * math.sin(v_angle)
    end

    player:set_pos({x = x, y = y, z = z})
end

-- Universal stop
local function stop_orbit()
    orbiting = false
    target_player = nil
    return true, "Orbit stopped."
end

-- ==================== COMMANDS ====================

core.register_chatcommand("orbit", {
    params = "stop",
    description = "Universal stop command",
    func = function(param)
        if param == "stop" then
            return stop_orbit()
        end
        return false, "Use .orbith, .orbitv, .orbits, .orbitp or .orbit stop"
    end
})

core.register_chatcommand("orbith", {
    params = "x y z [radius] [speed]",
    description = "Horizontal orbit",
    func = function(param)
        if param == "stop" then return stop_orbit() end
        local x,y,z,r,s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) end
            if s and s ~= "" then h_speed = tonumber(s) end
            mode = "horizontal"
            orbiting = true
            h_angle = 0
            return true, "Horizontal orbit started"
        end
        return false, "Usage: .orbith x y z [radius] [speed]"
    end
})

core.register_chatcommand("orbitv", {
    params = "x y z [radius] [speed]",
    description = "Vertical orbit",
    func = function(param)
        if param == "stop" then return stop_orbit() end
        local x,y,z,r,s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) end
            if s and s ~= "" then h_speed = tonumber(s) end
            mode = "vertical"
            orbiting = true
            h_angle = 0
            return true, "Vertical orbit started"
        end
        return false, "Usage: .orbitv x y z [radius] [speed]"
    end
})

core.register_chatcommand("orbits", {
    params = "x y z [radius] [hspeed] [vspeed]",
    description = "Spherical 3D orbit",
    func = function(param)
        if param == "stop" then return stop_orbit() end
        local x,y,z,r,hs,vs = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) end
            if hs and hs ~= "" then h_speed = tonumber(hs) end
            if vs and vs ~= "" then v_speed = tonumber(vs) end
            mode = "sphere"
            orbiting = true
            h_angle = 0
            return true, "Spherical 3D orbit started"
        end
        return false, "Usage: .orbits x y z [radius] [hspeed] [vspeed]"
    end
})

core.register_chatcommand("orbitp", {
    params = "<playername> [radius] [speed]",
    description = "Orbit around a player",
    func = function(param)
        if param == "stop" then return stop_orbit() end
        local name, r, s = param:match("(%S+)%s*([%d.-]*)%s*([%d.-]*)")
        if name then
            target_player = name
            if r and r ~= "" then radius = tonumber(r) end
            if s and s ~= "" then h_speed = tonumber(s) end
            mode = "player"
            orbiting = true
            h_angle = 0
            return true, "Orbiting player: " .. name
        end
        return false, "Usage: .orbitp <playername> [radius] [speed]"
    end
})

core.register_globalstep(function(dtime)
    orbit_step()
end)

core.register_on_death(function() orbiting = false end)

print("[" .. modname .. "] Orbit mod loaded!")
print("Commands: .orbit stop | .orbith | .orbitv | .orbits | .orbitp")
