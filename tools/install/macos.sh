# The installation of the book's Part I tools on macOS, as the chapter prints it.
# The automated checks source this file on a fresh Mac.
brew install git uv verilator icarus-verilog nvc yosys sby yices2 bitwuzla surfer graphviz

mkdir -p ~/.local/share/ghdl ~/.local/share/verible
curl -fL https://github.com/ghdl/ghdl/releases/download/v6.1.0/ghdl-llvm-6.1.0-macos15-aarch64.tar.gz |
  tar -xz -C ~/.local/share/ghdl --strip-components 1
curl -fL https://github.com/chipsalliance/verible/releases/download/v0.0-4163-g6cce8f19/verible-v0.0-4163-g6cce8f19-macOS.tar.gz |
  tar -xz -C ~/.local/share/verible --strip-components 1

echo 'export PATH="$HOME/.local/share/ghdl/bin:$HOME/.local/share/verible/bin:$PATH"' >> ~/.zprofile
source ~/.zprofile
