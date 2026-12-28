class Urutau < Formula
  desc "Tiling window manager and notch bar that needs no change to SIP"
  homepage "https://github.com/apexsur/urutau"
  url "https://github.com/apexsur/urutau/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "d49beac898a32a75ea6be9e5966e0fb6d486ae2a4de533eaec397d01fc1d5c39"
  license "AGPL-3.0-or-later"
  head "https://github.com/apexsur/urutau.git", branch: "main"

  depends_on "rust" => :build
  depends_on macos: :sonoma

  def install
    system "cargo", "install", *std_cargo_args
    pkgshare.install "examples"
    pkgshare.install "config/urutau.toml"
  end

  def caveats
    <<~EOS
      Quit yabai, skhd and SketchyBar before you start Urutau.
      macOS asks for Accessibility the first time, and again after each upgrade.

      There are example settings in:
        #{opt_pkgshare}/examples
    EOS
  end

  service do
    run opt_bin/"urutau"
    keep_alive crashed: true
    process_type :interactive
    environment_variables PATH: std_service_path_env
    log_path var/"log/urutau.log"
    error_log_path var/"log/urutau.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/urutau --version")
    assert_match "The settings are fine", shell_output("#{bin}/urutau check-config")
    (testpath/"bad.toml").write "[windows]\ngap = -1\n"
    assert_match "gap", shell_output("#{bin}/urutau --config #{testpath}/bad.toml check-config 2>&1", 1)
  end
end
