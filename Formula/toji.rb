# frozen_string_literal: true

# Native tools for editable PDF files.
class Toji < Formula
  desc "Compose PDF pages and edit declared styles"
  homepage "https://github.com/roktas/toji"
  url "https://github.com/roktas/toji/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "7bacc64ba060676fe1892302c14fb8eb6f8e2f6b55ef456559ef40f0216c33cb"
  license "GPL-3.0-only"

  bottle do
    root_url "https://github.com/roktas/homebrew-tap/releases/download/toji-1.0.0"
    sha256 cellar: :any, arm64_tahoe:  "dbd218adaf703608dc9d7ca0f6baafb2fc7f3256c64ed27c235e10c0b83b0070"
    sha256 cellar: :any, x86_64_linux: "a7c328b0908bba0f6d2bcd7d254ef9f41fe3a2b74402aab9115ae8f34b4ab7ad"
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
