class Mcat < Formula
  desc "Apple Music recorder with optional MIDI and MusicXML transcription"
  homepage "https://github.com/opus-arc/MusicCat"
  url "https://github.com/opus-arc/MusicCat/releases/download/v0.5.25/mcat-macos-arm64-v0.5.25.tar.gz"
  sha256 "2ab9a2be6e54e9f6ad2e702259559c8ac890a1bc56655893a47ce6a820a3fe1c"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on "ffmpeg"
  depends_on "fileicon"
  depends_on macos: :golden_gate
  depends_on "sox"

  def install
    bin.install "mcat"
    pkgshare.install "web"
    prefix.install "README.md"
    prefix.install "LICENSE"
  end

  def caveats
    <<~EOS
      Configure a CoreAudio virtual input for Apple Music and allow the launching
      app to control Music. Managed playlists also require Accessibility access.
      Keep Loopback open when using a Loopback-provided device.

      To record a playlist as MIDI, install Transkun on PATH and run
        mcat -p "Playlist Name"
      For a full audio archive, run
        mcat -r -p "Playlist Name"
      Check the capture setup with mcat --test and model availability with
      mcat --models. MusicXML transcription also requires midiscribe and its model.

      To browse the MIDI library, use a Python environment with mido and put
      bbpl, ffmpeg and ffprobe on PATH. Start the library server with
        python3 "#{opt_pkgshare}/web/library_server.py" --library "/path/to/Mcat Library"
    EOS
  end

  test do
    assert_path_exists pkgshare/"web/library_server.py"
    assert_match "mcat 0.5.25", shell_output("#{bin}/mcat --version")
  end
end
