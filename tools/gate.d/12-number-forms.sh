step "Number forms: f64, f32, uncertain, ratio and integer"
python3 -I tools/gen_number_forms.py --check --complete
python3 -I tools/gen_capi_number_forms.py --check
python3 -I tools/gen_python_number_forms.py --check
cargo build --offline --locked $J --release --manifest-path capi/Cargo.toml
mkdir -p target/capi
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/tests/number_forms.c target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm -o target/capi/number-forms
target/capi/number-forms
python3 -I tools/gen_wasm_number_forms.py --check
