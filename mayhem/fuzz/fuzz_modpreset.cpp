// Modulator preset (.modpreset XML): ModulatorPreset::loadPresetFrom (LFO params, step sequencer, MSEG,
// formula), then render with a note held so the loaded modulator is evaluated.
#include "fuzz_common.h"
#include "ModulatorPresetManager.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    auto s = mayhem::makeSynth();
    auto p = mayhem::writeInput(data, size, "input.modpreset");
    if (p.empty())
        return 0;
    Surge::Storage::ModulatorPreset mp;
    mp.loadPresetFrom(p, &s->storage, 0, 0);
    mayhem::play(s.get(), 8);
    return 0;
}
