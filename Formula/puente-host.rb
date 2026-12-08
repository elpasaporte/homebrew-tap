class PuenteHost < Formula
  desc "Native messaging host that connects the puente extension to gopass"
  homepage "https://github.com/elpasaporte/puente"
  url "https://github.com/elpasaporte/homebrew-tap/archive/refs/tags/puente-host-0.3.0.tar.gz"
  sha256 "f3564ad28e846011c9cdadf6fc409cc59dead9db4e1a423a6ba6eb3952671b8d"
  license "MIT"
  head "https://github.com/elpasaporte/homebrew-tap.git", branch: "main"

  depends_on "go" => :build
  depends_on "gopass"

  # pilar is gopass-jsonapi with the messages puente needs (getIcons).
  resource "pilar" do
    url "https://github.com/elpasaporte/pilar/archive/refs/tags/v1.17.7-pilar.1.tar.gz"
    version "1.17.7-pilar.1"
    sha256 "4a4c4ee1fce7b680a262de2db4e739f76903e37bab5684755167bc0911553999"
  end

  def install
    resource("pilar").stage do |r|
      system "go", "build", *std_go_args(output: libexec/"pilar", ldflags: "-X main.version=#{r.version}")
    end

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
      Chromium, Brave and Firefox) with:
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
