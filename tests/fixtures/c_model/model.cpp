// The model: the value plus one. The library zlib is used to see that it is linked.
#include <cstdint>
#include <zlib.h>

extern "C" int32_t plus_one_model(int32_t x) { return zlibVersion()[0] == '1' ? x + 1 : -1; }
