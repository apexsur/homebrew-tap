class Urutau < Formula
  desc "Tiling window manager and notch bar that needs no change to SIP"
  homepage "https://github.com/apexsur/urutau"
  url "https://github.com/apexsur/urutau/archive/refs/tags/v26.12.2.tar.gz"
  sha256 "8851fa723f8ac01f3cd3a3ebf14c80fd8dba375a59c6f0cc80a4c2355398e0fc"
  license "AGPL-3.0-or-later"
  version_scheme 1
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
