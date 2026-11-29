class Wlang < Formula
  desc "Compiler for W, an indentation-based language that compiles to C"
  homepage "https://github.com/moneyrudh/w-lang"
  url "https://github.com/moneyrudh/w-lang/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "e02ecf9476c14c42743bbebfbd8497e70516dd56ea4977d10ab80ff66b4d7763"
  license "MIT"
  head "https://github.com/moneyrudh/w-lang.git", branch: "develop"

  depends_on "pkgconf"      # wlang asks it how to link libraries (ext lib)
  depends_on "raylib"       # for games: `use raylib`

  uses_from_macos "flex" => :build

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    (testpath/"hello.w").write <<~W
      fun w(): num
          log("hello from w")
          ret 7
    W
    assert_equal "hello from w\n", shell_output("#{bin}/wlang run hello.w", 7)
    assert_match version.to_s, shell_output("#{bin}/wlang --version")

    # the standard library is installed next to the binary
    (testpath/"game.w").write <<~W
      use raylib

      fun w()
          raylib.close()
    W
    system bin/"wlang", "check", "game.w"

    # the language server answers an editor's first message
    request = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
    reply = pipe_output("#{bin}/wlang lsp", "Content-Length: #{request.bytesize}\r\n\r\n#{request}")
    assert_match "hoverProvider", reply
  end
end
