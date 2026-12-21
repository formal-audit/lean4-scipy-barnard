"""Check the statement, proof, audit and local documentation references."""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PALOMAR = ROOT / "Palomar"


def require(ok, error):
    if not ok:
        raise SystemExit(error)


def check_lean():
    config = json.loads((PALOMAR / "comparator.json").read_text())
    challenge = (PALOMAR / "Challenge.lean").read_text()
    definitions = (ROOT / "Barnard/Defs.lean").read_text()
    block = definitions[definitions.index("@[expose]") :].strip()
    require(block in challenge, "Shared definitions differ from Barnard/Defs.lean")
    names = config["theorem_names"]
    require(names and len(names) == len(set(names)), "Invalid Comparator selection")
    for key in ("challenge_module", "solution_module"):
        source = ROOT / (config[key].replace(".", "/") + ".lean")
        actual = re.findall(r"^theorem (\w+)", source.read_text(), re.MULTILINE)
        require(
            ["BarnardChallenge." + name for name in actual] == names,
            f"Check theorem selection in {source}",
        )

    metadata = (PALOMAR / "formalization.yaml").read_text()
    aligned = re.findall(r"^\s+lean: (\S+)$", metadata, re.MULTILINE)
    require(aligned == names, "Metadata alignment differs from Comparator selection")
    readme = (ROOT / "README.md").read_text()
    for name in names:
        short = name.split(".")[-1]
        require(f"`{short}`" in readme, f"Missing README result for {name}")

    modules = {"Barnard", config["solution_module"]}
    for source in (ROOT / "Barnard").rglob("*.lean"):
        modules.add(".".join(source.relative_to(ROOT).with_suffix("").parts))
    audit = (ROOT / "scripts/Audit.lean").read_text()
    imports = set(re.findall(r"^import all (\S+)", audit, re.MULTILINE))
    require(modules == imports, f"Check audit imports: {modules ^ imports}")

    number = re.search(r"def exactGapNum : Nat :=\s+(\d+)", definitions)[1]
    for transcript in ("verify", "independent", "all-1.17.0", "all-1.18.1"):
        data = (ROOT / f"docs/outputs/{transcript}.txt").read_text()
        require(number in data.split(), f"Check the exact numerator in {transcript}")


def check_links():
    for path in [ROOT / "README.md", *(ROOT / "docs").rglob("*.md")]:
        for url in re.findall(r"\]\(([^)]+)\)", path.read_text()):
            if url.startswith(("https://", "http://")):
                continue
            file, _, fragment = url.partition("#")
            target = path.parent / file if file else path
            require(target.exists(), f"{path}: missing {url}")
            if fragment and target.suffix == ".md":
                headings = re.findall(r"^#+ (.*)$", target.read_text(), re.MULTILINE)
                anchors = {
                    re.sub(r"[^\w -]", "", h.lower()).replace(" ", "-")
                    for h in headings
                }
                require(fragment in anchors, f"{path}: missing heading for {url}")


if __name__ == "__main__":
    check_lean()
    check_links()
    print("Statement selection, shared definitions, audit imports and links agree.")
