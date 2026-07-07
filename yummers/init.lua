local modname = core.get_current_modname()

local current_scale = 1.0
local growth_per_eat = 0.01

local function apply_scale(scale)
    current_scale = scale
    local player = core.localplayer
    if not player then return end

    -- Reliable scaling method from previous CSM
    if player.set_properties then
        player:set_properties({
            visual_size = {x = scale, y = scale, z = scale}
        })
        return true
    end

    -- Alternative method
    local obj = player:get_object()
    if obj and obj.set_properties then
        obj:set_properties({
            visual_size = {x = scale, y = scale, z = scale}
        })
        return true
    end

    return false
end

local function on_eat(item_name)
    if not item_name then return end

    -- Foods (including cooked mutton)
    if item_name:find("cooked_mutton") or item_name:find("mutton") or 
       item_name:find("beef") or item_name:find("pork") or item_name:find("chicken") or
       item_name:find("apple") or item_name:find("bread") or item_name:find("cookie") or
       item_name:find("pie") or item_name:find("stew") or item_name:find("cake") then
        
        current_scale = current_scale + growth_per_eat
        apply_scale(current_scale)
        
        -- Minimal message (only once every few eats)
        if math.random(1,3) == 1 then
            print("[" .. modname .. "] Ate food → Scale: " .. string.format("%.2f", current_scale))
        end
    end
end

core.register_on_item_use(function(itemstack, pointed_thing)
    if itemstack then
        on_eat(itemstack:get_name())
    end
    return false
end)

core.register_chatcommand("grow", {
    params = "<amount> | reset",
    func = function(param)
        if param == "reset" then
            current_scale = 1.0
            apply_scale(1.0)
            return true, "Size reset to normal"
        end
        local amt = tonumber(param)
        if amt then
            current_scale = current_scale + amt
            apply_scale(current_scale)
            return true, "Scale set to " .. string.format("%.2f", current_scale)
        end
    end
})

core.register_chatcommand("resetgrow", {
    func = function()
        current_scale = 1.0
        apply_scale(1.0)
        return true, "Reset complete"
    end
})

print("[" .. modname .. "] EatGrow loaded - 0.10 growth per food (cooked mutton supported)")
