// Formula modulator Lua script: Surge::Formula::prepareForEvaluation (sandboxed Lua compile) and valueAt.
#include "fuzz_common.h"
#include "dsp/modulators/FormulaModulationHelper.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    auto s = mayhem::makeSynth();
    // prepareForEvaluation derives the LFO id from the storage's position inside the patch's
    // formulamods array (it asserts that), so use the patch's own scene-0/LFO-0 formula slot.
    FormulaModulatorStorage &fs = s->storage.getPatch().formulamods[0][0];
    fs.setFormula(std::string((const char *)data, size));
    Surge::Formula::EvaluatorState es;
    if (!Surge::Formula::prepareForEvaluation(&s->storage, &fs, es, true))
        return 0;
    double phase = 0.0;
    int iphase = 0;
    for (int i = 0; i < 64; ++i)
    {
        es.released = i > 48;
        float r[Surge::Formula::max_formula_outputs];
        Surge::Formula::valueAt(iphase, phase, &s->storage, &fs, &es, r);
        phase += 0.13;
        if (phase > 1)
        {
            phase -= 1;
            iphase++;
        }
    }
    return 0;
}
