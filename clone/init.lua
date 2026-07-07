local modname = core.get_current_modname()

local enabled = false
local fake_nametag = nil

local function toggle_fake_clone()
    enabled = not enabled
    
    local player = core.localplayer
    if not player then return end

    if enabled then
        -- Fake nametag above you
        fake_nametag = player:hud_add({
            type = "text",
            position = {x = 0.5, y = 0.3},
            offset = {x = 0, y = -80},
            text = player:get_player_name() .. " (Clone)",
            number = 0xFF00FF,  -- pink
            scale = {x = 2, y = 2},
            alignment = {x = 0.5, y = 0.5},
        })
        print("[" .. modname .. "] Fake Clone enabled (visual only)")
    else
        if fake_nametag then
            player:hud_remove(fake_nametag)
            fake_nametag = nil
        end
        print("[" .. modname .. "] Fake Clone disabled")
    end
end

core.register_chatcommand("clone", {
    params = "on | off",
    description = "Fake player clone (safe version)",
    func = function(param)
        if param == "on" then
            if not enabled then toggle_fake_clone() end
            return true, "Fake clone ON"
        elseif param == "off" then
            if enabled then toggle_fake_clone() end
            return true, "Fake clone OFF"
        end
    end
})

print("[" .. modname .. "] Safe Fake Clone loaded!")
print("Use: .clone on | .clone off")
