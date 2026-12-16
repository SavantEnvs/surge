// Patch-browser search query: PatchDBQueryParser::parseQuery (PEGTL grammar) and PatchDB::sqlWhereClauseFor.
#include <cstdint>
#include <string>
#include "PatchDB.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    auto t = Surge::PatchStorage::PatchDBQueryParser::parseQuery(std::string((const char *)data, size));
    if (t)
        Surge::PatchStorage::PatchDB::sqlWhereClauseFor(t);
    return 0;
}
