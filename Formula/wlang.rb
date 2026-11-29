class Wlang < Formula
  desc "Compiler for W, an indentation-based language that compiles to C"
  homepage "https://github.com/moneyrudh/w-lang"
  url "https://github.com/moneyrudh/w-lang/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "9b06a80330c3a1e92e8aaaba0a5c1fa9eb7d95a1df319eefb28a60fffb9156a8"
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
  end
end
