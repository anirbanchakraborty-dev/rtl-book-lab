// The processor time this program has used, in microseconds, for a testbench to read.
#include <ctime>
extern "C" long long cpu_microseconds() {
    return static_cast<long long>(std::clock()) * 1000000 / CLOCKS_PER_SEC;
}
