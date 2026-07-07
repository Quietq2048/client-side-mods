local autobuild = {
    selected_shape = "Box",
    radius = 3,
    queue = {},
    timer = 0,
    interval = 0.05, 
    active = false
}

-- Registry of 26 Shape Math Functions
local SHAPE_REGISTRY = {
    -- Box / Hollow Box
    Box = function(x,y,z,r) return true end,
    ["Hollow Box"] = function(x,y,z,r) return (math.abs(x)==r or math.abs(y)==r or math.abs(z)==r) end,
    -- Sphere / Hollow
    Sphere = function(x,y,z,r) return (x*x + y*y + z*z) <= (r*r) end,
    ["Hollow Sphere"] = function(x,y,z,r) local d = (x*x + y*y + z*z); return d <= (r*r) and d >= ((r-1)*(r-1)) end,
    -- Cylinder / Hollow
    Cylinder = function(x,y,z,r) return (x*x + z*z) <= (r*r) end,
    ["Hollow Cylinder"] = function(x,y,z,r) local d = (x*x + z*z); return d <= (r*r) and d >= ((r-1)*(r-1)) end,
    -- Pyramid / Hollow
    Pyramid = function(x,y,z,r) return y >= -r and math.abs(x) <= (r-y) and math.abs(z) <= (r-y) end,
    ["Hollow Pyramid"] = function(x,y,z,r) return y >= -r and (math.abs(x) == (r-y) or math.abs(z) == (r-y) or y == -r) end,
    -- Cone / Hollow
    Cone = function(x,y,z,r) return y >= -r and (x*x + z*z) <= ((r-y)*(r-y)/4) end,
    ["Hollow Cone"] = function(x,y,z,r) local d = (x*x + z*z); local max_d = ((r-y)*(r-y)/4); return y >= -r and d <= max_d and d >= (max_d - 2) end,
    -- Diamond / Hollow
    Diamond = function(x,y,z,r) return (math.abs(x) + math.abs(y) + math.abs(z)) <= r end,
    ["Hollow Diamond"] = function(x,y,z,r) local d = (math.abs(x) + math.abs(y) + math.abs(z)); return d <= r and d >= (r-1) end,
    -- Torus (Donut) / Hollow
    Torus = function(x,y,z,r) local d = math.sqrt(x*x + z*z); return (d-r)^2 + y*y <= (r/2)^2 end,
    ["Hollow Torus"] = function(x,y,z,r) local d = math.sqrt(x*x + z*z); local dist = (d-r)^2 + y*y; return dist <= (r/2)^2 and dist >= ((r/2)-1)^2 end,
    -- Dome / Hollow
    Dome = function(x,y,z,r) return y >= 0 and (x*x + y*y + z*z) <= (r*r) end,
    ["Hollow Dome"] = function(x,y,z,r) local d = (x*x + y*y + z*z); return y >= 0 and d <= (r*r) and d >= ((r-1)*(r-1)) end,
    -- Cross / Hollow
    Cross = function(x,y,z,r) return (math.abs(x) <= r/3 and math.abs(y) <= r) or (math.abs(y) <= r/3 and math.abs(x) <= r) end,
    ["Hollow Cross"] = function(x,y,z,r) return (math.abs(x) <= r/3 and math.abs(y) <= r and (math.abs(x) == math.floor(r/3) or math.abs(y) == r)) end,
    -- Ring / Hollow
    Ring = function(x,y,z,r) return y == 0 and (x*x + z*z) <= (r*r) end,
    ["Hollow Ring"] = function(x,y,z,r) local d = (x*x + z*z); return y == 0 and d <= (r*r) and d >= ((r-1)*(r-1)) end,
    -- Spiral / Hollow
    Spiral = function(x,y,z,r) return math.floor(math.atan2(z, x) * r / math.pi) == y end,
    ["Hollow Spiral"] = function(x,y,z,r) return math.floor(math.atan2(z, x) * r / math.pi) == y end,
    -- Pillars (4 Corners)
    Pillars = function(x,y,z,r) return math.abs(x)==r and math.abs(z)==r end,
    ["Hollow Pillars"] = function(x,y,z,r) return math.abs(x)==r and math.abs(z)==r end,
    -- Staircase (Spiral)
    Staircase = function(x,y,z,r) return y == math.floor(math.atan2(z,x)*2) end,
    ["Hollow Staircase"] = function(x,y,z,r) return y == math.floor(math.atan2(z,x)*2) end
}

-- UI Setup
local function show_autobuild_menu()
    local shape_list = ""
    for name, _ in pairs(SHAPE_REGISTRY) do shape_list = shape_list .. name .. "," end
    shape_list = string.sub(shape_list, 1, -2) -- Remove trailing comma

    local formspec = "size[6,6]" ..
        "label[0.5,0.5;Autobuild: 26 Shapes Available]" ..
        "dropdown[0.5,1.2;5,0.8;shape_select;" .. shape_list .. ";1]" ..
        "field[0.8,2.7;4,0.8;radius_input;Radius / Size;" .. tostring(autobuild.radius) .. "]" ..
        "button[0.5,4.5;5,0.8;btn_start;Start Auto Build]"
    minetest.show_formspec("autobuild:menu", formspec)
end

-- Event Handling
minetest.register_on_formspec_input(function(formname, fields)
    if formname ~= "autobuild:menu" then return end
    if fields.shape_select then autobuild.selected_shape = fields.shape_select end
    if fields.radius_input then autobuild.radius = tonumber(fields.radius_input) or 3 end
    if fields.btn_start then
        autobuild.active = true
        autobuild.queue = {}
        local r = autobuild.radius
        local p = minetest.localplayer:get_pos()
        local base = {x=math.floor(p.x), y=math.floor(p.y), z=math.floor(p.z)}
        
        -- Generate Queue
        for x = -r, r do for y = -r, r do for z = -r, r do
            if SHAPE_REGISTRY[autobuild.selected_shape](x,y,z,r) then
                table.insert(autobuild.queue, {x=base.x+x, y=base.y+y, z=base.z+z})
            end
        end end end
        minetest.display_chat_message("Building " .. autobuild.selected_shape)
    end
end)

-- Placement Loop
minetest.register_globalstep(function(dtime)
    if not autobuild.active or #autobuild.queue == 0 then return end
    autobuild.timer = autobuild.timer + dtime
    if autobuild.timer >= autobuild.interval then
        autobuild.timer = 0
        local pos = table.remove(autobuild.queue, 1)
        if minetest.localplayer:get_wielded_item():get_name() == "" then
            autobuild.active = false
            minetest.display_chat_message("Autobuild stopped: No block in hand.")
            return
        end
        minetest.interact("place", {type="node", under=pos, above=pos})
    end
end)

minetest.register_chatcommand("autobuild", {func = function() show_autobuild_menu() return true end})
