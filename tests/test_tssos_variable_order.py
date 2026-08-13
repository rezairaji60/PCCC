# Author: Reza Iraji
"""Regression checks for TSSOS variable-order compatibility."""

from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


class TSSOSVariableOrderTests(unittest.TestCase):
    def test_complex_search_creation_order_matches_psatz_vectors(self) -> None:
        text = (ROOT / "ComplexExample" / "strict_search.jl").read_text(encoding="utf-8")
        self.assertIn("@polyvar x[1:2] x0[1:2] y[1:2] yp[1:2]", text)
        self.assertIn("add_psatz!(model, expr, [x0; y; yp]", text)

    def test_simple_search_creation_order_matches_psatz_vectors(self) -> None:
        text = (ROOT / "SimpleExample" / "simple_strict_search.jl").read_text(encoding="utf-8")
        self.assertIn("@polyvar x[1:2] x0[1:2] y[1:2] yp[1:2]", text)
        self.assertIn("add_psatz!(model, expr, [x0; y; yp]", text)

    def test_reduced_verifier_creation_order_matches_psatz_vectors(self) -> None:
        text = (ROOT / "ScalableExample" / "sos_verify_degree2.jl").read_text(encoding="utf-8")
        self.assertIn("@polyvar z qv x0z yz ypz", text)
        self.assertIn("add_psatz!(model, p3, [x0z; yz; ypz]", text)


if __name__ == "__main__":
    unittest.main()
