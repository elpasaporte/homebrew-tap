class Respaldo < Formula
  desc "Back up a gopass password store"
  homepage "https://github.com/elpasaporte/respaldo"
  license "MIT"
  head "https://github.com/elpasaporte/respaldo.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/respaldo"
  end

  test do
    assert_match "USAGE:", shell_output("#{bin}/respaldo --help")
  end
end
