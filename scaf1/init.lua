local modname = core.get_current_modname()

local center = {x=0, y=80, z=0}
local radius = 10               
local speed = 0.5              
local building = false
local mode = "circle"

-- Shape specific variables
local max_height = 15      
local start_y = 80     
local current_y = 80   
local mountain_seed = 0         

-- Spiral specific variables
local amplitude = 2             
local total_radius = 30         
local current_radius = 10       

-- Customizable Thickness control
local horizontal_shell = 0      
local max_thickness = 3         

-- Shared tracking variables
local angle = 0
local current_pos = {x=0, y=0, z=0}

-- Mountain shape helper
local function get_mountain_radius(current_angle, layer_progress)
    local base_r = radius * (1.0 - layer_progress)
    if base_r < 2 then base_r = 2 end 
    local ridge1 = math.sin(current_angle * 2 + mountain_seed) * 3.5
    local ridge2 = math.cos(current_angle * 3 - (mountain_seed * 0.5)) * 2.0
    return base_r + ((ridge1 + ridge2) * (1.0 - layer_progress))
end

local function build_step()
    if not building then return end

    local player = core.localplayer
    if not player then return end

    -- Calculate current progress from 0.0 (bottom) to 1.0 (top)
    local progress = (current_y - start_y) / max_height
    local current_r = 0

    -- Determine base radius depending on the 3D print mode
    if mode == "mountain" then
        current_r = get_mountain_radius(angle, progress)
    elseif mode == "sphere" then
        local norm_y = -1.0 + (progress * 2.0)
        local sin_angle = math.sin(math.acos(norm_y))
        current_r = radius * sin_angle
        if current_r < 1 then current_r = 1 end
    elseif mode == "cone" then
        current_r = radius * progress
        if current_r < 1 then current_r = 1 end
    elseif mode == "centerbox" then
        current_r = radius
    elseif mode == "spiral" or mode == "spiral3d" then
        current_r = radius + (amplitude * (angle / (2 * math.pi)))
        
        -- 2D Spiral stops completely once its outer edge reaches the boundary limit
        if mode == "spiral" and current_r >= (total_radius + horizontal_shell) then
            angle = angle - (2 * math.pi)
            horizontal_shell = horizontal_shell + 1
            if horizontal_shell >= max_thickness then
                building = false
                core.display_chat_message("Thick 2D spiral completed!")
                return
            end
        end
    end

    -- Add the horizontal shell offset for thickness tracking (excluding spiral modes)
    if mode ~= "spiral" and mode ~= "spiral3d" then
        current_r = current_r + horizontal_shell
    else
        -- For 3D spiral, wider shells run at wider tracking radii
        current_r = current_r + horizontal_shell
    end

    -- Step movement angle
    angle = angle + (speed / current_r)

    -- LAYER / ROTATION HANDLING
    if mode == "spiral3d" then
        -- Smooth vertical ascension tied directly to the unrolling angle progress
        current_y = start_y + (angle / (2 * math.pi))

        -- Once the climb reaches the max targeted height limit
        if current_y > (start_y + max_height) then
            -- Advance to the next outer horizontal thickness loop
            horizontal_shell = horizontal_shell + 1
            angle = 0 -- Reset angle to spiral up from the bottom again, but 1 block wider
            
            if horizontal_shell >= max_thickness then
                building = false
                core.display_chat_message("Horizontally thick 3D Spiral staircase completed!")
                return
            end
        end
    else
        -- Standard discrete layer adjustments for non-continuous vertical structures
        if angle >= 2 * math.pi then
            angle = angle - (2 * math.pi) 
            horizontal_shell = horizontal_shell + 1

            if horizontal_shell >= max_thickness then
                horizontal_shell = 0
                current_y = current_y + 1

                if current_y > (start_y + max_height) then
                    building = false
                    core.display_chat_message("3D print completed!")
                    return
                end
            end
        end
    end

    -- Recalculate dynamic coordinate steps
    progress = (current_y - start_y) / max_height
    local final_r = 0

    if mode == "mountain" then final_r = get_mountain_radius(angle, progress)
    elseif mode == "sphere" then final_r = radius * math.sin(math.acos(-1.0 + (progress * 2.0)))
    elseif mode == "cone" then final_r = radius * progress
    elseif mode == "centerbox" then final_r = radius
    elseif mode == "spiral" or mode == "spiral3d" then final_r = radius + (amplitude * (angle / (2 * math.pi)))
    end

    if final_r < 1 and mode ~= "centerbox" then final_r = 1 end
    
    -- Apply the horizontal thickness offset outwards across all modes
    final_r = final_r + horizontal_shell

    -- Map coordinate systems
    if mode == "centerbox" then
        local size_x = final_r
        local size_z = final_r
        local cos_a = math.cos(angle)
        local sin_a = math.sin(angle)
        local scale = 1 / math.max(math.abs(cos_a), math.abs(sin_a))
        
        current_pos.x = center.x + (size_x * cos_a * scale)
        current_pos.z = center.z + (size_z * sin_a * scale)
    else
        current_pos.x = center.x + final_r * math.cos(angle)
        current_pos.z = center.z + final_r * math.sin(angle)
    end
    current_pos.y = current_y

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

core.register_chatcommand("bstop", {
    description = "Stop the auto-builder pathing",
    func = function() return stop_building() end
})

-- .bspiral x y z [start_radius] [amplitude] [total_radius] [thickness] [speed]
core.register_chatcommand("bspiral", {
    params = "x y z [start_radius] [amplitude] [total_radius] [thickness] [speed]",
    description = "Move player along a 2D outward spiral",
    func = function(param)
        local x, y, z, r, amp, tr, t, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) else radius = 5 end
            if amp and amp ~= "" then amplitude = tonumber(amp) else amplitude = 2 end
            if tr and tr ~= "" then total_radius = tonumber(tr) else total_radius = 25 end
            if t and t ~= "" then max_thickness = tonumber(t) else max_thickness = 3 end
            if s and s ~= "" then speed = tonumber(s) end
            
            angle = 0; horizontal_shell = 0
            current_y = center.y
            mode = "spiral"; building = true
            return true, "2D Spiral pathing started."
        end
        return false, "Usage: .bspiral x y z [start_radius] [amplitude] [total_radius] [thickness] [speed]"
    end
})

-- .bspiral3d x y z [start_radius] [amplitude] [height] [thickness] [speed]
core.register_chatcommand("bspiral3d", {
    params = "x y z [start_radius] [amplitude] [height] [thickness] [speed]",
    description = "3D print an escalating step-by-step spiral staircase",
    func = function(param)
        local x, y, z, r, amp, h, t, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) else radius = 5 end
            if amp and amp ~= "" then amplitude = tonumber(amp) else amplitude = 2 end
            if h and h ~= "" then max_height = tonumber(h) else max_height = 10 end
            if t and t ~= "" then max_thickness = tonumber(t) else max_thickness = 3 end
            if s and s ~= "" then speed = tonumber(s) end
            
            angle = 0; horizontal_shell = 0
            start_y = center.y
            current_y = start_y
            mode = "spiral3d"; building = true
            return true, "Continuous 3D Spiral staircase started! Target Height: " .. max_height
        end
        return false, "Usage: .bspiral3d x y z [start_radius] [amplitude] [height] [thickness] [speed]"
    end
})

-- .bsphere x y z [radius] [thickness] [speed]
core.register_chatcommand("bsphere", {
    params = "x y z [radius] [thickness] [speed]",
    description = "3D print a sphere layer by layer with adjustable thickness",
    func = function(param)
        local x, y, z, r, t, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) else radius = 10 end
            if t and t ~= "" then max_thickness = tonumber(t) else max_thickness = 3 end
            if s and s ~= "" then speed = tonumber(s) end
            
            angle = 0; horizontal_shell = 0
            start_y = center.y - radius
            current_y = start_y
            max_height = radius * 2
            mode = "sphere"; building = true
            return true, "Sphere 3D print started."
        end
    end
})

-- .bcone x y z [radius] [height] [thickness] [speed]
core.register_chatcommand("bcone", {
    params = "x y z [radius] [height] [thickness] [speed]",
    description = "3D print an inverted cone with adjustable thickness",
    func = function(param)
        local x, y, z, r, h, t, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) else radius = 10 end
            if h and h ~= "" then max_height = tonumber(h) else max_height = 15 end
            if t and t ~= "" then max_thickness = tonumber(t) else max_thickness = 3 end
            if s and s ~= "" then speed = tonumber(s) end
            
            angle = 0; horizontal_shell = 0
            start_y = center.y
            current_y = start_y
            mode = "cone"; building = true
            return true, "Inverted Cone 3D print started."
        end
    end
})

-- .bcenterbox x y z [radius] [height] [thickness] [speed]
core.register_chatcommand("bcenterbox", {
    params = "x y z [radius] [height] [thickness] [speed]",
    description = "3D print a box from center outwards with adjustable thickness",
    func = function(param)
        local x, y, z, r, h, t, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) else radius = 10 end
            if h and h ~= "" then max_height = tonumber(h) else max_height = 15 end
            if t and t ~= "" then max_thickness = tonumber(t) else max_thickness = 3 end
            if s and s ~= "" then speed = tonumber(s) end
            
            angle = 0; horizontal_shell = 0
            start_y = center.y
            current_y = start_y
            mode = "centerbox"; building = true
            return true, "Centered Box 3D print started."
        end
    end
})

-- .bmountain x y z [base_radius] [height] [thickness] [speed]
core.register_chatcommand("bmountain", {
    params = "x y z [base_radius] [height] [thickness] [speed]",
    description = "3D print a mountain with adjustable horizontal wall thickness",
    func = function(param)
        local x, y, z, r, h, t, s = param:match("([%d.-]+)%s+([%d.-]+)%s+([%d.-]+)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)%s*([%d.-]*)")
        if x and y and z then
            center = {x=tonumber(x), y=tonumber(y), z=tonumber(z)}
            if r and r ~= "" then radius = tonumber(r) else radius = 20 end
            if h and h ~= "" then max_height = tonumber(h) else max_height = 15 end
            if t and t ~= "" then max_thickness = tonumber(t) else max_thickness = 3 end
            if s and s ~= "" then speed = tonumber(s) end
            
            angle = 0; horizontal_shell = 0
            start_y = center.y
            current_y = start_y
            mountain_seed = math.random() * 50 
            mode = "mountain"; building = true
            return true, "Mountain 3D print started."
        end
    end
})

core.register_globalstep(function(dtime)
    build_step()
end)

core.register_on_death(function() building = false end)
