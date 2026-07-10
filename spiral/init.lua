local modname = core.get_current_modname()

local center = {x=0, y=80, z=0}
local size = {x=10, y=5, z=10}
local radius = 10               
local speed = 0.5              
local building = false
local mode = "circle"

-- Spiral specific variables
local amplitude = 2             -- Growth per full rotation (2 * pi)
local total_radius = 30         -- Maximum outer boundary for the spiral
local current_radius = 10       -- Dynamic radius tracking

-- Tracking variables
local angle = 0
local box_step = 1
local current_pos = {x=0, y=0, z=0}

local function build_step()
    if not building then return end

    local player = core.localplayer
    if not player then return end

    if mode == "circle" then
        angle = angle + (speed / radius)
        if angle >= 2 * math.pi then angle = 0 end

        current_pos.x = center.x + radius * math.cos(angle)
        current_pos.z = center.z + radius * math.sin(angle)
        current_pos.y = center.y

    elseif mode == "spiral" then
        -- Step the angle based on current radius to maintain consistent linear speed
        angle = angle + (speed / current_radius)
        
        -- Archimedean spiral formula: R = start_radius + (amplitude * angle / 2pi)
        current_radius = radius + (amplitude * (angle / (2 * math.pi)))

        -- Stop if we hit or exceed the total maximum radius
        if current_radius >= total_radius then
            building = false
            core.display_chat_message("Spiral path completed!")
            return
        end

        current_pos.x = center.x + current_radius * math.cos(angle)
        current_pos.z = center.z + current_radius * math.sin(angle)
        current_pos.y = center.y

    elseif mode == "box" then
        local min_x = center.x - size.x
        local max_x = center.x + size.x
        local min_z = center.z - size.z
        local max_z = center.z + size.z

        if box_step == 1 then
            current_pos.x = current_pos.x + speed
            if current_pos.x >= max_x then current_pos.x = max_x; box_step = 2 end
        elseif box_step == 2 then
            current_pos.z = current_pos.z + speed
            if current_pos.z >= max_z then current_pos.z = max_z; box_step = 3 end
        elseif box_step == 3 then
            current_pos.x = current_pos.x - speed
            if current_pos.x <= min_x then current_pos.x = min_x; box_step = 4 end
        elseif box_step == 4 then
            current_pos.z = current_pos.z - speed
            if current_pos.z <= min_z then current_pos.z = min_z; box_step = 1 end
        end
        current_pos.y = center.y
    end

    player:set_pos({
        x = current_pos.x,
        y = current_pos.y,
        z = current_pos.z
    })
end

local function stop_building()
    building = false
    return true, "Autobuild path stopped."
end

-- ==================== COMMANDS ====================

core.register_chatcommand("cstop", {
    description = "Stop the auto-builder pathing",
    func = function() return stop_building() end
})

core.register_chatcommand("ccircle", {
    params = "x y z [radius] [speed]",
    description = "Move player along a horizontal circle outline",
    func = function(param)
        local x, y, z, r, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) end
            if s and s ~= "" then speed = tonumber(s) end
            angle = 0
            current_pos = {x = center.x + radius, y = center.y, z = center.z}
            mode = "circle"
            building = true
            return true, "Circle builder started."
        end
        return false, "Usage: .ccircle x y z [radius] [speed]"
    end
})

core.register_chatcommand("cspiral", {
    params = "x y z [start_radius] [amplitude] [total_radius] [speed]",
    description = "Move player along an outward spiral outline",
    func = function(param)
        local x, y, z, r, amp, tr, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) end
            if amp and amp ~= "" then amplitude = tonumber(amp) end
            if tr and tr ~= "" then total_radius = tonumber(tr) end
            if s and s ~= "" then speed = tonumber(s) end
            
            angle = 0
            current_radius = radius
            current_pos = {x = center.x + radius, y = center.y, z = center.z}
            mode = "spiral"
            building = true
            return true, "Spiral builder started."
        end
        return false, "Usage: .cspiral x y z [start_radius] [amplitude] [total_radius] [speed]"
    end
})

core.register_chatcommand("cbox", {
    params = "x y z [size_x] [size_z] [speed]",
    description = "Move player along a rectangular outline",
    func = function(param)
        local x, y, z, sx, sz, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if sx and sx ~= "" then size.x = tonumber(sx) end
            if sz and sz ~= "" then size.z = tonumber(sz) end
            if s and s ~= "" then speed = tonumber(s) end
            box_step = 1
            current_pos = {x = center.x - size.x, y = center.y, z = center.z - size.z}
            mode = "box"
            building = true
            return true, "Box builder started."
        end
        return false, "Usage: .cbox x y z [size_x] [size_z] [speed]"
    end
})

core.register_globalstep(function(dtime)
    build_step()
end)

core.register_on_death(function() building = false end)

print("[" .. modname .. "] Autobuilder pathing loaded!")
