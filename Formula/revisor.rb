class Revisor < Formula
  desc "Check a gopass password store for problems"
  homepage "https://github.com/elpasaporte/revisor"
  license "MIT"
  head "https://github.com/elpasaporte/revisor.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/revisor"
  end

  test do
    assert_match "USAGE:", shell_output("#{bin}/revisor --help")
  end
end
