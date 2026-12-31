step "Assistant: descriptions of each function, true examples, word search of the questions"
cargo build --offline --locked --release --manifest-path capi/Cargo.toml
RICEMATH_AERO_BASIC_LIB="$PWD/target/release/libricemath_aero_basic_capi.so" PYTHONPATH=python PYTHONDONTWRITEBYTECODE=1 \
  python3 tools/check_assistant.py pyrmathaerobasic --self-test
RICEMATH_AERO_BASIC_LIB="$PWD/target/release/libricemath_aero_basic_capi.so" PYTHONPATH=python PYTHONDONTWRITEBYTECODE=1 \
  python3 tools/check_assistant.py pyrmathaerobasic
