# The installation of the book's Part I tools on macOS, as the chapter prints
# it. The automated checks run this file on a fresh machine.
brew install git uv verilator icarus-verilog nvc yosys sby yices2 bitwuzla surfer graphviz

mkdir -p ~/.local/share/ghdl ~/.local/share/verible ~/rtl-downloads
cd ~/rtl-downloads
curl -fLO https://github.com/ghdl/ghdl/releases/download/v6.1.0/ghdl-llvm-6.1.0-macos15-aarch64.tar.gz
curl -fLO https://github.com/chipsalliance/verible/releases/download/v0.0-4163-g6cce8f19/verible-v0.0-4163-g6cce8f19-macOS.tar.gz
echo "9defba7b07521294246e0623f63b7c68400c20043522f0521caa11cd55098db0  ghdl-llvm-6.1.0-macos15-aarch64.tar.gz" | shasum -a 256 -c - &&
  tar -xzf ghdl-llvm-6.1.0-macos15-aarch64.tar.gz -C ~/.local/share/ghdl --strip-components 1
echo "a0e818bebc7b67938f5846f3450d10edaa6f38fa74420a894a7148aed8e21ab3  verible-v0.0-4163-g6cce8f19-macOS.tar.gz" | shasum -a 256 -c - &&
  tar -xzf verible-v0.0-4163-g6cce8f19-macOS.tar.gz -C ~/.local/share/verible --strip-components 1

echo 'export PATH="$PATH:$HOME/.local/share/ghdl/bin:$HOME/.local/share/verible/bin"' >> ~/.zprofile
source ~/.zprofile
