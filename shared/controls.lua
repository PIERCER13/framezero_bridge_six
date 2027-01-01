--[[
    FRAMEZERO BRIDGE - CONTROLES / CONTROLS

    [PT] Nomes INPUT_* do GTA VI 1.0.2.1 e o número de cada um, para interação, combate, veículos e
         menus.
    [EN] GTA VI 1.0.2.1 INPUT_* names and the number of each, for interaction, combat, vehicles and
         menus.
]]
framezero = framezero or {}

framezero.Inputs = {
    -- Movimento & Ação
    INPUT_MOVE_UP_ONLY        = 32,  -- W
    INPUT_MOVE_DOWN_ONLY      = 33,  -- S
    INPUT_MOVE_LEFT_ONLY      = 34,  -- A
    INPUT_MOVE_RIGHT_ONLY     = 35,  -- D
    INPUT_SPRINT              = 21,  -- Left Shift
    INPUT_JUMP                = 22,  -- Space
    INPUT_ENTER               = 23,  -- F
    INPUT_DUCK                = 36,  -- Left Ctrl
    INPUT_CONTEXT             = 38,  -- E
    INPUT_COVER               = 44,  -- Q
    INPUT_RELOAD              = 45,  -- R
    INPUT_DETONATE            = 47,  -- G
    INPUT_VEH_DUCK            = 73,  -- X
    INPUT_CHARACTER_WHEEL     = 19,  -- Left Alt

    -- Combate & Armas
    INPUT_ATTACK              = 24,  -- LMB
    INPUT_AIM                 = 25,  -- RMB
    INPUT_SELECT_WEAPON       = 37,  -- TAB
    INPUT_MELEE_ATTACK_LIGHT  = 140, -- R / Melee
    INPUT_WEAPON_WHEEL_NEXT   = 14,  -- Scroll Down
    INPUT_WEAPON_WHEEL_PREV   = 15,  -- Scroll Up

    -- Veículos
    INPUT_VEH_ACCELERATE      = 71,  -- W
    INPUT_VEH_BRAKE           = 72,  -- S
    INPUT_VEH_EXIT            = 75,  -- F
    INPUT_VEH_HANDBRAKE       = 76,  -- Space
    INPUT_VEH_HORN            = 86,  -- E
    INPUT_VEH_HEADLIGHT       = 74,  -- H
    INPUT_VEH_CIN_CAM         = 80,  -- R

    -- Menus & Sistema
    INPUT_FRONTEND_ACCEPT     = 201, -- Enter
    INPUT_FRONTEND_CANCEL     = 202, -- Backspace / ESC
    INPUT_FRONTEND_PAUSE      = 200, -- ESC
    INPUT_INTERACTION_MENU    = 244, -- M
    INPUT_PUSH_TO_TALK        = 249, -- N
    INPUT_MP_TEXT_CHAT_ALL    = 245, -- T
    INPUT_REPLAY_START_STOP   = 288, -- F1
    INPUT_PHONE               = 27,  -- Up Arrow
}

function framezero.GetInputControl(name)
    return framezero.Inputs[tostring(name or ""):upper()]
end

function framezero.IsInputJustPressed(name)
    if framezero.IsServer then return false end
    local idx = type(name) == "number" and name or framezero.GetInputControl(name)
    if not idx or type(IsControlJustPressed) ~= "function" then return false end
    return IsControlJustPressed(0, idx) == true
end

exports("GetInputs", function() return framezero.Inputs end)
exports("GetInputControl", framezero.GetInputControl)
exports("IsInputJustPressed", framezero.IsInputJustPressed)
