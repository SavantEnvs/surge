// .wav wavetable loader: SurgeStorage::load_wt_wav_portable (RIFF chunks fmt/data/smpl/clm/cue/srge/uhWT)
// and Wavetable::BuildWT.
#include "fuzz_common.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    auto s = mayhem::makeSynth();
    auto p = mayhem::writeInput(data, size, "input.wav");
    if (p.empty())
        return 0;
    Wavetable wt;
    std::string metadata;
    s->storage.load_wt_wav_portable(p, &wt, metadata);
    return 0;
}
