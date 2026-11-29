# Homebrew formula template for the Letdown2491 tap (homebrew-tap).
# The release workflow fills the version and sha256 placeholders and uploads
# the generated formula (noscat.rb) as a release asset; copy it into the tap
# repo: https://github.com/Letdown2491/homebrew-tap (Formula/noscat.rb).
class Noscat < Formula
  desc "Like netcat, but over your own device mesh: npub-addressed, end-to-end encrypted, no root, no accounts"
  homepage "https://github.com/Letdown2491/noscat"
  version "0.8.1"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Letdown2491/noscat/releases/download/v#{version}/noscat-v#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "024b86b48abb94394d9958da745e3a6a8c7a317f8201b440f12a61808b343b74"
    else
      url "https://github.com/Letdown2491/noscat/releases/download/v#{version}/noscat-v#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "500aa5fa25949372d011868fa7eb21a08da77d771315fc5e583cd65ad1457d0a"
    end
  end

  # The Linux binaries are static musl builds: no runtime deps on any distro.
  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/Letdown2491/noscat/releases/download/v#{version}/noscat-v#{version}-x86_64-unknown-linux-musl.tar.gz"
      sha256 "72b7f90c024d9d98d2698e1514e6da56dfb018a1b5497a9eae3702aaa6db5734"
    else
      url "https://github.com/Letdown2491/noscat/releases/download/v#{version}/noscat-v#{version}-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b8564474875e4499004d9a033ea5b949914c2aed40760d4c417827b16c046bc3"
    end
  end

  # Linux bottles pour without a C toolchain (the binary is static musl);
  # macOS Homebrew always has CLT, so plain-URL installs are fine there.
  bottle do
    root_url "https://github.com/Letdown2491/noscat/releases/download/v0.8.1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "2c528b38c72b18e829a63c3075ebb8f7a3ad68b33f59c432d5cf950fcaec1072"
    sha256 cellar: :any_skip_relocation, arm64_linux: "50b1976054023197b964637d63af8c627f734f40b493827daa7c9c68de7f340d"
  end

  def install
    bin.install "noscat"
    man1.install "noscat.1"
    bash_completion.install "completions/noscat.bash" => "noscat"
    zsh_completion.install "completions/_noscat"
    fish_completion.install "completions/noscat.fish"
  end

  # `brew services start noscat` runs `noscat up` at login. For options
  # (--reachable, --to), use `noscat service install` instead.
  service do
    run [opt_bin/"noscat", "up"]
    keep_alive successful_exit: false
    log_path var/"log/noscat.log"
    error_log_path var/"log/noscat.log"
  end

  def caveats
    <<~EOS
      Each device keeps its identity and mesh in
      ~/Library/Application Support/noscat (~/.local/share/noscat on Linux).
      To keep this device running in the background with your options:
        noscat --reachable service install
    EOS
  end

  test do
    assert_match(/^npub1/, shell_output("#{bin}/noscat keygen"))
  end
end
