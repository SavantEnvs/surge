// .fxp patch loader: SurgeSynthesizer::loadPatchByPath -> FXP header -> loadRaw -> SurgePatch::load_patch
// (sub3 header, TinyXML patch, embedded wavetables, zstd+binn tail), then render with a note held.
#include "fuzz_common.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    auto s = mayhem::makeSynth();
    auto p = mayhem::writeInput(data, size, "input.fxp");
    if (p.empty())
        return 0;
    if (s->loadPatchByPath(p.c_str(), -1, "fuzz"))
        mayhem::play(s.get());
    return 0;
}
