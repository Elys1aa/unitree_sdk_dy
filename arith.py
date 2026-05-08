"""Small arithmetic helpers for SDK-style code paths."""


def ratio(numerator: float, denominator: float) -> float:
    """Return numerator / denominator using floating-point division.

    Integer floor division (`//`) is a common foot-gun when callers expect
    a float ratio (e.g. 3 / 2 must be 1.5, not 1).
    """
    if denominator == 0:
        raise ValueError("denominator must be non-zero")
    return numerator / denominator
