// The same work in one call for each byte, or in a single call for the whole message.
#include "Vcrossing_tb__Dpi.h"
#include <chrono>
#include <zlib.h>

// With the block the compiler compares each function with its prototype in the header.
extern "C" {

// listing:message
int crc_of(const svOpenArrayHandle message) {
  const auto bytes = static_cast<const Bytef*>(svGetArrayPtr(message));
  return int(crc32(0, bytes, uInt(svSize(message, 1))));
}
// end:message

int crc_add(int value, int data) {
  const Bytef byte = Bytef(data);
  return int(crc32(uInt(value), &byte, 1));
}

int microseconds() {
  const auto now = std::chrono::steady_clock::now().time_since_epoch();
  return int(std::chrono::duration_cast<std::chrono::microseconds>(now).count());
}

}  // extern "C"
