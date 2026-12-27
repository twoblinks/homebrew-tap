# Written by twoblinks' release job for each version: changes here are lost.
class Ferry < Formula
  desc "Shared folders between your devices and with other people, peer to peer"
  homepage "https://dl.two-blinks.net/ferry/"
  version "0.2.3"
  # PolyForm Internal Use 1.0.0 or PolyForm Strict 1.0.0, which SPDX does not list.
  license :cannot_represent

  on_macos do
    url "https://github.com/twoblinks/pkgs/releases/download/ferry-0.2.3/Ferry-0.2.3.tar.gz"
    sha256 "638aec4f2b6d7b393cc20a4b2f9ecc6ad88f62f79cffb3ae299df6b7bdcc5dfe"

    depends_on arch: :arm64
    depends_on macos: :sonoma
  end

  on_linux do
    url "https://github.com/twoblinks/pkgs/releases/download/ferry-0.2.3/ferry-0.2.3-x86_64-linux.tar.gz"
    sha256 "74c0cd363a7564d202367e0eed944c66ff0010a8ff9a79be56785e4445d2f757"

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
