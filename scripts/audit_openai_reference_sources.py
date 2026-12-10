#!/usr/bin/env python3
"""Pinned source-import census, not a kernel/declaration or semantic audit."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess

PIN = "c1bb5a5566b2bad9d593980d470439f815895317"
ROOTS = [
    "YangMills.PerturbativeMatching." + m for m in
    ("Reference", "GraphCoefficients", "Calibration", "Correlations",
     "OperatorProducts", "WardIdentities")
] + [
    "YangMills.WilsonProof.ReferenceElection",
    "YangMills.WilsonProof.NativeSupport.WilsonFlashScoredGroupReference",
    "YangMills.WilsonProof.NativeSupport.ContinuumConstruction.GroupOrdinaryTarget",
    "YM.MS.Graphical.Panels", "MSOrdinaryOPE", "MSConversion",
    "MSNumericalAdjustment", "MSPositionPrescription", "YangMills.MaxwellReference",
    "YM.XSpace.Influence",
]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path)
    parser.add_argument("--full", action="store_true", help="include full import graph and lexical flags")
    args = parser.parse_args()
    root = args.checkout.resolve()
    sha = subprocess.check_output(["git", "-C", str(root), "rev-parse", "HEAD"], text=True).strip()
    if sha != PIN:
        raise SystemExit("unexpected source revision: " + sha)
    # Read immutable Git blobs rather than possibly modified working files.
    # The audited revision uses ordinary one-module-per-line import headers.
    paths = subprocess.check_output(["git", "-C", str(root), "ls-tree", "-r", "--name-only", sha, "lean"], text=True).splitlines()
    modules = {p[5:-5].replace("/", "."): p for p in paths if p.endswith(".lean")}
    imports, external, flags, fingerprints = {}, {}, {}, {}
    # One cat-file process for all blobs; do not spawn a Git process per file.
    proc = subprocess.Popen(["git", "-C", str(root), "cat-file", "--batch"], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    for mod, path in sorted(modules.items()):
        proc.stdin.write((sha + ":" + path + "\n").encode())
        proc.stdin.flush()
        header = proc.stdout.readline().split()
        if len(header) != 3 or header[1] != b"blob":
            raise RuntimeError(f"unreadable pinned blob: {path}")
        raw = proc.stdout.read(int(header[2]))
        assert proc.stdout.read(1) == b"\n"
        fingerprints[mod] = hashlib.sha256(raw).hexdigest()
        source = raw.decode("utf-8")
        # Source census intentionally reports possible tokens in comments and
        # identifiers. Only a compiled environment audit decides admissions.
        edges = re.findall(r"(?m)^\s*(?:(?:public|private|meta)\s+)*import\s+([\w.']+)", source)
        imports[mod] = sorted(set(e for e in edges if e in modules))
        external[mod] = sorted(set(e for e in edges if e not in modules))
        hits = [i for i, line in enumerate(source.splitlines(), 1)
                if re.search(r"\b(?:sorry|admit|axiom|sorryAx)\b", line)]
        if hits:
            flags[mod] = hits
    proc.stdin.close()
    assert proc.wait() == 0

    def closure(name):
        seen, pending = set(), [name]
        while pending:
            m = pending.pop()
            if m not in seen:
                seen.add(m)
                pending.extend(imports[m])
        return sorted(seen)

    result = {"pin": sha, "source_modules": len(modules), "roots": {}}
    union = set()
    for name in ROOTS:
        cl = closure(name)
        union.update(cl)
        digest = hashlib.sha256("".join(m + " " + fingerprints[m] + "\n" for m in cl).encode()).hexdigest()
        result["roots"][name] = {
            "source_import_closure_including_root": len(cl),
            "source_sha256_manifest": digest,
            "lexically_flagged_modules": sum(m in flags for m in cl),
            "wilson_named_modules": sum("Wilson" in m for m in cl),
        }
    result["union_modules"] = len(union)
    if args.full:
        result["dependency_graph"] = {m: imports[m] for m in sorted(union)}
        result["external_imports"] = {m: external[m] for m in sorted(union) if external[m]}
        result["lexical_flags"] = {m: flags[m] for m in sorted(union) if m in flags}
    print(json.dumps(result, indent=2))

if __name__ == "__main__":
    main()
