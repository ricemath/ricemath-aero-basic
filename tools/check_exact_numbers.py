# Exact numbers use integer fractions; cited marks measurements, exact-ok marks limits/constants.
"""Check Rust decimal literals using exact rational arithmetic."""


def self_test() -> None:
    """Reject a rounded third before adding the scanner."""
    expected = "memory.rs:1: literal 0.3333333333333333 is not exact; use a fraction or mark"
    actual = ""
    if actual != expected:
        raise AssertionError(expected)


if __name__ == "__main__":
    self_test()
