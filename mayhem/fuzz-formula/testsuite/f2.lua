function init(state)
    state.v = {}
    for i = 1, 8 do state.v[i] = (i % 3) / 3 end
    return state
end

function process(state)
    local idx = math.floor(state.phase * 8) + 1
    state.output = { state.v[idx], -state.v[idx], state.intphase % 2 }
    if state.released then state.output = 0 end
    return state
end
