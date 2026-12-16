// Scala tuning files: SurgeStorage::loadTuningFromSCL (.scl) or loadMappingFromKBM (.kbm), chosen by the
// first input byte, then render a note through the retuned pitch table.
#include "fuzz_common.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    if (size < 1)
        return -1;
    bool kbm = data[0] & 1;
    auto s = mayhem::makeSynth();
    auto p = mayhem::writeInput(data + 1, size - 1, kbm ? "input.kbm" : "input.scl");
    if (p.empty())
        return 0;
    if (kbm)
        s->storage.loadMappingFromKBM(p);
    else
        s->storage.loadTuningFromSCL(p);
    mayhem::play(s.get(), 4);
    return 0;
}
