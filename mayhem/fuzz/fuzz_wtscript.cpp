// Wavetable script (.wtscript): LuaWTEvaluator::loadWtscriptForTesting (header, XML, zstd+binn snapshots,
// Lua script parse).
#include "fuzz_common.h"
#include "dsp/WavetableScriptEvaluator.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    auto s = mayhem::makeSynth();
    auto p = mayhem::writeInput(data, size, "input.wtscript");
    if (p.empty())
        return 0;
    auto la = std::make_unique<Surge::WavetableScript::LuaWTEvaluator>();
    auto oscdata = &(s->storage.getPatch().scene[0].osc[0]);
    la->loadWtscriptForTesting(p, &s->storage, oscdata);
    return 0;
}
