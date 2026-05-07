import pytest

from arith import ratio


def test_ratio_uses_float_division():
    assert ratio(3, 2) == 1.5


def test_ratio_integer_result():
    assert ratio(4, 2) == 2.0


def test_ratio_rejects_zero_denominator():
    with pytest.raises(ValueError, match="non-zero"):
        ratio(1, 0)
