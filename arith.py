"""Small arithmetic helpers for SDK-style code paths.

面向 SDK 风格代码路径的小型算术工具。
"""


def ratio(numerator: float, denominator: float) -> float:
    """Return numerator / denominator using floating-point division.

    Integer floor division (`//`) is a common foot-gun when callers expect
    a float ratio (e.g. 3 / 2 must be 1.5, not 1).

    使用浮点除法返回分子/分母。调用方若期望得到比例（例如 3/2 应为 1.5），
    误用整数地板除（`//`）是常见陷阱；本函数始终做真除法。
    """
    # 分母为零时无法定义比值，显式拒绝而非静默得到 inf
    if denominator == 0:
        raise ValueError("denominator must be non-zero")
    return numerator / denominator
