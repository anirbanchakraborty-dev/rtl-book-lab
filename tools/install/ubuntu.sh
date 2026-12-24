# The installation of the book's Part I tools on Ubuntu 24.04, as the chapter prints
# it. The automated checks run this file on a fresh machine.
sudo apt-get install -y libgnat-13
brew install uv verilator icarus-verilog nvc yosys sby yices2 bitwuzla surfer graphviz

mkdir -p ~/.local/share/ghdl ~/.local/share/verible ~/rtl-downloads
cd ~/rtl-downloads
curl -fLO https://github.com/ghdl/ghdl/releases/download/v6.1.0/ghdl-llvm-6.1.0-ubuntu24.04-x86_64.tar.gz
curl -fLO https://github.com/chipsalliance/verible/releases/download/v0.0-4163-g6cce8f19/verible-v0.0-4163-g6cce8f19-linux-static-x86_64.tar.gz
echo "6e72cc16852b9ebd8b125d5350df29a69a9c28644c986218d87fecf01b8a32b6  ghdl-llvm-6.1.0-ubuntu24.04-x86_64.tar.gz" | sha256sum -c - &&
  tar -xzf ghdl-llvm-6.1.0-ubuntu24.04-x86_64.tar.gz -C ~/.local/share/ghdl --strip-components 1
echo "ddb9c7ea1fe60146ce2fc9f2f2d7a6c0257d08bf51a98dc0ccb4b47b44161bd8  verible-v0.0-4163-g6cce8f19-linux-static-x86_64.tar.gz" | sha256sum -c - &&
  tar -xzf verible-v0.0-4163-g6cce8f19-linux-static-x86_64.tar.gz -C ~/.local/share/verible --strip-components 1

echo 'export PATH="$PATH:$HOME/.local/share/ghdl/bin:$HOME/.local/share/verible/bin"' >> ~/.profile
source ~/.profile
