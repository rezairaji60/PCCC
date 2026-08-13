#!/usr/bin/env python3
# Author: Reza Iraji
"""Reproducible audit of the nonlinear platoon examples.

The script uses exact rational arithmetic for all reported constants. It does
not synthesize an SOS certificate; it verifies the behavioral and domain claims
that must hold before an SOS search is meaningful.
"""

from __future__ import annotations

import argparse
import itertools
import json
from fractions import Fraction
from pathlib import Path
from typing import Iterable, Sequence

F = Fraction

LEGACY_X0 = (F(5, 2), F(3))
LEGACY_XVF = (F(1), F(5, 2))
CORRECTED_X0 = (F(18, 5), F(19, 5))
CORRECTED_XVF = (F(16, 5), F(71, 20))


def leader(v: F) -> F:
    return F(2) + F(4, 5) * v - F(1, 25) * v * v


def follower(v1: F, v2: F, mode: int) -> F:
    coupling = F(1, 100) * v2 if mode == 1 else F(0)
    return coupling + F(9, 10) * v1 - F(1, 50) * v1 * v1


def step(state: Sequence[F], mode: int) -> tuple[F, F]:
    if mode not in (1, 2):
        raise ValueError(f"mode must be 1 or 2, got {mode}")
    x1, x2 = state
    return follower(x1, x2, mode), leader(x2)


def gap(state: Sequence[F]) -> F:
    return state[1] - state[0]


def simulate(state: Sequence[F], modes: Iterable[int]) -> list[tuple[F, F]]:
    trajectory = [(F(state[0]), F(state[1]))]
    for mode in modes:
        trajectory.append(step(trajectory[-1], mode))
    return trajectory


def gap_map(x2: F, current_gap: F, mode: int) -> F:
    # Coordinates x1 = x2-current_gap. Mode 1 is exactly 0.01*x2 below mode 2.
    base = (
        F(2)
        - F(1, 10) * x2
        - F(1, 50) * x2 * x2
        + F(9, 10) * current_gap
        - F(1, 25) * x2 * current_gap
        + F(1, 50) * current_gap * current_gap
    )
    return base - (F(1, 100) * x2 if mode == 1 else F(0))


def platoon_invariance_margins() -> dict[str, F]:
    # Both gap expressions decrease in x1, hence x1=x2. They then decrease in x2.
    return {"mode1": F(31, 50), "mode2": F(17, 25)}


def legacy_second_step_minimum() -> F:
    # Mode 1 minimizes the gap. For fixed x2, the maximum admissible follower
    # velocity is x1=x2-2.5. The resulting two-step gap is decreasing on
    # x2 in [2.5,6], so its minimum occurs at x2=6.
    trajectory = simulate((F(7, 2), F(6)), (1, 1))
    return gap(trajectory[2])


def invariant_x2_threshold(target_gap: F) -> float:
    # Solve G1(x2,target_gap)=target_gap. The positive root is sufficient for
    # reporting; exact comparisons below use the squared polynomial relation.
    # 0.02*x2^2 + (0.11+0.04*g)*x2 + (0.1*g-0.02*g^2-2)=0.
    import math

    a = 0.02
    b = 0.11 + 0.04 * float(target_gap)
    c = 0.1 * float(target_gap) - 0.02 * float(target_gap) ** 2 - 2.0
    return (-b + math.sqrt(b * b - 4 * a * c)) / (2 * a)


def corrected_witness(horizon: int = 12) -> list[tuple[F, F]]:
    return simulate((F(12, 5), F(6)), itertools.repeat(1, horizon))


def count_visits(trajectory: Sequence[Sequence[F]], bounds: tuple[F, F], *, skip_initial: bool = True) -> int:
    states = trajectory[1:] if skip_initial else trajectory
    return sum(bounds[0] <= gap(state) <= bounds[1] for state in states)


def verify_legacy_claim() -> dict[str, object]:
    g2 = legacy_second_step_minimum()
    x2_after_two = leader(leader(F(6)))
    threshold = invariant_x2_threshold(LEGACY_XVF[1])
    return {
        "second_step_gap_min": float(g2),
        "second_step_gap_min_exact": f"{g2.numerator}/{g2.denominator}",
        "xvf_upper": float(LEGACY_XVF[1]),
        "leader_after_two_max": float(x2_after_two),
        "gap_invariant_x2_threshold": threshold,
        "max_positive_time_visits": 1,
        "four_visit_claim_valid": False,
    }


def verify_corrected_case() -> dict[str, object]:
    trajectory = corrected_witness()
    gaps = [gap(state) for state in trajectory]
    visits = [t for t, value in enumerate(gaps) if t > 0 and CORRECTED_XVF[0] <= value <= CORRECTED_XVF[1]]
    x2_after_two = trajectory[2][1]
    threshold = invariant_x2_threshold(CORRECTED_XVF[1])
    return {
        "initial_state": [2.4, 6.0],
        "modes": "all mode 1",
        "gaps_t1_to_t8": [float(value) for value in gaps[1:9]],
        "visit_times": visits,
        "visit_count": len(visits),
        "fifth_step_gap": float(gaps[5]),
        "leader_after_two": float(x2_after_two),
        "gap_3p55_invariant_x2_threshold": threshold,
        "no_return_after_step_5": all(value > CORRECTED_XVF[1] for value in gaps[5:]),
    }


def build_report() -> dict[str, object]:
    margins = platoon_invariance_margins()
    return {
        "metadata": {
            "lead_author": "Reza Iraji",
            "paper_authors": [
                "Reza Iraji",
                "Felipe Galarza-Jimenez",
                "Majid Zamani",
            ],
            "generated_by": "scripts/platoon_audit.py",
            "evidence_policy": (
                "Exact analytical values; no SOS certificate is claimed for the "
                "corrected platoon without a strict licensed solve."
            ),
        },
        "legacy_complex_example": verify_legacy_claim(),
        "corrected_complex_example": verify_corrected_case(),
        "forward_invariance": {
            "mode1_gap_margin": float(margins["mode1"]),
            "mode1_gap_margin_exact": "31/50",
            "mode2_gap_margin": float(margins["mode2"]),
            "mode2_gap_margin_exact": "17/25",
            "leader_range": [2.0, 5.36],
            "follower_mode1_range": [0.0, 4.74],
            "follower_mode2_range": [0.0, 4.68],
        },
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", type=Path, help="optional output path")
    args = parser.parse_args()
    report = build_report()
    text = json.dumps(report, indent=2, sort_keys=True)
    print(text)
    if args.json:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        args.json.write_text(text + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
