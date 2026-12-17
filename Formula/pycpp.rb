class Pycpp < Formula
  desc "Build importable C++ packages for Python and wire up PyCharm on macOS"
  homepage "https://github.com/opus-arc/pycpp"
  url "https://github.com/opus-arc/pycpp/archive/refs/tags/v1.4.8.tar.gz"
  version "1.4.8"
  sha256 "94b1ca19b2a3a454848f5733d31e8601a340d11adabe4085f495723c531ada63"

  depends_on arch: :arm64
  depends_on "cmake"
  depends_on :macos
  depends_on "ninja"
  depends_on "python@3.14"

  resource "clang" do
    url "https://files.pythonhosted.org/packages/50/a4/608c542925949b300a295baa422b568f835044c5e3ad20820676b840228a/clang-21.1.7-py3-none-any.whl", using: :nounzip
    sha256 "23ee8f7b62af648009aee5139516b2a2a9320680dbce6e42a53e48bd5e8983ea"
  end

  resource "lsp4ij" do
    url "https://downloads.marketplace.jetbrains.com/files/23257/1230495/lsp4ij-0.30.2.zip", using: :nounzip
    sha256 "3adbf7f866f07721275bf7fb5722ce0b91213248f3a9a82c4530acb16994796f"
  end

  resource "pybind11" do
    url "https://files.pythonhosted.org/packages/33/fd/8762f7ee3e4e4be6d1d846cffb4916dd9bb02b2f800d3603718a0efe494c/pybind11-3.1.0-py3-none-any.whl", using: :nounzip
    sha256 "b8488090f8acffbcb6b5d6a85571a6827a0a2981ffb75e5a0b27b87c4a6b7dd0"
  end

  def install
    python = Formula["python@3.14"].opt_bin/"python3.14"
    system python, "-m", "venv", "--without-pip", libexec
    wheels = buildpath/"wheels"
    wheels.mkpath
    resources.each do |r|
      if r.name == "lsp4ij"
        cp r.cached_download, libexec/"lsp4ij.zip"
      else
        cp r.cached_download, wheels/File.basename(r.url)
      end
    end
    system python, "-m", "pip", "--isolated", "--python", libexec/"bin/python",
           "install", "--no-index", "--no-deps", "--no-compile", *wheels.glob("*.whl")
    (libexec/"lib/python3.14/site-packages").install "pycppkit"
    (libexec/"bin/pycpp").write <<~PYTHON
      #!#{opt_libexec}/bin/python -I
      import pycppkit
      pycppkit.main()
    PYTHON
    chmod 0755, libexec/"bin/pycpp"
    bin.install_symlink libexec/"bin/pycpp"
  end

  def caveats
    <<~EOS
      Run pycpp init NAME [PARENT] and include public headers in pycpp-bridge.hpp.
      Run pycpp ls to list packages. Plain pycpp init keeps the classic cpp starter.
      Use pycpp move SOURCE DESTINATION to relocate one. Update imports yourself.
      Restart PyCharm once after a plugin update. Back up C++ sources separately.
      Preview cleanup with pycpp clear [PATH] --dry-run.
    EOS
  end

  test do
    assert_match "pycpp #{version}", shell_output("#{bin}/pycpp --version")
    python = Formula["python@3.14"].opt_bin/"python3.14"
    system bin/"pycpp", "init", "--no-ide", "--python", python
    assert_equal "4.0", shell_output("#{python} -c 'import cpp; print(cpp.lerp(2,6))'").strip
    (testpath/"cpp/api_inline.hpp").write "inline double gain(double x, double g=0.5) { return x*g; }"
    system python, "-c", <<~PYTHON
      import cpp, inspect
      assert inspect.isbuiltin(cpp.lerp) and cpp.lerp(b=6, a=2) == 4.0
      assert cpp.gain(8) == 4.0 and cpp.gain(g=0.25, x=8) == 2.0
      assert str(inspect.signature(cpp.gain)) == "(x, g=0.5)"
    PYTHON
    (testpath/"cpp/custom.cpp").write "int custom() {return 7;}"
    system bin/"pycpp", "clear"
    assert_path_exists testpath/"cpp/custom.cpp"
    refute_path_exists testpath/"cpp/tools"
    system bin/"pycpp", "init", "example", "first", "--no-ide", "--python", python
    assert_match "IndentWidth: 4", (testpath/"first/example/.clang-format").read
    (testpath/"first/example/item.hpp").write "struct Item { int key; int value; };"
    (testpath/"first/example/node.hpp").write <<~CPP
      #include "item.hpp"
      #include <map>
      #include <utility>
      #include <vector>
      using Positions = std::map<std::pair<int, int>, std::vector<int>>;
      class Node {
          int id = 42;
      public:
          Node() = default;
          explicit Node(int key) : id(key) {}
          int value() { return id; }
          std::map<std::pair<int, int>, int> counts() { return {{{id, id}, 1}}; }
          Positions echo(const Positions& data) { return data; }
      };
      class Pool {
          Item first{7, 42};
          Node stored{5};
      public:
          Node* member(bool enabled) { return enabled ? &stored : nullptr; }
          [[clang::annotate("pycpp:lookup")]]
          Item* item(int key) { return key == first.key ? &first : nullptr; }
          Item* at(int pos) { return pos == 0 ? &first : nullptr; }
          int read(Item* item) { return item->value; }
      };
    CPP
    File.write(testpath/"first/example/pycpp-bridge.hpp", '#include "node.hpp"')
    system bin/"pycpp", "move", "first/example", "second", "--no-ide"
    assert_match "second/example", shell_output("#{bin}/pycpp ls")
    refute_path_exists testpath/"first/example"
    system python, "-c", <<~PYTHON
      from second import example
      assert example.Node().value() == 42
      assert example.Node(3).counts() == {(3, 3): 1}
      pool = example.Pool()
      item = pool.at(0)
      assert isinstance(item, example.PoolItemRef) and item.key == 7
      assert pool.read(item) == pool.read(pool.item(7)) == 42
      view = pool.member(True)
      assert pool.member(False) is None
      del pool, item
      assert isinstance(view, example.Node) and view.value() == 5
      positions = {(1, 2): [0, 2], (2, 1): [1]}
      assert view.echo(positions) == positions
    PYTHON
    assert_path_exists testpath/"second/example/_pycpp/__init__.pyi"
    system bin/"pycpp", "clear", "second/example"
    assert_path_exists testpath/"second/example/node.hpp"
    assert_path_exists testpath/"second/example/pycpp-bridge.hpp"
    refute_path_exists testpath/"second/example/_pycpp"
    refute_path_exists testpath/"second/example/.clang-format"
    assert_path_exists testpath/"cpp/custom.cpp"
  end
end
