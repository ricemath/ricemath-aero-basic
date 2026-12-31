# Copyright (c) 2026 Kevin J. Rice
"""The package has assistant.json, equal to docs/assistant/functions.json, with an entry for each function."""

import importlib.resources
import json

import pyrmathaerobasic as aero
from support import ROOT


def test_package_file_equals_the_document() -> None:
    packaged = importlib.resources.files("pyrmathaerobasic").joinpath("assistant.json")
    assert packaged.read_bytes() == (ROOT / "docs" / "assistant" / "functions.json").read_bytes()


def test_each_entry_names_a_function_of_the_package() -> None:
    data = json.loads(importlib.resources.files("pyrmathaerobasic").joinpath("assistant.json").read_text("utf-8"))
    assert data["library"] == "pyrmathaerobasic"
    assert all(callable(getattr(aero, entry["function"])) for entry in data["functions"])
