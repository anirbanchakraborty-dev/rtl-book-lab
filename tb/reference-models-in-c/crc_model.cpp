// The reference model: the crc32 function of zlib, behind functions that a testbench can call.
#include <cstdint>
#include <vector>
#include <zlib.h>

// listing:model
// The value of each model so far. A model is known to the testbench by its place in the list.
static std::vector<uint32_t> values;

extern "C" {

int32_t crc_new() {
  values.push_back(0);
  return int32_t(values.size()) - 1;
}

int32_t crc_start(int32_t model) {
  values.at(model) = 0;
  return 0;
}

int32_t crc_byte(int32_t model, int32_t data) {
  const Bytef byte = Bytef(data);
  values.at(model) = crc32(values.at(model), &byte, 1);
  return 0;
}

int32_t crc_value(int32_t model) { return int32_t(values.at(model)); }

}  // extern "C"
// end:model
