class Pycpp < Formula
  desc "Build importable C++ packages for Python and wire up PyCharm on macOS"
  homepage "https://github.com/opus-arc/pycpp"
  url "https://github.com/opus-arc/pycpp/releases/download/v2.0.1/pycpp-v2.0.1-macos-arm64.zip"
  version "2.0.1"
  sha256 "49c3ac3b3b41f10534d1acae050cee488f48147aa94c7ddb1059ddb0da80c512"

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

  def verify_bundle(app)
    requirement = 'anchor apple generic and identifier "dev.opusarc.pycpp" ' \
                  'and certificate leaf[subject.OU] = "L746W9JTR3" ' \
                  'and certificate leaf[field.1.2.840.113635.100.6.1.13] exists'
    system "/usr/bin/codesign", "--verify", "--strict", "-R=#{requirement}", app
  end

  def install
    verify_bundle buildpath/"PyCpp.app"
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
    libexec.install "PyCpp.app"
    # Keep bytecode out of the sealed resources, including when older projects
    # invoke the generator through libexec/bin/python -I -m pycppkit.generate.
    (libexec/"lib/python3.14/site-packages/pycpp.pth").write <<~PTH
      import sys; sys.dont_write_bytecode = True
      ../../../PyCpp.app/Contents/Resources
    PTH
    (libexec/"bin").install_symlink libexec/"PyCpp.app/Contents/MacOS/pycpp"
    bin.install_symlink libexec/"bin/pycpp"
  end

  def caveats
    <<~EOS
      Run pycpp init NAME [PARENT] and include public headers in pycpp-bridge.hpp.
      Run pycpp ls to list packages. Plain pycpp init keeps the classic cpp starter.
      Use pycpp move SOURCE DESTINATION to relocate one. Update imports yourself.
      Restart PyCharm once after a plugin update. Existing sharing rules are preserved.
      New packages share sources by default. Use init --binary-only to keep sources local.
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
      #include "_pycpp/pycpp.hpp"
      #include <array>
      #include <span>
      #include <tuple>
      #include <map>
      #include <utility>
      #include <vector>
      using std::map;
      using Bins = pycpp::unordered_map<std::tuple<int, int>, std::vector<int>>;
      inline map<int, int> counts(map<int, int> x) { return x; }
      inline Bins bins(Bins x) { return x; }
      inline double weight(std::span<const double, 2> x, float scale) { return (x[0]+x[1])*scale; }
      using Rows = std::vector<std::array<float, 2>>;
      inline Rows rows(Rows x) { return x; }
      using Positions = std::map<std::pair<int, int>, std::vector<int>>;
      inline void scale(std::span<float, 4> x) { x[2] *= 2; }
      [[clang::annotate("pycpp:buffer")]]
      inline std::vector<float> snapshot(std::vector<float> x) { return x; }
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
      from array import array
      assert example.counts({1: 12}) == {1: 12}
      assert example.bins(positions) == positions
      assert example.weight(array("d", [1.25, 0.75]), 0.5) == 1.0
      assert example.rows([[1.25, 2.5]]) == [(1.25, 2.5)]
      values = array("f", [1, 2, 3, 4])
      matrix = memoryview(values).cast("B").cast("f", (2, 2))
      example.scale(matrix)
      assert values[2] == 6
      matrix.release()
      out = example.snapshot(values)
      values.append(5)
      assert isinstance(out, memoryview) and out.shape == (4,) and out.format == "f"
      assert out.tolist() == [1, 2, 6, 4]
    PYTHON
    assert_path_exists testpath/"second/example/_pycpp/__init__.pyi"
    system bin/"pycpp", "clear", "second/example"
    assert_path_exists testpath/"second/example/node.hpp"
    assert_path_exists testpath/"second/example/pycpp-bridge.hpp"
    refute_path_exists testpath/"second/example/_pycpp"
    refute_path_exists testpath/"second/example/.clang-format"
    assert_path_exists testpath/"cpp/custom.cpp"
    verify_bundle libexec/"PyCpp.app"
  end
end
