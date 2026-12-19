using BinaryBuilder, Pkg

name = "TZ_HiGHS"

version = v"1.16.1"

sources = [
    GitSource(
        "https://github.com/transition-zero/TZ-HiGHS.git",
        "e4a8bf5bd72303e8f97eed3ba1b6b280bb607333",
    ),
    DirectorySource("./bundled"),
]

platforms = [
    Platform("x86_64", "linux"; libc = "glibc", cxxstring_abi = "cxx11"),
    Platform("aarch64", "linux"; libc = "glibc", cxxstring_abi = "cxx11"),
    Platform("aarch64", "macos"),
    Platform("x86_64", "macos"),
    Platform("x86_64", "windows"; cxxstring_abi = "cxx11"),
]

script = raw"""
cd $WORKSPACE/srcdir/TZ-HiGHS

atomic_patch -p1 ${WORKSPACE}/srcdir/patches/fix-cli11.patch

# Remove system CMake to use the jll version
apk del cmake

rm -rf build
mkdir build

cmake -S . -B build \
    -DCMAKE_INSTALL_PREFIX=${prefix} \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TARGET_TOOLCHAIN} \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -DBUILD_TESTING=OFF \
    -DHIPO=ON \
    -DBUILD_SHARED_EXTRAS_LIB=OFF \
    -DBLA_VENDOR=libblastrampoline

if [[ "${target}" == *-linux-* ]]; then
    make -C build -j ${nproc}
elif [[ "${target}" == *-mingw* ]]; then
    cmake --build build --config Release
else
    cmake --build build --config Release --parallel
fi
cmake --install build

install_license LICENSE.txt
"""

products = [
    LibraryProduct("libhighs", :libhighs),
    ExecutableProduct("highs", :highs),
]

dependencies = [
    Dependency("CompilerSupportLibraries_jll"),
    Dependency("Zlib_jll"),
    Dependency("libblastrampoline_jll"),
    HostBuildDependency(PackageSpec(; name = "CMake_jll")),
]

build_tarballs(
    ARGS,
    name,
    version,
    sources,
    script,
    platforms,
    products,
    dependencies;
    preferred_gcc_version = v"11",
    julia_compat = "1.10",
)
