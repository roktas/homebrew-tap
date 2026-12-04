# frozen_string_literal: true

# Native tools for editable PDF files.
class Toji < Formula
  desc "Compose PDF pages and edit declared styles"
  homepage "https://github.com/roktas/toji"
  url "https://github.com/roktas/toji/archive/0e3c6fbb0a2909084d0ccc4a6eaa22fbe8f192b3.tar.gz"
  version "1.0.0"
  sha256 "bb961fd786c17aa0829782c51ca8d82e9c07db1d9d58007803e6755108db96ab"
  license "GPL-3.0-only"

  bottle do
    root_url "https://github.com/roktas/homebrew-tap/releases/download/toji-1.0.0"
    rebuild 2
    sha256 cellar: :any, arm64_tahoe:  "6f39485386a3a6431aba4b9caa38034e65a09e6712e9d8c784e5ad59d31392d3"
    sha256 cellar: :any, x86_64_linux: "d85bf35d1e5b5ea2f2131070c0cd2bcb148e0b91d92e425e6796df4f63091227"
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
