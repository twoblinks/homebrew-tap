# Written by twoblinks' release job for each version: changes here are lost.
class Ferry < Formula
  desc "Messages and shared folders between your own devices, peer to peer"
  homepage "https://dl.two-blinks.net/ferry/"
  version "0.2.1"
  # PolyForm Internal Use 1.0.0 or PolyForm Strict 1.0.0, which SPDX does not list.
  license :cannot_represent

  on_macos do
    url "https://github.com/twoblinks/pkgs/releases/download/ferry-0.2.1/Ferry-0.2.1.tar.gz"
    sha256 "d39889c4c8a66bb7115f21f36f54f07203a2a4d698b52f2648416e82573fc743"

    depends_on arch: :arm64
    depends_on macos: :sonoma
  end

  on_linux do
    url "https://github.com/twoblinks/pkgs/releases/download/ferry-0.2.1/ferry-0.2.1-x86_64-linux.tar.gz"
    sha256 "29ac207529fda3ee09a3c225f6144c974b5fb255255e9fbf412960e63eead4ff"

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
