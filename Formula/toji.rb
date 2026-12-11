# frozen_string_literal: true

# Native tools for editable PDF files.
class Toji < Formula
  desc "Compose PDF pages and edit declared styles"
  homepage "https://github.com/roktas/toji"
  url "https://github.com/roktas/toji/archive/a4d814a328ef7c260dab41be9fb80775d00b086d.tar.gz"
  version "1.0.0"
  sha256 "f148354e22dc20aa40b136f5add2d365b6d0b1c4577064007ef7696f1220486c"
  license "GPL-3.0-only"

  bottle do
    root_url "https://github.com/roktas/homebrew-tap/releases/download/toji-1.0.0"
    rebuild 4
    sha256 cellar: :any, arm64_tahoe:  "53f0614e2619864ab5fd518e657c4208a888ad42d8ad99a58f3e8f5fc355b87c"
    sha256 cellar: :any, x86_64_linux: "e70a5cfa52c5560d531bdcd02ead04e7b1ba0503b7ca751728adb21211fd86e7"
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
