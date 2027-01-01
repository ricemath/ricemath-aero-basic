# Copyright (c) 2026 Kevin J. Rice
"""Given the shared index, every Python form has an example or a documented exclusion."""

import ast
import csv
import inspect
import operator
import re
from fractions import Fraction

import numpy as np
import pyrmathaerobasic as aero
import pytest
from pyrmathaerobasic import _number_forms
from support import ROOT

with (ROOT / "docs/number-forms.tsv").open(encoding="utf-8") as _stream:
    INDEX = list(csv.DictReader(_stream, delimiter="\t"))
SPECS = vars(_number_forms)["_SPECS"]
OPERATIONS = {
    ast.Add: operator.add,
    ast.Sub: operator.sub,
    ast.Mult: operator.mul,
    ast.Div: operator.truediv,
    ast.Pow: operator.pow,
}


def _number(text: str, variables: dict[str, Fraction] | None = None) -> Fraction:
    """Parse only numeric expressions and the exact formula's declared parameters."""
    plain = re.sub(r"(?<=\d)_(?=\d)", "", text.replace("_f64", ""))

    def value(node: ast.expr) -> Fraction:
        if isinstance(node, ast.Name) and variables is not None:
            return variables[node.id]
        if isinstance(node, ast.BinOp) and type(node.op) in OPERATIONS:
            return OPERATIONS[type(node.op)](value(node.left), value(node.right))
        return Fraction(ast.get_source_segment(plain, node) or "")

    return value(ast.parse(plain, mode="eval").body)


def test_index_coverage() -> None:
    """Every indexed function has generated dispatch or a specific reason on the linked page."""
    page = (ROOT / "docs/python-number-form-exclusions.md").read_text(encoding="utf-8")
    readme = (ROOT / "python/README.md").read_text(encoding="utf-8")
    assert "python-number-form-exclusions.md" in readme
    for row in INDEX:
        name = row["function"]
        assert name in SPECS or f"| `{name}` |" in page, name
        if name in SPECS:
            assert callable(getattr(aero, name))
            if row["f32"] != "-":
                assert callable(getattr(aero, name + "_f32"))
            if row["ratio"] != "-" and SPECS[name][2] == "-":
                assert f"| `{name}` | integer, ratio |" in page
            if SPECS[name][2] != "-":
                assert len(SPECS[name]) == 4


@pytest.mark.parametrize(
    "row",
    [r for r in INDEX if r["function"] in SPECS and SPECS[r["function"]][2] != "-"],
    ids=lambda r: r["function"],
)
def test_indexed_scalar_examples(row: dict[str, str]) -> None:
    """Each scalar f32, ratio and integer example agrees with the plain call or exact formula."""
    name = row["function"]
    params, real, ratio = SPECS[name][:3]
    texts = row["example"].split(", ")
    assert len(texts) == len(params), name
    fractions = {}
    flags = {"TrailingEdge::Open": 0, "TrailingEdge::Closed": 1}
    args = []
    for param, text in zip(params, texts, strict=True):
        if param in real:
            number = _number(text)
            fractions[param] = number
            args.append(number)
        else:
            flag = re.sub(r"(?:crate::)?Naca6Family::S(\d+)", r"\1", text)
            args.append(flags[flag] if flag in flags else int(flag))
    plain_args = [float(v) if p in real else v for p, v in zip(params, args, strict=True)]
    function = getattr(aero, name)
    result = function(*args)
    if ratio == "exact":
        assert isinstance(result, Fraction)
        assert result == _number(row["formula"], fractions)
    else:
        assert result == function(*plain_args)
    small = [np.float32(v) if p in real else v for p, v in zip(params, plain_args, strict=True)]
    assert function(*small) == getattr(aero, name + "_f32")(*small)
    integral = [round(v) if p in real else v for p, v in zip(params, args, strict=True)]
    floats = [float(v) if p in real else v for p, v in zip(params, integral, strict=True)]
    try:
        expected = function(*floats)
    except aero.AeroBasicError as error:
        with pytest.raises(type(error)):
            function(*integral)
    else:
        answer = function(*integral)
        if ratio == "exact":
            numbers = {p: Fraction(v) for p, v in zip(params, integral, strict=True) if p in real}
            assert answer == _number(row["formula"], numbers)
        else:
            assert answer == expected
    assert list(inspect.signature(function).parameters) == params


@pytest.mark.parametrize(
    "row",
    [r for r in INDEX if r["function"] in SPECS and SPECS[r["function"]][2] == "rounded"],
    ids=lambda r: r["function"],
)
def test_each_rounded_form_checks_large_integers(row: dict[str, str]) -> None:
    """Every rounded scalar ratio route rejects an unrepresentable integral input."""
    name = row["function"]
    params, real, _ratio = SPECS[name][:3]
    flags = {"TrailingEdge::Open": 0, "TrailingEdge::Closed": 1}
    args = []
    for param, text in zip(params, row["example"].split(", "), strict=True):
        if param in real:
            args.append(Fraction(2**53 + 1) if param == real[0] else _number(text))
        else:
            flag = re.sub(r"(?:crate::)?Naca6Family::S(\d+)", r"\1", text)
            args.append(flags[flag] if flag in flags else int(flag))
    with pytest.raises((ValueError, OverflowError, aero.InvalidInputError)):
        getattr(aero, name)(*args)
