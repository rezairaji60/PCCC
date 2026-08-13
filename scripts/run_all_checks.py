#!/usr/bin/env python3
# Author: Reza Iraji
"""Run the complete solver-free reproducibility and repository-integrity suite."""

from __future__ import annotations

import compileall
import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUTHOR = "Reza Iraji"
GENERATED_FILES = (
    "platoon_audit.json",
    "platoon_corrected_gap.csv",
    "scalable_progress.csv",
    "graph_indexed_progress.csv",
)
AUTHORSHIP_FILES = (
    "README.md",
    "AUTHORS.md",
    "REPRODUCIBILITY.md",
    "REVIEWER_SIMULATION_AUDIT.md",
    "REVIEWER_RESPONSE_MATRIX.md",
    "MANUSCRIPT_SIMULATION_REPLACEMENT.md",
    "SIMULATION_RESULTS.md",
    "ScalableExample/Scalable_CaseStudy.md",
    "GraphIndexedExample/Graph_Indexed_CaseStudy.md",
    "ComplexExample/Complex_CaseStudy.md",
)


def run(*args: str, capture: bool = False) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        args,
        cwd=ROOT,
        check=True,
        text=True,
        capture_output=capture,
    )


def verify_authorship() -> None:
    for relative in AUTHORSHIP_FILES:
        text = (ROOT / relative).read_text(encoding="utf-8")
        if AUTHOR not in text:
            raise RuntimeError(f"missing {AUTHOR!r} attribution in {relative}")

    project = (ROOT / "Project.toml").read_text(encoding="utf-8")
    citation = (ROOT / "CITATION.cff").read_text(encoding="utf-8")
    codeowners = (ROOT / ".github" / "CODEOWNERS").read_text(encoding="utf-8")
    for relative, text in (
        ("Project.toml", project),
        ("CITATION.cff", citation),
        (".github/CODEOWNERS", codeowners),
    ):
        if AUTHOR not in text and "rezairaji60" not in text:
            raise RuntimeError(f"missing Reza Iraji authorship/ownership in {relative}")


def verify_manifest() -> None:
    manifest = json.loads((ROOT / "metadata" / "reproducibility_manifest.json").read_text(encoding="utf-8"))
    if manifest["lead_author"] != AUTHOR:
        raise RuntimeError("reproducibility manifest has the wrong lead author")
    if manifest["repository"] != "AC-Disaster-Consulting/PCCC":
        raise RuntimeError("reproducibility manifest targets the wrong repository")
    if manifest["verified_results"]["regression_test_count"] != 28:
        raise RuntimeError("manifest regression-test count is stale")


def normalized_text(path: Path) -> str:
    """Read generated text with universal-newline normalization.

    Git may check files out as CRLF on Windows while the generators intentionally
    emit LF. Reproducibility should compare the generated numerical/text content,
    not the platform-specific checkout representation of line endings.
    """
    return path.read_text(encoding="utf-8").replace("\r\n", "\n").replace("\r", "\n")


def verify_generated_results() -> None:
    with tempfile.TemporaryDirectory(prefix="pccc-check-") as directory:
        out = Path(directory)
        run(sys.executable, "scripts/platoon_audit.py", "--json", str(out / "platoon_audit.json"), capture=True)
        run(sys.executable, "scripts/export_trace_data.py", "--outdir", str(out), capture=True)
        for name in GENERATED_FILES:
            committed = normalized_text(ROOT / "results" / name)
            regenerated = normalized_text(out / name)
            if committed != regenerated:
                raise RuntimeError(f"generated artifact is stale: results/{name}")


def main() -> None:
    verify_authorship()
    verify_manifest()

    run(sys.executable, "-m", "unittest", "discover", "-s", "tests", "-v")

    compiled = compileall.compile_dir(ROOT / "scripts", quiet=1)
    compiled &= compileall.compile_dir(ROOT / "ScalableExample", quiet=1)
    compiled &= compileall.compile_dir(ROOT / "GraphIndexedExample", quiet=1)
    compiled &= compileall.compile_dir(ROOT / "tests", quiet=1)
    if not compiled:
        raise RuntimeError("Python bytecode compilation failed")

    verify_generated_results()
    print("All PCCC repository checks passed.")


if __name__ == "__main__":
    main()
