step "Basics: files, versions, workflows, links, words, package"
python3 -I tools/check_basics.py --self-test
python3 -I tools/check_basics.py
step "Basics: parts list and pkg-config file of the C library"
cargo build --offline --locked --release --manifest-path capi/Cargo.toml
basics_tmp="$(mktemp -d)"
python3 -I tools/make_sbom.py ricemath-aero-basic-capi "$basics_tmp/capi.cdx.json"
grep -q '"bomFormat": "CycloneDX"' "$basics_tmp/capi.cdx.json"
mkdir -p "$basics_tmp/pkg/include" "$basics_tmp/pkg/lib"
cp capi/include/ricemath_aerobasic.h "$basics_tmp/pkg/include/"
cp target/release/libricemath_aero_basic_capi.so "$basics_tmp/pkg/lib/"
python3 -I tools/c_pkg_config.py "$basics_tmp/pkg" ricemath_aero_basic_capi
PKG_CONFIG_PATH="$basics_tmp/pkg/lib/pkgconfig" pkg-config --exists ricemath_aero_basic_capi
# shellcheck disable=SC2046
cc -std=c99 -Wall -Wextra -Werror -pedantic capi/examples/example.c \
    $(PKG_CONFIG_PATH="$basics_tmp/pkg/lib/pkgconfig" pkg-config --cflags --libs ricemath_aero_basic_capi) \
    -Wl,-rpath,"$basics_tmp/pkg/lib" -o "$basics_tmp/example"
"$basics_tmp/example" > /dev/null
