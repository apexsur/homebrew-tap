class Quero < Formula
  desc "Simple launcher that can be changed in every way"
  homepage "https://github.com/apexsur/quero"
  url "https://github.com/apexsur/quero/archive/refs/tags/v26.12.0.tar.gz"
  sha256 "88b8a8a19e685239f346e620db60ae34b04aa6c86205c00c1c9453fce0685b94"
  license "AGPL-3.0-or-later"
  head "https://github.com/apexsur/quero.git", branch: "main"

  depends_on "rust" => :build
  depends_on :macos

  def install
    system "cargo", "install", *std_cargo_args
    pkgshare.install "scripts"
    pkgshare.install "config/quero.toml"
  end

  def caveats
    <<~EOS
      Option+Space opens Quero while its service runs. Other launchers such as
      Raycast may use the same shortcut. Change it with `hotkey` in:
        ~/.config/quero/quero.toml

      All settings are in:
        #{opt_pkgshare}/quero.toml
    EOS
  end

  service do
    run [opt_bin/"quero", "--background"]
    keep_alive crashed: true
    process_type :interactive
    environment_variables PATH: std_service_path_env
    log_path var/"log/quero.log"
    error_log_path var/"log/quero.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/quero --version")
    (testpath/"good.toml").write "[window]\nrows = 5\n"
    assert_match "The settings are fine", shell_output("#{bin}/quero --config #{testpath}/good.toml check-config")
    (testpath/"bad.toml").write "[window]\nrows = 0\n"
    assert_match "window.rows", shell_output("#{bin}/quero --config #{testpath}/bad.toml check-config 2>&1", 1)
  end
end
