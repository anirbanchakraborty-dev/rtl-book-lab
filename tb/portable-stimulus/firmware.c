// A short program for a processor, on top of the driver that pssc wrote in C.
#define PSSC_MEM_ACCESS_FUNCTIONS
#include "generated/c/uart.c"

// listing:bus
// The two functions of the test that stand for a store and a load of the processor.
typedef void (*store_t)(uint32_t address, uint32_t data);
typedef uint32_t (*load_t)(uint32_t address);

static store_t store;
static load_t load;

void pssc_mem_write32(pssc_addr_t address, uint32_t data) { store((uint32_t)address, data); }

uint32_t pssc_mem_read32(pssc_addr_t address) { return load((uint32_t)address); }
// end:bus

// listing:firmware
// Send eight letters, two at a time, and count the ones that come back wrong.
int firmware(store_t test_store, load_t test_load) {
  static const uint8_t text[] = "portable";
  int wrong = 0;
  uart_c uart;
  store = test_store;
  load = test_load;
  uart_init(&uart, 0);
  uart_set_speed(&uart, 2);
  for (int i = 0; i < 8; i += 2) {
    uart_send(&uart, text[i]);
    uart_send(&uart, text[i + 1]);
    if (uart_receive(&uart) != text[i]) ++wrong;
    if (uart_receive(&uart) != text[i + 1]) ++wrong;
  }
  return wrong;
}
// end:firmware
