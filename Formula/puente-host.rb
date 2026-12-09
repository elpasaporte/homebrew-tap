class PuenteHost < Formula
  desc "Native messaging host that connects the puente extension to gopass"
  homepage "https://github.com/elpasaporte/puente"
  url "https://github.com/elpasaporte/homebrew-tap/archive/refs/tags/puente-host-0.3.0.tar.gz"
  sha256 "f3564ad28e846011c9cdadf6fc409cc59dead9db4e1a423a6ba6eb3952671b8d"
  license "MIT"
  revision 1
  head "https://github.com/elpasaporte/homebrew-tap.git", branch: "main"

  depends_on "gopass"

  # pilar is gopass-jsonapi with the messages puente needs (getIcons). Its
  # release workflow builds it with GoReleaser; the formula takes the archive
  # for this machine.
  on_macos do
    on_arm do
      resource "pilar" do
        url "https://github.com/elpasaporte/pilar/releases/download/v1.17.7-pilar.2/pilar_darwin_arm64.tar.gz"
        version "1.17.7-pilar.2"
        sha256 "6b6b395b42d5b2be6e09deee6950d3ce14f2b13e45451418e08f61f02e72c69a"
      end
    end
    on_intel do
      resource "pilar" do
        url "https://github.com/elpasaporte/pilar/releases/download/v1.17.7-pilar.2/pilar_darwin_amd64.tar.gz"
        version "1.17.7-pilar.2"
        sha256 "8dc07a3278eede8191489f1f1c7f96727f867e1a89f885e1de42ef690ef86339"
      end
    end
  end

  on_linux do
    on_arm do
      resource "pilar" do
        url "https://github.com/elpasaporte/pilar/releases/download/v1.17.7-pilar.2/pilar_linux_arm64.tar.gz"
        version "1.17.7-pilar.2"
        sha256 "bee9d0b5a9ba36f54992053759a4be5b55ca9168cd28270fb57ce7d8d69ac816"
      end
    end
    on_intel do
      resource "pilar" do
        url "https://github.com/elpasaporte/pilar/releases/download/v1.17.7-pilar.2/pilar_linux_amd64.tar.gz"
        version "1.17.7-pilar.2"
        sha256 "05239d16326f7e87fd99fb5b09bc05174730e2d6ad64d3ed6308640dfc366e5a"
      end
    end
  end

  def install
    resource("pilar").stage { libexec.install "pilar" }

    libexec.install "puente-host/puente-host" => "puente-host"
    inreplace libexec/"puente-host" do |s|
      s.gsub! "@HOMEBREW_PREFIX@", HOMEBREW_PREFIX
      s.gsub! "@PILAR@", opt_libexec/"pilar"
    end

    bin.install "puente-host/puente-setup" => "puente-setup"
    inreplace bin/"puente-setup", "@HOST@", opt_libexec/"puente-host"
  end

  def caveats
    <<~EOS
      Homebrew cannot write to your home folder, so no browser knows the host yet.
      Write its manifest for each browser that has a profile (Chrome, Chrome Beta,
      Chromium, Brave, Edge and Firefox) with:
        puente-setup install
      This replaces a manifest that `gopass-jsonapi configure` wrote before.
      Remove the manifests with:
        puente-setup remove
    EOS
  end

  test do
    manifests = if OS.mac?
      testpath/"Library/Application Support/Google/Chrome/NativeMessagingHosts"
    else
      testpath/".config/google-chrome/NativeMessagingHosts"
    end

    system bin/"puente-setup", "install", "chrome"
    manifest = JSON.parse((manifests/"com.justwatch.gopass.json").read)
    assert_equal "com.justwatch.gopass", manifest["name"]
    assert_equal (opt_libexec/"puente-host").to_s, manifest["path"]
    assert_includes manifest["allowed_origins"], "chrome-extension://kkhfnlkhiapbiehimabddjbimfaijdhk/"
    assert_match "exec \"#{opt_libexec}/pilar\" listen", (libexec/"puente-host").read
    assert_match "1.17.7", shell_output("#{libexec}/pilar --version")

    system bin/"puente-setup", "remove", "chrome"
    refute_path_exists manifests/"com.justwatch.gopass.json"

    firefox = JSON.parse(shell_output("#{bin}/puente-setup print firefox"))
    assert_includes firefox["allowed_extensions"], "puente@elpasaporte.github.io"
  end
end
