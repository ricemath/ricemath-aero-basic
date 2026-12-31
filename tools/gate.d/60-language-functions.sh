step "Languages: each language has each function of the C header, and the library has the names of the header"
python3 -I tools/check_language_functions.py --self-test
python3 -I tools/check_language_functions.py
cargo build --offline --locked --release --manifest-path capi/Cargo.toml
python3 -I tools/check_language_functions.py --exports target/release/libricemath_aero_basic_capi.so
