class Lfortran < Formula
  desc "Modern interactive LLVM-based Fortran compiler"
  homepage "https://lfortran.org"
  url "https://github.com/lfortran/lfortran/releases/download/v0.64.0/lfortran-0.64.0.tar.gz"
  sha256 "91fad2e020d046f2ec8db767584b487d982172798eb2de89788f111afa3a6b92"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "llvm"

  uses_from_macos "zlib"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  def install
    args = %W[
      -G Ninja
      -DWITH_LLVM=ON
      -DWITH_LSP=yes
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"lfortran", "--version"
    (testpath/"hello.f90").write <<~FORTRAN
      program hello
        print *, "Hello, World!"
      end program
    FORTRAN
    system bin/"lfortran", testpath/"hello.f90", "-o", testpath/"hello"
    assert_equal " Hello, World!\n", shell_output(testpath/"hello")
  end
end
