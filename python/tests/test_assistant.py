# Copyright (c) 2026 Kevin J. Rice
"""The package has assistant.json, equal to docs/assistant/functions.json, with real functions."""

import importlib.resources
import json

import pyrmathaerobasic as aero
from support import ROOT


def _packaged() -> bytes:
    """Return the bytes of assistant.json in the installed package."""
    return importlib.resources.files("pyrmathaerobasic").joinpath("assistant.json").read_bytes()


def test_package_file_equals_the_document() -> None:
    """The copy in the package is the document of docs/assistant."""
    assert _packaged() == (ROOT / "docs" / "assistant" / "functions.json").read_bytes()


def test_each_entry_names_a_function_of_the_package() -> None:
    """Each entry names a callable of the package."""
    data = json.loads(_packaged())
    assert data["library"] == "pyrmathaerobasic"
    assert all(callable(getattr(aero, entry["function"])) for entry in data["functions"])
