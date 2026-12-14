class TotalMemory < Formula
  include Language::Python::Virtualenv

  desc "Persistent memory MCP server for Claude Code, Codex CLI and any MCP client"
  homepage "https://totalmemory.dev"
  # Release process fills these 3 lines from https://pypi.org/pypi/total-agent-memory/15.0.2/json
  # (urls[] entry with packagetype "sdist"); the sha256 below is a placeholder until then.
  url "https://files.pythonhosted.org/packages/source/t/total-agent-memory/total_agent_memory-15.0.2.tar.gz"
  version "15.0.2"
  sha256 "1aba8c47edc2e1a1ad245596156b9477173dc7ae2fa8f1988ddebc2f265f1f4b"
  license "MIT"

  depends_on "cmake" => :build      # onnxruntime build on some platforms
  depends_on "rust" => :build       # tokenizers / cryptography wheels on ARM
  depends_on "python@3.12"
  # ingest_codebase OCR (images, scanned PDF pages) runs the tesseract binary;
  # tesseract-lang provides the default rus and ukr data next to eng.
  depends_on "tesseract"
  depends_on "tesseract-lang"

  # Wheels vendor dylibs (PyAV, pdfium, ...) whose install names are absolute
  # placeholders such as /DLC/av/.dylibs/x.dylib. Homebrew relocation rewrites
  # them to the keg path, which does not fit in the Mach-O header and aborts
  # with HeaderPadError. install does a generic @rpath normalisation first and
  # preserve_rpath tells Homebrew to leave those IDs alone.
  preserve_rpath

  def install
    python = formula_opt_bin("python@3.12")/"python3.12"
    system python, "-m", "venv", libexec
    system libexec/"bin/pip", "install", "--quiet", "--upgrade", "pip"
    # No `postgres` extra: psycopg_binary vendors dylibs (libk5crypto) that make
    # Homebrew relocation fail with HeaderPadError, and only the PostgreSQL team
    # backend of `tam-team` needs it. Personal install and SQLite team backend do not.
    system libexec/"bin/pip", "install", "--quiet", "#{buildpath}[media,ocr]"

    # Mach-O only: Linux wheels are ELF and otool/install_name_tool/codesign do not exist there.
    normalize_vendored_dylib_ids if OS.mac?

    bin.install_symlink libexec/"bin/total-agent-memory"
    bin.install_symlink libexec/"bin/lookup-memory"
    bin.install_symlink libexec/"bin/ctm-lookup"
    bin.install_symlink libexec/"bin/total-agent-memory" => "tam"
    bin.install_symlink libexec/"bin/lookup-memory" => "tam-lookup"
    bin.install_symlink libexec/"bin/tam-team"
    bin.install_symlink libexec/"bin/tam-remote"
    bin.install_symlink libexec/"bin/tam-aml"
    bin.install_symlink libexec/"bin/tam-prepare-vector-index"
    bin.install_symlink libexec/"bin/total-agent-memory" => "claude-total-memory"
  end

  # Rewrite every non-@ install name in the venv's Mach-O libraries to
  # @rpath/<basename> (always shorter, so it fits) and re-sign ad hoc, because
  # install_name_tool invalidates the signature and arm64 kills unsigned code.
  def normalize_vendored_dylib_ids
    Dir.glob(libexec/"**/*.{dylib,so}", File::FNM_DOTMATCH).each do |file|
      next if File.symlink?(file) || file.include?(".dSYM/")

      id = Utils.safe_popen_read("otool", "-D", file).lines[1]&.strip
      next if id.nil? || id.empty? || id.start_with?("@")

      system "install_name_tool", "-id", "@rpath/#{File.basename(file)}", file
      system "codesign", "--force", "--sign", "-", file
    end
  end

  service do
    run [opt_bin/"total-agent-memory"]
    environment_variables MEMORY_MODE: "fast"
    keep_alive true
    log_path var/"log/total-memory.log"
    error_log_path var/"log/total-memory.err"
  end

  def caveats
    <<~EOS
      Memory state lives in ~/.tam/ (override via TAM_MEMORY_DIR).
      Legacy ~/.claude-memory/ from v11.x installs is migrated automatically
      on first run, with a symlink kept for backward-compat.

      Wire your IDE (one command per editor):
        npx -y total-agent-memory connect claude-code
        npx -y total-agent-memory connect cursor
        npx -y total-agent-memory connect codex

      PostgreSQL team backend (tam-team --backend postgres) is not bundled;
      install it with: #{opt_libexec}/bin/pip install "total-agent-memory[postgres]"

      Run as a background service:
        brew services start vbcherepanov/tap/total-memory

      Docs: https://totalmemory.dev
    EOS
  end

  test do
    ENV["TAM_MEMORY_DIR"] = (testpath/"tam").to_s
    ENV["MEMORY_MODE"] = "fast"
    request = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18",' \
              '"capabilities":{},"clientInfo":{"name":"brew-test","version":"1"}}}'
    %w[total-agent-memory tam].each do |cmd|
      output = pipe_output("#{bin}/#{cmd} 2>/dev/null", "#{request}\n")
      assert_match '"name":"total-agent-memory"', output
      assert_match "\"version\":\"#{version}\"", output
    end
  end
end
