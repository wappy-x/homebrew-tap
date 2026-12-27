class Vade < Formula
  desc "Exact pure-Rust LLM inference engine (macOS Apple Silicon controller CLI)"
  homepage "https://vade.lol/"
  url "https://dl.vade.lol/vade/main/vade-2.3.0-da02e38-macos-arm64.tar.gz"
  version "2.3.0"
  sha256 "dff1531a84f817cc726b511b9c53e15caa425d4cb306a67b47691046bf5091f1"
  license :cannot_represent

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    programs = %w[vade vade-harness vade-gateway]
    metadata = %w[controller-bundle.conf README-BUNDLE THIRD-PARTY-NOTICES.txt MANIFEST]

    programs.each do |name|
      odie "Missing expected executable in bundle: #{name}" unless File.executable?(name)
    end
    metadata.each do |name|
      odie "Missing expected release file in bundle: #{name}" unless File.file?(name)
    end

    libexec.install(*programs, *metadata)
    programs.each { |name| bin.install_symlink libexec/name }
    doc.install_symlink libexec/"README-BUNDLE",
                        libexec/"THIRD-PARTY-NOTICES.txt",
                        libexec/"MANIFEST"
  end

  def caveats
    <<~'EOS'
      This formula installs the Vade 2.3.0 macOS Apple Silicon remote controller
      bundle (vade, vade-harness, and vade-gateway) for macOS 14.0 (Sonoma) or
      newer. Local Apple Silicon Metal GPU serving is not included in Vade 2.3.

      On each Linux server, follow the verified installer steps at
      https://vade.lol/docs/#quickstart-steps
      Compare the installer SHA-256 with the release notes before running it.
      In each shell on the Linux host, run
        export PATH="${VADE_HOME:-$HOME/.vade}/bin:$PATH"
        vade --version

      The installer may suggest Inkling 2 Mini. Run only the download command
      for the model you chose.

      Homebrew installs the controller only (no separate vade setup needed for
      preinstalled Sparks). For DeepSeek-V4.1-Flash, allow about 510 GB per
      Spark and run on each one:
        vade pull deepseek

      On the Mac, replace these aliases with your passwordless SSH names in
      cable order and launch the cluster and detached tunnel (127.0.0.1:18080):
        vade cable --hosts spark-a,spark-b,spark-c,spark-d &&
        vade up deepseek --sparks spark-a,spark-b,spark-c,spark-d

      Try one direct reply on the Mac, and stop the cluster with vade down:
        vade chat --direct --thinking off --prompt "Say hello."

      For a single Linux PC, the installer selects the same build for an RTX
      5090 and an RTX PRO 6000 Blackwell. The test shown in the release notes
      used an RTX 5090. To try one short text request, start the server on
      the PC, keep the terminal open and follow the RTX steps in the docs.
        vade pull inkling && vade up inkling --context 4096

      Docs: https://vade.lol/docs/
      Changelog: https://vade.lol/changelog/
    EOS
  end

  test do
    manifest = (libexec/"MANIFEST").read
    revision = manifest[/^sha=([0-9a-f]{40})$/, 1]
    refute_nil revision
    assert_includes manifest, "format=vade-release-v1"
    assert_includes manifest, "version=#{version}"
    assert_includes manifest, "target=macos-controller"

    file_entries = manifest.lines.grep(/\Afile=/)
    assert_equal 6, file_entries.length
    file_entries.each do |line|
      expected, rel = line.delete_prefix("file=").strip.split("  ", 2)
      assert_equal expected, (libexec/rel).sha256
    end

    assert_equal "vade #{version} (#{revision[0, 7]})",
                 shell_output("#{bin}/vade --version").strip

    version_json = JSON.parse(shell_output("#{bin}/vade version --json"))
    assert_equal "vade.version.v1", version_json["schema"]
    assert_equal version.to_s, version_json["version"]
    assert_equal revision, version_json["sha"]
    assert_equal false, version_json["modified"]

    assert_match "Usage: vade <COMMAND> [OPTIONS]", shell_output("#{bin}/vade --help")
    %w[setup doctor install].each do |cmd|
      assert_match "vade #{cmd}", shell_output("#{bin}/vade #{cmd} --help")
    end
    assert_match "Unknown command", shell_output("#{bin}/vade invalid-command 2>&1", 1)

    assert_match(/\Avade-harness /, shell_output("#{bin}/vade-harness --version"))
    assert_match "Usage: vade-harness setup", shell_output("#{bin}/vade-harness setup --help")
    assert_match "Usage: vade-gateway replay", shell_output("#{bin}/vade-gateway replay --help")

    plan = JSON.parse(shell_output(
      "#{bin}/vade up --sparks spark-a,spark-b --model-dir org/tiny --dry-run --json",
    ))
    assert_equal "vade.engine-v2.cluster-plan.v1", plan["schema"]
    assert_equal true, plan["dry_run"]
    assert_equal 2, plan["servers"].length
    assert_equal ["vade-v2-serve"], plan["servers"].map { |server| server["program"] }.uniq

    assert_path_exists doc/"README-BUNDLE"
    assert_path_exists doc/"THIRD-PARTY-NOTICES.txt"
    assert_path_exists doc/"MANIFEST"
    assert_path_exists libexec/"controller-bundle.conf"
    assert_includes (libexec/"controller-bundle.conf").read, "format=vade-controller-bundle-v1"
  end
end
