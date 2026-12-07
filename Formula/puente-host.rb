class PuenteHost < Formula
  desc "Native messaging host that connects the puente extension to gopass"
  homepage "https://github.com/elpasaporte/puente"
  url "https://github.com/elpasaporte/homebrew-tap/archive/refs/tags/puente-host-0.2.0.tar.gz"
  sha256 "742c13c58bdd4e259eca5d6f2d6c7a825678b83c3d5fce6d02a5345dffaf2945"
  license "MIT"
  head "https://github.com/elpasaporte/homebrew-tap.git", branch: "main"

  depends_on "gopass-jsonapi"

  def install
    libexec.install "puente-host/puente-host" => "puente-host"
    inreplace libexec/"puente-host" do |s|
      s.gsub! "@HOMEBREW_PREFIX@", HOMEBREW_PREFIX
      s.gsub! "@GOPASS_JSONAPI@", formula_opt_bin("gopass-jsonapi")/"gopass-jsonapi"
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
    assert_match "exec \"#{formula_opt_bin("gopass-jsonapi")}/gopass-jsonapi\" listen",
                 (libexec/"puente-host").read

    system bin/"puente-setup", "remove", "chrome"
    refute_path_exists manifests/"com.justwatch.gopass.json"

    firefox = JSON.parse(shell_output("#{bin}/puente-setup print firefox"))
    assert_includes firefox["allowed_extensions"], "puente@elpasaporte.github.io"
  end
end
