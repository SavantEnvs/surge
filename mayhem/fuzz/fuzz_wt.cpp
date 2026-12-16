// .wt ('vawt') wavetable loader: SurgeStorage::load_wt_wt (header, frames, trailing XML metadata)
// and Wavetable::BuildWT.
#include "fuzz_common.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    auto s = mayhem::makeSynth();
    auto p = mayhem::writeInput(data, size, "input.wt");
    if (p.empty())
        return 0;
    Wavetable wt;
    std::string metadata;
    s->storage.load_wt_wt(p, &wt, metadata);
    Wavetable wt2;
    s->storage.load_wt_wt_mem((const char *)data, size, &wt2);
    return 0;
}
