// Shared helpers for the Surge fuzz harnesses (mayhem integration).
#pragma once
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <string>
#include <unistd.h>

#include "SurgeSynthesizer.h"

namespace mayhem
{
struct NullLayer : public SurgeSynthesizer::PluginLayer
{
    void surgeParameterUpdated(const SurgeSynthesizer::ID &, float) override {}
    void surgeMacroUpdated(long, float) override {}
};

// Surge creates its user-data directory under $HOME on construction. Point HOME at a private
// scratch dir under $TMPDIR so the harness never depends on (or writes to) the real home.
inline const std::string &scratchDir()
{
    static std::string dir = [] {
        const char *t = getenv("TMPDIR");
        std::string tmpl = std::string(t && *t ? t : "/tmp") + "/surgefuzz.XXXXXX";
        std::string buf = tmpl;
        if (!mkdtemp(buf.data()))
            abort();
        setenv("HOME", buf.c_str(), 1);
        unsetenv("XDG_DOCUMENTS_DIR");
        unsetenv("XDG_DATA_HOME");
        unsetenv("XDG_CONFIG_HOME");
        return buf;
    }();
    return dir;
}

// A fresh headless synth per input, so nothing an input loads survives into the next one.
inline std::unique_ptr<SurgeSynthesizer> makeSynth()
{
    scratchDir();
    static NullLayer layer;
    auto s = std::make_unique<SurgeSynthesizer>(&layer, SurgeStorage::skipPatchLoadDataPathSentinel);
    s->setSamplerate(48000);
    s->time_data.tempo = 120;
    s->time_data.ppqPos = 0;
    return s;
}

// Write the input to <scratch>/<name>; returns the path ("" on failure).
inline std::string writeInput(const uint8_t *data, size_t size, const char *name)
{
    std::string p = scratchDir() + "/" + name;
    FILE *f = fopen(p.c_str(), "wb");
    if (!f)
        return "";
    if (size)
        fwrite(data, 1, size, f);
    fclose(f);
    return p;
}

// Run the synth a little, with a note held, so whatever the input configured gets evaluated.
inline void play(SurgeSynthesizer *s, int blocks = 16)
{
    s->process();
    s->playNote(0, 60, 100, 0);
    for (int i = 0; i < blocks; ++i)
        s->process();
    s->releaseNote(0, 60, 0);
    for (int i = 0; i < 4; ++i)
        s->process();
}
} // namespace mayhem
