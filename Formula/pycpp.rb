class Pycpp < Formula
  desc "Build importable C++ packages for Python and wire up PyCharm on macOS"
  homepage "https://github.com/opus-arc/pycpp"
  url "https://github.com/opus-arc/pycpp/archive/refs/tags/v1.2.0.tar.gz"
  version "1.2.0"
  sha256 "31ad75e5555c3e39661f5c76e8e68df0515a957998bb6243f6938478e08f580c"

  depends_on arch: :arm64
  depends_on "cmake"
  depends_on :macos
  depends_on "ninja"
  depends_on "python@3.14"

  resource "black" do
    url "https://files.pythonhosted.org/packages/20/47/de6871305f4636f4be813066347f3f3413a66060d821086f67a5f9c0d5e2/black-26.12.0-py3-none-any.whl", using: :nounzip
    sha256 "d32b0d93fc87c254d8e6697eb17d1704ccd15447694f1391b2c27795de7c6192"
  end

  resource "clang" do
    url "https://files.pythonhosted.org/packages/50/a4/608c542925949b300a295baa422b568f835044c5e3ad20820676b840228a/clang-21.1.7-py3-none-any.whl", using: :nounzip
    sha256 "23ee8f7b62af648009aee5139516b2a2a9320680dbce6e42a53e48bd5e8983ea"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/31/7d/164b7ffc8624fe9efb4221bf9af485d5c1e41b9ae118045d2b6dc5457d8b/click-8.5.1-py3-none-any.whl", using: :nounzip
    sha256 "8bb5376d2006950386f8c6427613334a2acadc5f559cb80e638d00b4df957e37"
  end

  resource "fire" do
    url "https://files.pythonhosted.org/packages/e5/4c/93d0f85318da65923e4b91c1c2ff03d8a458cbefebe3bc612a6693c7906d/fire-0.7.1-py3-none-any.whl", using: :nounzip
    sha256 "e43fd8a5033a9001e7e2973bab96070694b9f12f2e0ecf96d4683971b5ab1882"
  end

  resource "litgen" do
    url "https://files.pythonhosted.org/packages/10/8b/8165bb05643b295b8a32ba9ba8c1a9aa4dac2db299a39764dc858de1cd25/litgen-0.24.0-py3-none-any.whl", using: :nounzip
    sha256 "5a016fbb7938e0e611d018a5f6d5489fa7ae88b30b605b3a8730df198abe14b3"
  end

  resource "lsp4ij" do
    url "https://downloads.marketplace.jetbrains.com/files/23257/1230495/lsp4ij-0.30.2.zip", using: :nounzip
    sha256 "3adbf7f866f07721275bf7fb5722ce0b91213248f3a9a82c4530acb16994796f"
  end

  resource "munch" do
    url "https://files.pythonhosted.org/packages/56/b3/7c69b37f03260a061883bec0e7b05be7117c1b1c85f5212c72c8c2bc3c8c/munch-4.0.0-py2.py3-none-any.whl", using: :nounzip
    sha256 "71033c45db9fb677a0b7eb517a4ce70ae09258490e419b0e7f00d1e386ecb1b4"
  end

  resource "mypy-extensions" do
    url "https://files.pythonhosted.org/packages/b5/99/7b1adac7e97ce7bbda34792dc6e9b2f5cc5cffd1875883f78a818b2a2687/mypy_extensions-1.2.0-py3-none-any.whl", using: :nounzip
    sha256 "993e7a20aa5671eb41a7132cf555af30062da99729601601b9a8382b11cae768"
  end

  resource "nanobind" do
    url "https://files.pythonhosted.org/packages/36/c1/6fd56f7a02a478d54a1a3e6000eccd34b446b1c45cbf0d002fe5d2937126/nanobind-3.1.0-py3-none-any.whl", using: :nounzip
    sha256 "96984dbe8154ffb86e653b1b60aaeed6985c710c5e75ad0279eb87943c66292d"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/ba/7b/5504f91c9c2733f693d7759e50ede5d27119d4da7e5836c46d3b5ff81d56/packaging-26.4-py3-none-any.whl", using: :nounzip
    sha256 "81383611a09c1bc0b08b76e0fd5829d7c6824c65b27a6aee339da133f4233ea2"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/f1/d9/7fb5aa316bc299258e68c73ba3bddbc499654a07f151cba08f6153988714/pathspec-1.1.1-py3-none-any.whl", using: :nounzip
    sha256 "a00ce642f577bf7f473932318056212bc4f8bfdf53128c78bbd5af0b9b20b189"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/7f/ce/807b8c140698bef8dcd0d878ac05772db37971ba7c31f735aaba62632987/platformdirs-4.15.1-py3-none-any.whl", using: :nounzip
    sha256 "0240841bd188c9faa801d410c660650f3996f9e88c630ac94a3e7d9649f0b630"
  end

  resource "pybind11" do
    url "https://files.pythonhosted.org/packages/33/fd/8762f7ee3e4e4be6d1d846cffb4916dd9bb02b2f800d3603718a0efe494c/pybind11-3.1.0-py3-none-any.whl", using: :nounzip
    sha256 "b8488090f8acffbcb6b5d6a85571a6827a0a2981ffb75e5a0b27b87c4a6b7dd0"
  end

  resource "pytokens" do
    url "https://files.pythonhosted.org/packages/c6/78/397db326746f0a342855b81216ae1f0a32965deccfd7c830a2dbc66d2483/pytokens-0.4.1-py3-none-any.whl", using: :nounzip
    sha256 "26cef14744a8385f35d0e095dc8b3a7583f6c953c2e3d269c7f82484bf5ad2de"
  end

  resource "srcml-caller" do
    url "https://files.pythonhosted.org/packages/28/d8/000c4b8c7c810644329286f37bdd4d5026787235af9eb1e401223abfb1a4/srcml_caller-0.6.1-cp314-cp314-macosx_11_0_arm64.whl", using: :nounzip
    sha256 "b7ba3d1e827f66e1bbdf2b88a1e4b46ff2aaedc49742ceaeff6c26e250d559b6"
  end

  resource "termcolor" do
    url "https://files.pythonhosted.org/packages/af/8c/27924909b4745a90d931978b76d182b9fb3372e5b88dea6f0221e647ab7b/termcolor-3.4.0-py3-none-any.whl", using: :nounzip
    sha256 "eacb73868bc126e423bce347b91a8bbe437851dd2ac6adaf917bfcb087b44d76"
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
      Run pycpp init [FOLDER] in a trusted project, then pycpp ls to list packages.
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
    (testpath/"cpp/custom.cpp").write "int custom() {return 7;}"
    system bin/"pycpp", "clear"
    assert_path_exists testpath/"cpp/custom.cpp"
    refute_path_exists testpath/"cpp/tools"
    system bin/"pycpp", "init", "first", "--no-ide", "--python", python
    system bin/"pycpp", "move", "first/cpp", "second", "--no-ide"
    assert_match "second/cpp", shell_output("#{bin}/pycpp ls")
    assert_path_exists testpath/"second/cpp/api.hpp"
    refute_path_exists testpath/"first/cpp"
    system bin/"pycpp", "clear", "second/cpp"
    assert_path_exists testpath/"cpp/custom.cpp"
  end
end
