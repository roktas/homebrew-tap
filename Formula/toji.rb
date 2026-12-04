# frozen_string_literal: true

# Native tools for editable PDF files.
class Toji < Formula
  desc "Compose PDF pages and edit declared styles"
  homepage "https://github.com/roktas/toji"
  url "https://github.com/roktas/toji/archive/a8cba69b930840f20c785eeb104cdc83980abda2.tar.gz"
  version "1.0.0"
  sha256 "30a90b2a28350a29e144dab98aa36f0bf3a39e8c83f2a4a99aeeb85b6d029af5"
  license "GPL-3.0-only"

  bottle do
    root_url "https://github.com/roktas/homebrew-tap/releases/download/toji-1.0.0"
    rebuild 1
    sha256 cellar: :any, arm64_tahoe:  "065ce2563924318336630eeacfc2d741d8f837f05d3f612fe4fef95ec9228771"
    sha256 cellar: :any, x86_64_linux: "94dfa0b45e988e20fcfa7648e3cb8e776f42db11199d70291d5da90ad6b850c6"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "cairo"
  depends_on "fontconfig"
  depends_on "gdk-pixbuf"
  depends_on "gettext"
  depends_on "glib"
  depends_on "harfbuzz"
  depends_on "librsvg"
  depends_on "libxml2"
  depends_on "pango"
  depends_on "qpdf"
  depends_on "zlib-ng-compat"

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args,
           "-DTOJI_LINT=OFF", "-DBUILD_TESTING=OFF"
    system "cmake", "--build", "build", "--target", "toji"
    bin.install "build/toji"
  end

  test do
    assert_equal version.to_s, JSON.parse(shell_output("#{bin}/toji --version"))["version"]
    (testpath/"source.svg").write <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="100" height="100">
        <g id="Ink" fill="none" stroke="black"><rect x="20" y="20" width="40" height="40"/></g>
      </svg>
    SVG
    (testpath/"style.json").write JSON.generate(
      targets:    { ink: { selectors: ["#Ink"] } },
      parameters: {
        display: {
          schema:  { type: "string", enum: ["inline", "none"] },
          binding: { targets: ["ink"], property: "display" },
        },
      },
    )
    system bin/"toji", "imprint", "source.svg", "--declaration", "style.json", "--output", "prepared.pdf"
    assert_equal({ "valid" => true, "version" => 1 }, JSON.parse(shell_output("#{bin}/toji verify prepared.pdf")))
  end
end
