local modname = core.get_current_modname()
local current_scale = 1.0

local function apply_scale(new_scale)
    current_scale = new_scale
    
    local player = core.localplayer
    if not player then 
        print("[" .. modname .. "] Player not found yet.")
        return false 
    end

    -- Main method (works in most cheat clients like Lunarchy)
    if player.set_properties then
        player:set_properties({
            visual_size = {x = new_scale, y = new_scale, z = new_scale}
        })
        return true
    end

    -- Alternative method
    local obj = player:get_object()
    if obj and obj.set_properties then
        obj:set_properties({
            visual_size = {x = new_scale, y = new_scale, z = new_scale}
        })
        return true
    end

    return false
end

core.register_chatcommand("scale", {
    params = "<number> | reset",
    description = "Set visual player size to any number (.scale 5, .scale 0.1, .scale 100, etc)",
    func = function(param)
        if param == "reset" or param == "1" then
            apply_scale(1.0)
            return true, "Visual size reset to normal (1x)"
        end

        local new_scale = tonumber(param)
        if new_scale then
            if apply_scale(new_scale) then
                return true, string.format("Visual size set to %.2f x", new_scale)
            else
                return false, "Could not apply scale. Try again after respawning."
            end
        else
            return false, "Usage: .scale <any number>   Example: .scale 5   or   .scale 0.3   or   .scale reset"
        end
    end
})

-- Apply saved scale when mod loads
core.after(1.5, function()
    apply_scale(current_scale)
    print("[" .. modname .. "] Player Scale CSM loaded! Use .scale <any number>")
end)

-- Reset on death
core.register_on_death(function()
    current_scale = 1.0
end)
