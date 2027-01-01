"""Tests of tools/bibliography.py on small sample trees (standard library, under 1 second)."""

import importlib.util
import tempfile
import unittest
from pathlib import Path

SPEC = importlib.util.spec_from_file_location(
    "bibliography", Path(__file__).resolve().parents[2] / "tools" / "bibliography.py"
)
assert SPEC is not None
assert SPEC.loader is not None
bib = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(bib)

SRC = "/// doc\npub fn alpha() {}\n\n/// doc\npub fn beta() {}\n"
WORKS = (
    '[book1]\nkind = "book"\nauthors = ["Smith, A."]\ntitle = "T"\nyear = 1999\nchecked = "no"\n'
)
METHODS = "# Methods\n\n## alpha\n\n**Definition.** alpha is defined.\n\n## beta\n\ntext\n"
FUNCTIONS = (
    '["alpha"]\nkind = "definition"\nmethod = "docs/methods/a.md#alpha"\nrefs = []\n\n'
    '["beta"]\nkind = "published"\nmethod = "docs/methods/a.md#beta"\n'
    'refs = [{ work = "book1", locator = "missing", read = "none", role = "formula" }]\n'
)


class TestSample(unittest.TestCase):
    """A sample tree with one complete and one incomplete function."""

    def setUp(self) -> None:
        """Make the tree and write its generated files."""
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.put("src/a.rs", SRC)
        self.put("docs/bibliography/works.toml", WORKS)
        self.put("docs/bibliography/functions.toml", FUNCTIONS)
        self.put("docs/bibliography/first-gaps.txt", "beta\n")
        self.put("docs/missing-citations.txt", "beta\tnot read\n")
        self.put("docs/methods/a.md", METHODS)
        assert bib.write(self.root) == []

    def tearDown(self) -> None:
        """Remove the tree."""
        self.tmp.cleanup()

    def put(self, rel: str, text: str) -> None:
        """Write one file of the tree."""
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def fails(self, *words: str) -> None:
        """Assert that the check fails with a message that has all the words."""
        errors = "\n".join(bib.check(self.root))
        assert errors, "the check must fail"
        for word in words:
            assert word in errors

    def test_sample_is_green(self) -> None:
        """Given the sample, when checked, then no fault."""
        assert bib.check(self.root) == []
        assert "# References" in (self.root / "src/a.rs").read_text()

    def test_generated_forms_inherit_plain_citations(self) -> None:
        """Given generated forms, when checked, then their plain citations suffice."""
        self.put("src/generated/a.rs", "pub fn alpha_ratio() {}\n")
        assert bib.check(self.root) == []

    def test_handwritten_form_still_needs_entry(self) -> None:
        """Given a handwritten form, when checked, then a missing entry fails."""
        self.put("src/forms.rs", "pub fn alpha_ratio() {}\n")
        self.fails("alpha_ratio", "no entry")

    def test_function_without_entry_fails(self) -> None:
        """Given a new public function with no entry, when checked, then it is named."""
        self.put("src/b.rs", "/// d\npub fn gamma() {}\n")
        self.fails("gamma", "no entry")

    def test_complete_function_in_gap_list_fails(self) -> None:
        """Given a complete function in the gap list, when checked, then it fails."""
        self.put("docs/missing-citations.txt", "beta\tx\nalpha\tx\n")
        self.fails("alpha", "complete function")

    def test_incomplete_function_without_gap_line_fails(self) -> None:
        """Given an incomplete function that is not in the gap list, then it fails."""
        self.put("docs/missing-citations.txt", "")
        self.fails("beta", "not complete")

    def test_gap_name_not_in_first_gaps_fails(self) -> None:
        """Given a gap name that is not in first-gaps.txt, when checked, then it fails."""
        self.put("docs/bibliography/first-gaps.txt", "")
        self.fails("beta", "first-gaps.txt")

    def test_name_not_in_src_fails(self) -> None:
        """Given an entry for a name that src/ lacks, when checked, then it fails."""
        self.put(
            "docs/bibliography/functions.toml",
            FUNCTIONS + '\n["ghost"]\nkind = "same-as"\nof = "alpha"\n',
        )
        self.fails("ghost", "does not exist in src/")

    def test_ref_to_unknown_work_fails(self) -> None:
        """Given a ref to a work that is not registered, when checked, then it fails."""
        self.put("docs/bibliography/functions.toml", FUNCTIONS.replace("book1", "nobody"))
        self.fails("beta", "nobody")

    def test_via_without_source_fails(self) -> None:
        """Given read via with no `via` key, when checked, then it fails."""
        self.put("docs/bibliography/functions.toml", FUNCTIONS.replace('"none"', '"via"'))
        self.fails("beta", "via")

    def test_missing_heading_fails(self) -> None:
        """Given a method heading that is not in the file, when checked, then it fails."""
        self.put("docs/methods/a.md", "# Methods\n\n## alpha\n\n**Definition.** x\n")
        self.fails("beta", "heading")

    def test_direct_ref_without_locator_fails(self) -> None:
        """Given a direct ref with no locator, when checked, then it fails."""
        text = FUNCTIONS.replace(
            'locator = "missing", read = "none"', 'locator = "", read = "direct"'
        )
        self.put("docs/bibliography/functions.toml", text)
        self.fails("beta", "locator")

    def test_edited_written_file_fails(self) -> None:
        """Given a written file that differs from the write, when checked, then it fails."""
        path = self.root / "src/a.rs"
        path.write_text(path.read_text().replace("Complete", "Edited"), encoding="utf-8")
        self.fails("a.rs", "--write")

    def test_made_files_are_written_not_compared(self) -> None:
        """Given an edited works.bib, when checked, then it passes and the file is written again."""
        path = self.root / "docs/bibliography/works.bib"
        good = path.read_text()
        path.write_text(good + "x", encoding="utf-8")
        assert bib.check(self.root) == []
        assert path.read_text() == good

    def test_spec_read_above_register_fails(self) -> None:
        """Given a spec that says direct while the register says none, then it fails."""
        spec = 'module: a\ncitations:\n  - source: "S"\n    work: book1\n    read: direct\n'
        self.put("spec/a.yaml", spec)
        self.fails("a.yaml", "more than the register")


if __name__ == "__main__":
    unittest.main(defaultTest="TestSample")
