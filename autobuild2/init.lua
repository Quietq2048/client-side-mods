local autobuild2d = {
    selected_shape = "Circle",
    orientation = "Horizontal (Floor/Ceiling)",
    radius = 5,
    queue = {},
    timer = 0,
    interval = 0.04, -- Slightly faster loop since 2D has fewer blocks total
    active = false
}

-- 2D Geometric Math Registry (Calculated on a flat 2D grid: u, v)
local SHAPE_REGISTRY_2D = {
    ["Circle"] = function(u, v, r) return (u*u + v*v) <= (r*r) end,
    ["Hollow Circle"] = function(u, v, r) 
        local d = (u*u + v*v)
        return d <= (r*r) and d >= ((r-1)*(r-1)) 
    end,
    ["Square"] = function(u, v, r) return true end,
    ["Hollow Square"] = function(u, v, r) return math.abs(u) == r or math.abs(v) == r end,
    ["Diamond (2D)"] = function(u, v, r) return (math.abs(u) + math.abs(v)) <= r end,
    ["Hollow Diamond (2D)"] = function(u, v, r) return (math.abs(u) + math.abs(v)) == r end,
    ["Triangle"] = function(u, v, r) return v >= -r and u <= (r - (v + r)) and u >= -(r - (v + r)) end,
    ["Hollow Triangle"] = function(u, v, r) return v == -r or u == (r - (v + r)) or u == -(r - (v + r)) end,
    ["Line (Horizontal)"] = function(u, v, r) return v == 0 end,
    ["Line (Vertical)"] = function(u, v, r) return u == 0 end,
    ["Cross (2D)"] = function(u, v, r) return u == 0 or v == 0 end,
    ["Grid Matrix"] = function(u, v, r) return u % 2 == 0 or v % 2 == 0 end
}

-- UI Setup
local function show_menu_2d()
    local shape_list = ""
    for name, _ in pairs(SHAPE_REGISTRY_2D) do shape_list = shape_list .. name .. "," end
    shape_list = string.sub(shape_list, 1, -2)

    local formspec = "size[6,6.5]" ..
        "label[0.5,0.5;2D Layout Autobuilder]" ..
        
        -- Shape Dropdown
        "label[0.5,1.0;Select 2D Shape:]" ..
        "dropdown[0.5,1.4;5,0.8;shape_select;" .. shape_list .. ";1]" ..
        
        -- Orientation Plane Dropdown
        "label[0.5,2.4;Select Target Plane:]" ..
        "dropdown[0.5,2.8;5,0.8;orient_select;Horizontal (Floor/Ceiling),Vertical (North/South Wall),Vertical (East/West Wall);1]" ..
        
        -- Radius Configuration
        "field[0.8,4.3;4,0.8;radius_input;Radius / Half-Length;" .. tostring(autobuild2d.radius) .. "]" ..
        
        -- Build Button
        "button[0.5,5.3;5,0.8;btn_start;Generate 2D Canvas]"
        
    minetest.show_formspec("autobuild2d:menu", formspec)
end

-- UI Interaction Handler
minetest.register_on_formspec_input(function(formname, fields)
    if formname ~= "autobuild2d:menu" then return end
    
    if fields.shape_select then autobuild2d.selected_shape = fields.shape_select end
    if fields.orient_select then autobuild2d.orientation = fields.orient_select end
    if fields.radius_input then autobuild2d.radius = tonumber(fields.radius_input) or 5 end
    
    if fields.btn_start then
        autobuild2d.active = true
        autobuild2d.queue = {}
        
        local r = autobuild2d.radius
        local p = minetest.localplayer:get_pos()
        local base = {x=math.floor(p.x), y=math.floor(p.y) - 1, z=math.floor(p.z)} -- Centered at feet
        
        -- Loop through a 2D bounding grid (-r to +r) across coordinate spaces (u, v)
        for u = -r, r do
            for v = -r, r do
                if SHAPE_REGISTRY_2D[autobuild2d.selected_shape](u, v, r) then
                    local world_pos = {}
                    
                    -- Map the abstract 2D grid coordinates (u,v) to 3D engine space based on orientation
                    if autobuild2d.orientation == "Horizontal (Floor/Ceiling)" then
                        world_pos = {x = base.x + u, y = base.y,     z = base.z + v}
                    elseif autobuild2d.orientation == "Vertical (North/South Wall)" then
                        world_pos = {x = base.x + u, y = base.y + v, z = base.z}
                    elseif autobuild2d.orientation == "Vertical (East/West Wall)" then
                        world_pos = {x = base.x,     y = base.y + v, z = base.z + u}
                    end
                    
                    table.insert(autobuild2d.queue, world_pos)
                end
            end
        end
        minetest.display_chat_message("Constructing 2D " .. autobuild2d.selected_shape .. " (" .. autobuild2d.orientation .. ")")
    end
end)

-- Background Packet Interaction Loop (Works in Midair)
minetest.register_globalstep(function(dtime)
    if not autobuild2d.active or #autobuild2d.queue == 0 then return end
    
    autobuild2d.timer = autobuild2d.timer + dtime
    if autobuild2d.timer >= autobuild2d.interval then
        autobuild2d.timer = 0
        
        local pos = table.remove(autobuild2d.queue, 1)
        
        -- Enforce holding a valid block
        if minetest.localplayer:get_wielded_item():get_name() == "" then
            autobuild2d.active = false
            minetest.display_chat_message("Autobuild stopped: Active slot empty.")
            return
        end
        
        -- Fast placement packet override
        minetest.interact("place", {type="node", under=pos, above=pos})
    end
end)

-- Register Chat Command
minetest.register_chatcommand("build2d", {
    func = function() 
        show_menu_2d() 
        return true 
    end
})
