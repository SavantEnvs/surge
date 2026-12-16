function process(state)
    state.output = math.sin(state.phase * 2 * math.pi) * (1 - state.deform)
    return state
end
