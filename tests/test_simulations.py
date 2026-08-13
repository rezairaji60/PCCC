# Author: Reza Iraji
from __future__ import annotations

import importlib.util
import itertools
import json
import random
import sys
import unittest
from fractions import Fraction as F
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "ScalableExample"))
sys.path.insert(0, str(ROOT / "GraphIndexedExample"))

import platoon_audit as platoon
import scalable_model as scalable
import graph_indexed_model as graph_model


class PlatoonAuditTests(unittest.TestCase):
    def test_legacy_four_visit_claim_is_false(self) -> None:
        g2 = platoon.legacy_second_step_minimum()
        self.assertEqual(g2, F(5_185_081, 2_000_000))
        self.assertGreater(g2, platoon.LEGACY_XVF[1])
        x2_after_two = platoon.leader(platoon.leader(F(6)))
        self.assertEqual(x2_after_two, F(80_294, 15_625))
        self.assertLess(float(x2_after_two), platoon.invariant_x2_threshold(F(5, 2)))

    def test_corrected_platoon_has_exactly_four_visits(self) -> None:
        trajectory = platoon.corrected_witness(10)
        visits = [
            t
            for t, state in enumerate(trajectory)
            if t > 0 and platoon.CORRECTED_XVF[0] <= platoon.gap(state) <= platoon.CORRECTED_XVF[1]
        ]
        self.assertEqual(visits, [1, 2, 3, 4])
        expected = [
            3.2552,
            3.2794996608,
            3.399123884430082,
            3.5359885383919654,
            3.6654133881372535,
        ]
        for actual, target in zip((float(platoon.gap(s)) for s in trajectory[1:6]), expected):
            self.assertAlmostEqual(actual, target, places=12)
        self.assertTrue(all(platoon.gap(s) > platoon.CORRECTED_XVF[1] for s in trajectory[5:]))

    def test_mode_one_is_gap_worst_case(self) -> None:
        # G1 = G2 - 0.01*x2 and the gap map is increasing in g and decreasing in x2.
        for x2 in (F(1), F(3), F(6)):
            for g in (F(1), F(16, 5), F(18, 5)):
                self.assertLessEqual(platoon.gap_map(x2, g, 1), platoon.gap_map(x2, g, 2))
                dg = F(9, 10) - F(1, 25) * x2 + F(1, 25) * g
                dx2 = -F(11, 100) - F(1, 25) * x2 - F(1, 25) * g
                self.assertGreater(dg, 0)
                self.assertLess(dx2, 0)

    def test_forward_invariance_margins(self) -> None:
        margins = platoon.platoon_invariance_margins()
        self.assertEqual(margins["mode1"], F(31, 50))
        self.assertEqual(margins["mode2"], F(17, 25))
        self.assertEqual(float(margins["mode1"]), 0.62)
        self.assertEqual(float(margins["mode2"]), 0.68)


class ScalableBenchmarkTests(unittest.TestCase):
    def test_four_visits_in_multiple_dimensions(self) -> None:
        for dimension in (2, 4, 8, 16):
            trajectory = scalable.slow_trajectory(dimension, 10)
            visits = [
                t
                for t, state in enumerate(trajectory)
                if t > 0 and scalable.XVF_Z[0] <= state[0] <= scalable.XVF_Z[1]
            ]
            self.assertEqual(visits, [5, 6, 7, 8])
            self.assertGreater(trajectory[9][0], scalable.XVF_Z[1])

    def test_global_four_visit_bound(self) -> None:
        after_four = F(1) - F(7, 10) ** 4 * (F(1) - F(4, 5))
        self.assertEqual(after_four, F(47_599, 50_000))
        self.assertGreater(after_four, scalable.XVF_Z[1])

    def test_certificate_is_relational_degree_two(self) -> None:
        x = (F(1, 10), F(0))
        y = (F(9, 10), F(0))
        base = scalable.certificate(x, y)
        changed_source = scalable.certificate((F(1, 5), F(0)), y)
        self.assertNotEqual(base, changed_source)
        # Mixed finite difference isolates the nonzero x*y coefficient.
        dx = F(1, 100)
        dy = F(1, 100)
        mixed = (
            scalable.certificate((x[0] + dx, F(0)), (y[0] + dy, F(0)))
            - scalable.certificate((x[0] + dx, F(0)), y)
            - scalable.certificate(x, (y[0] + dy, F(0)))
            + scalable.certificate(x, y)
        ) / (dx * dy)
        self.assertEqual(mixed, F(500))

    def test_pc_cc1_and_pc_cc2_sampled(self) -> None:
        rng = random.Random(2601001)
        for dimension in (2, 4, 8):
            for _ in range(250):
                state = (F(rng.randrange(0, 101), 100), *(
                    F(rng.randrange(-100, 101), 100) for _ in range(dimension - 1)
                ))
                y = (F(rng.randrange(0, 101), 100), *(
                    F(rng.randrange(-100, 101), 100) for _ in range(dimension - 1)
                ))
                for mode in (1, 2):
                    fx = scalable.step(state, mode)
                    self.assertGreaterEqual(scalable.certificate(state, fx), 0)
                    self.assertGreaterEqual(
                        scalable.certificate(state, y) - scalable.certificate(fx, y),
                        0,
                    )

    def test_sos3_exact_margin(self) -> None:
        margin, point = scalable.sos3_exact_minimum()
        self.assertEqual(margin, F(475, 3904))
        self.assertEqual(point, (F(0), F(19, 20), F(2243, 2440)))
        self.assertGreater(margin, 0)

    def test_pc_cc3_nonvacuous_on_witness(self) -> None:
        trajectory = scalable.slow_trajectory(8, 10)
        x0 = trajectory[0]
        for t in range(5, 8):
            y = trajectory[t]
            yp = trajectory[t + 1]
            self.assertGreaterEqual(scalable.certificate(x0, y), 0)
            self.assertGreaterEqual(scalable.certificate(y, yp), 0)
            self.assertLessEqual(
                scalable.certificate(x0, yp),
                scalable.certificate(x0, y) - 1,
            )

    def test_unit_multiplier_regression(self) -> None:
        trajectory = scalable.slow_trajectory(8, 10)
        x0, y, yp = trajectory[0], trajectory[5], trajectory[6]
        unit_expression = (
            scalable.certificate(x0, y)
            - scalable.certificate(x0, yp)
            - 1
            - scalable.certificate(x0, y)
            - scalable.certificate(y, yp)
        )
        self.assertLess(unit_expression, 0)


class GraphIndexedBenchmarkTests(unittest.TestCase):
    def test_edge_coordinate_identities(self) -> None:
        state = (F(1, 5), F(2, 5), F(1, 3), F(-1, 4))
        for edge in graph_model.EDGES:
            self.assertTrue(graph_model.edge_coordinate_identity(edge, state))

    def test_four_visits_in_higher_dimensions(self) -> None:
        for dimension in (3, 4, 8, 16):
            trajectory = graph_model.slow_trajectory(dimension, 10)
            visits = [t for t, state in enumerate(trajectory) if t > 0 and graph_model.in_finite_visit_set(state)]
            self.assertEqual(visits, [5, 6, 7, 8])

    def test_four_certificates_are_distinct_and_relational(self) -> None:
        x = (F(1, 10), F(1, 5), F(0))
        y = (F(4, 5), F(9, 10), F(0))
        values = {
            (p, q): graph_model.certificate(p, q, x, y)
            for p in graph_model.NODES
            for q in graph_model.NODES
        }
        self.assertEqual(len(set(values.values())), 4)
        self.assertNotEqual(values[(1, 1)], graph_model.certificate(1, 1, (F(3, 20), F(1, 5), F(0)), y))

    def test_pc_cc1_and_pc_cc2_sampled(self) -> None:
        rng = random.Random(2601002)
        for dimension in (3, 5, 8):
            for _ in range(200):
                state = (
                    F(rng.randrange(0, 101), 100),
                    F(rng.randrange(0, 101), 100),
                    *(F(rng.randrange(-100, 101), 100) for _ in range(dimension - 2)),
                )
                y = (
                    F(rng.randrange(0, 101), 100),
                    F(rng.randrange(0, 101), 100),
                    *(F(rng.randrange(-100, 101), 100) for _ in range(dimension - 2)),
                )
                for pnode, mode, qnode in graph_model.EDGES:
                    successor = graph_model.step(state, mode)
                    self.assertGreaterEqual(graph_model.certificate(pnode, qnode, state, successor), 0)
                    for rnode in graph_model.NODES:
                        self.assertGreaterEqual(
                            graph_model.certificate(pnode, rnode, state, y)
                            - graph_model.certificate(qnode, rnode, successor, y),
                            0,
                        )

    def test_pc_cc3_exact_margin_for_all_node_triples(self) -> None:
        margin, _ = scalable.sos3_exact_minimum()
        self.assertEqual(margin, F(475, 3904))
        trajectory = graph_model.slow_trajectory(8, 10)
        x0 = trajectory[0]
        # Under all-mode-2 switching, a compatible graph path alternates nodes.
        path = [1 if t % 2 == 0 else 2 for t in range(len(trajectory))]
        for t in range(5, 8):
            pnode, qnode, rnode = path[0], path[t], path[t + 1]
            y, yp = trajectory[t], trajectory[t + 1]
            self.assertGreaterEqual(graph_model.certificate(pnode, qnode, x0, y), 0)
            self.assertGreaterEqual(graph_model.certificate(qnode, rnode, y, yp), 0)
            self.assertLessEqual(
                graph_model.certificate(pnode, rnode, x0, yp),
                graph_model.certificate(pnode, qnode, x0, y) - 1,
            )

    def test_matched_one_node_templates_fail(self) -> None:
        for dimension in (3, 8):
            state1 = (F(1), F(0), *(F(0) for _ in range(dimension - 2)))
            state2 = (F(0), F(1), *(F(0) for _ in range(dimension - 2)))
            self.assertEqual(
                graph_model.projection_certificate(0, state1, graph_model.step(state1, 2)),
                F(-315),
            )
            self.assertEqual(
                graph_model.projection_certificate(1, state2, graph_model.step(state2, 1)),
                F(-240),
            )
            self.assertEqual(
                graph_model.average_certificate(state2, graph_model.step(state2, 1)),
                F(-105, 2),
            )


class RepositoryGuardrailTests(unittest.TestCase):
    def test_strict_search_never_accepts_slow_progress(self) -> None:
        text = (ROOT / "ComplexExample" / "strict_search.jl").read_text(encoding="utf-8")
        self.assertIn("MOI.OPTIMAL", text)
        self.assertIn("MOI.FEASIBLE_POINT", text)
        self.assertNotIn("MOI.SLOW_PROGRESS", text)
        self.assertNotIn("MOI.ALMOST_OPTIMAL", text)
        self.assertIn("min_witness_descent", text)
        self.assertIn("four_visit_witness_residuals", text)


    def test_simple_search_uses_strict_statuses(self) -> None:
        text = (ROOT / "SimpleExample" / "simple_strict_search.jl").read_text(encoding="utf-8")
        self.assertIn("MOI.OPTIMAL", text)
        self.assertIn("MOI.FEASIBLE_POINT", text)
        self.assertNotIn("MOI.SLOW_PROGRESS", text)
        self.assertNotIn("MOI.ALMOST_OPTIMAL", text)
        self.assertIn("full-precision", text)

    def test_graphs_are_path_complete(self) -> None:
        def reachable_subsets(nodes, edges):
            alphabet = {label for _, label, _ in edges}
            seen = {frozenset(nodes)}
            frontier = [frozenset(nodes)]
            while frontier:
                subset = frontier.pop()
                for label in alphabet:
                    nxt = frozenset(q for p, sigma, q in edges if p in subset and sigma == label)
                    self.assertTrue(nxt, f"word reaches empty subset under label {label}")
                    if nxt not in seen:
                        seen.add(nxt)
                        frontier.append(nxt)
            return seen

        one = reachable_subsets({1}, {(1, 1, 1), (1, 2, 1)})
        two = reachable_subsets(
            {1, 2},
            {(1, 1, 1), (1, 2, 2), (2, 2, 1), (1, 1, 2)},
        )
        self.assertEqual(one, {frozenset({1})})
        self.assertEqual(two, {frozenset({1, 2})})

    def test_unit_multiplier_is_rejected(self) -> None:
        text = (ROOT / "ComplexExample" / "platoon_model.jl").read_text(encoding="utf-8")
        self.assertIn("tau_3a = 1 cancels C_pq", text)

    def test_reza_iraji_authorship_is_explicit(self) -> None:
        required = [
            ROOT / "README.md",
            ROOT / "AUTHORS.md",
            ROOT / "CITATION.cff",
            ROOT / "Project.toml",
            ROOT / "REVIEWER_SIMULATION_AUDIT.md",
            ROOT / "MANUSCRIPT_SIMULATION_REPLACEMENT.md",
            ROOT / "ScalableExample" / "Scalable_CaseStudy.md",
            ROOT / "GraphIndexedExample" / "Graph_Indexed_CaseStudy.md",
        ]
        for file_path in required:
            self.assertIn("Reza Iraji", file_path.read_text(encoding="utf-8"), str(file_path))
        self.assertIn("@rezairaji60", (ROOT / ".github" / "CODEOWNERS").read_text(encoding="utf-8"))

    def test_reproducibility_manifest_matches_revision(self) -> None:
        manifest = json.loads((ROOT / "metadata" / "reproducibility_manifest.json").read_text(encoding="utf-8"))
        self.assertEqual(manifest["lead_author"], "Reza Iraji")
        self.assertEqual(manifest["repository"], "AC-Disaster-Consulting/PCCC")
        self.assertEqual(manifest["base_commit"], "8531fd24f5087f6a583430a0e40311fa1b0586fa")
        self.assertEqual(manifest["verified_results"]["regression_test_count"], 25)

    def test_generated_audit_contains_provenance(self) -> None:
        report = json.loads((ROOT / "results" / "platoon_audit.json").read_text(encoding="utf-8"))
        self.assertEqual(report["metadata"]["lead_author"], "Reza Iraji")
        self.assertIn("strict licensed solve", report["metadata"]["evidence_policy"])

    def test_readme_does_not_reinstate_legacy_degree_six_claim(self) -> None:
        text = (ROOT / "README.md").read_text(encoding="utf-8")
        self.assertIn("not publication-grade certificates", text)
        self.assertNotIn("successfully synthesized a Degree 6", text)


if __name__ == "__main__":
    unittest.main()
