local modname = core.get_current_modname()

local function play_anim(anim)
    local player = core.localplayer
    if not player or not player.set_animation then
        return false, "Animation not supported on this client"
    end

    local success = false

    if anim == "punch" then
        player:set_animation({name = "player_punch", speed = 2.0, loop = false})
        success = true
    elseif anim == "spin" then
        player:set_animation({name = "player_spin", speed = 3.0, loop = true})
        success = true
    elseif anim == "wave" then
        player:set_animation({name = "wave", speed = 1.0, loop = true})
        success = true
    elseif anim == "dance" then
        player:set_animation({name = "dance", speed = 1.5, loop = true})
        success = true
    elseif anim == "sit" then
        player:set_animation({name = "sit", speed = 1.0, loop = true})
        success = true
    elseif anim == "lay" or anim == "sleep" then
        player:set_animation({name = "lay", speed = 1.0, loop = true})
        success = true
    elseif anim == "damage" then
        player:set_animation({name = "player_damage", speed = 1.0, loop = false})
        success = true
    else
        -- Try default stand animation to stop
        player:set_animation({name = "player_stand", speed = 1.0})
        return true, "Stopped / Unknown animation"
    end

    if success then
        return true, "Playing: " .. anim
    end
end

core.register_chatcommand("anim", {
    params = "punch | spin | wave | dance | sit | lay | damage | stop",
    func = function(param)
        return play_anim(param)
    end
})

core.register_chatcommand("anims", {
    func = function()
        return true, "Try: punch, spin, wave, dance, sit, lay, damage, stop"
    end
})

print("[" .. modname .. "] Animation Player loaded")
print("Commands: .anim punch | .anim spin | .anim dance | .anim stop")
