// A small fuzzer. It keeps every list of bytes that made the circuit do something new, and changes the kept ones.
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <vector>

#include "Vfuzz_tb__Syms.h"
#include "svdpi.h"

using List = std::vector<uint8_t>;

static const size_t LONGEST = 256;  // bytes in a list
static std::mt19937 dice;
static std::vector<List> kept;
static std::vector<uint8_t> seen;  // for each point, the kinds of count already met
static List now;
static size_t place = 0;
static long lists = 0, limit = 0;
static bool guided = true;

static uint32_t below(uint32_t n) { return dice() % n; }

static List any(size_t most) {
  List list(1 + below(most));
  for (auto& byte : list) byte = dice();
  return list;
}

// listing:change
static List changed(List list) {
  for (int times = 1 << below(4); times > 0; times--) {
    size_t at = below(list.size());
    switch (below(5)) {
      case 0: list[at] ^= 1 << below(8); break;
      case 1: list[at] = dice(); break;
      case 2: list.insert(list.begin() + at, dice()); break;
      case 3: if (list.size() > 1) list.erase(list.begin() + at); break;
      default: {  // a piece of another kept list
        const List& other = kept[below(kept.size())];
        size_t from = below(other.size());
        size_t count = 1 + below(std::min<size_t>(other.size() - from, 32));
        List piece(other.begin() + from, other.begin() + from + count);
        list.insert(list.begin() + at, piece.begin(), piece.end());
      }
    }
  }
  if (list.size() > LONGEST) list.resize(LONGEST);
  return list;
}
// end:change

// listing:points
// Verilator's own counters, one for each line, branch and signal edge of the design.
static uint32_t* counters(size_t& number) {
  auto* scope = static_cast<const VerilatedScope*>(svGetScope());
  auto& points = static_cast<Vfuzz_tb__Syms*>(scope->symsp())->vlInst.TOP.__Vcoverage;
  number = sizeof(points) / sizeof(points[0]);
  return reinterpret_cast<uint32_t*>(points);
}

// 1, 2, 3, 4 to 7, 8 to 15, 16 to 31, 32 to 127, and 128 or more are eight different kinds of count.
static uint8_t kind(uint32_t count) {
  if (count < 4) return count ? 1 << (count - 1) : 0;
  return count < 8 ? 8 : count < 16 ? 16 : count < 32 ? 32 : count < 128 ? 64 : 128;
}

static bool something_new() {
  size_t number;
  uint32_t* count = counters(number);
  seen.resize(number);
  bool news = false;
  for (size_t i = 0; i < number; i++) {
    if (kind(count[i]) & ~seen[i]) news = true;
    seen[i] |= kind(count[i]);
  }
  return news;
}
// end:points

// listing:shorten
// A list that broke a rule is tried again without one piece after another, in halves first and single bytes last.
static List broken;
static bool breaks = false, shorter = false;
static size_t piece = 0, from = 0;

static bool next_shorter() {
  if (from >= broken.size()) {
    if (piece == 1 && !shorter) return false;
    piece = std::max<size_t>(1, piece / 2);
    from = 0;
    shorter = false;
  }
  now = broken;
  now.erase(now.begin() + from, now.begin() + std::min(from + piece, now.size()));
  return true;
}
// end:shorten

static double clocks() { return Verilated::threadContextp()->time() / 1e10; }  // in millions, 10 ns each

static void tell() {
  size_t points = std::count_if(seen.begin(), seen.end(), [](uint8_t s) { return s != 0; });
  printf("%ld lists, %.1f million clock cycles, %zu lists kept, %zu of %zu points reached\n", lists, clocks(),
         kept.size(), points, seen.size());
}

static long setting(const char* name, long normal) {
  const char* text = getenv(name);
  return text ? atol(text) : normal;
}

extern "C" int next_list() {
  if (lists == 0) {
    dice.seed(setting("SEED", 8));
    limit = setting("LISTS", 3000);
    guided = !setting("BLIND", 0);
  }
  if (!broken.empty()) {
    if (!next_shorter()) {
      printf("shortened to %zu bytes:", broken.size());
      for (uint8_t byte : broken) printf(" %02x", byte);
      printf("\n");
      return 0;
    }
  } else if (lists == limit || clocks() >= setting("CLOCKS", 1000000)) {
    tell();
    return 0;
  } else {
    lists++;
    // listing:choose
    if (!guided) now = any(LONGEST);
    else if (kept.empty() || below(20) == 0) now = any(64);
    else now = changed(kept[below(kept.size())]);
    // end:choose
  }
  place = 0;
  size_t number;
  uint32_t* count = counters(number);
  memset(count, 0, number * sizeof(*count));
  return 1;
}

extern "C" int next_byte() { return place < now.size() ? now[place++] : -1; }

extern "C" void rule_broken() { breaks = true; }

extern "C" int broken_lists() { return !broken.empty(); }

extern "C" void list_done() {
  if (!broken.empty()) {  // shortening
    if (breaks && !now.empty()) {
      broken = now;
      shorter = true;
    } else {
      from += piece;
    }
  } else {
    if (something_new()) kept.push_back(now);
    if (breaks) {
      tell();
      printf("list %ld broke a rule, with %zu bytes\n", lists, now.size());
      broken = now;
      piece = std::max<size_t>(1, broken.size() / 2);
      from = 0;
    }
  }
  breaks = false;
}
