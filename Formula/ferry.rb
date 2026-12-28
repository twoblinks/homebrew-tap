# Written by twoblinks' release job for each version: changes here are lost.
class Ferry < Formula
  desc "Shared folders between your devices and with other people, peer to peer"
  homepage "https://dl.two-blinks.net/ferry/"
  version "0.2.4"
  # PolyForm Internal Use 1.0.0 or PolyForm Strict 1.0.0, which SPDX does not list.
  license :cannot_represent

  on_macos do
    url "https://github.com/twoblinks/pkgs/releases/download/ferry-0.2.4/Ferry-0.2.4.tar.gz"
    sha256 "7e222e59852ae4fa677093260c2a3c753996e81e98ad611d2e94aa8c1717d9a8"

    depends_on arch: :arm64
    depends_on macos: :sonoma
  end

  on_linux do
    url "https://github.com/twoblinks/pkgs/releases/download/ferry-0.2.4/ferry-0.2.4-x86_64-linux.tar.gz"
    sha256 "65c4ec4fd50aa9e3a938fe0eec9b4eac30904466d99b04bb16cb6e507f0a8800"

    depends_on arch: :x86_64
  end

  # The files stay as they were signed.
  preserve_rpath

  def install
    if OS.mac?
      # Homebrew has entered the archive's one directory, the app.
      app = prefix/"Ferry.app"
      app.install "Contents"
      bin.write_exec_script app/"Contents/MacOS/ferry"
    else
      # The libraries in lib/ are for this program alone: Homebrew must not
      # link them beside its own.
      share.install Dir["share/{applications,icons}"]
      prefix.install "LICENSE.txt", "licenses.txt"
      libexec.install Dir["*"]
      bin.install_symlink libexec/"bin/ferry"
      Dir[share/"applications/*.desktop"].each do |entry|
        inreplace entry, /^Exec=ferry\b/, "Exec=#{opt_bin}/ferry"
      end
    end
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      To have Ferry among your apps:
        mkdir -p ~/Applications && ln -s "$(brew --prefix)/opt/ferry/Ferry.app" ~/Applications/
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ferry --version")
  end
end
