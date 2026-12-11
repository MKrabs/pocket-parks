"""Self-check for tix: deps, human gates, backpressure. Run: python3 test_tix.py"""
import importlib.machinery, importlib.util, os, tempfile
from pathlib import Path

d = tempfile.mkdtemp()
os.environ.update(TIX_DIR=d, TIX_WIP="1", TIX_REVIEW="1")
loader = importlib.machinery.SourceFileLoader("tix", str(Path(__file__).with_name("tix")))
spec = importlib.util.spec_from_loader("tix", loader)
tix = importlib.util.module_from_spec(spec)
loader.exec_module(tix)


def t(id, deps="", human="false"):
    Path(d, f"{id}.md").write_text(f"---\nid: {id}\ntitle: {id}\nstatus: todo\ndeps: {deps}\nhuman: {human}\n---\nbody\n")


t("A"); t("B", "A"); t("G", human="true"); t("C", "G")
assert tix.claim("w1") == 0 and tix.load(Path(d, "A.md"))[0]["owner"] == "w1-A"
assert tix.claim("w2") == 2, "WIP limit should apply"
assert tix.main(["ready"]) == 0 and not tix.is_ready(tix.load(Path(d, "B.md"))[0], tix.all_tickets())
tix.main(["submit", "A"])
assert tix.claim("w2") == 2, "review queue full -> backpressure"
tix.main(["approve", "A"])
assert tix.claim("w2") == 0  # B now ready
tix.main(["submit", "B"]); tix.main(["approve", "B"])
assert tix.claim("w3") == 1, "C waits for human gate G"
assert tix.main(["submit", "B"]) == 1, "illegal transition"
tix.main(["done", "G"])
assert tix.claim("w3") == 0 and "body" in Path(d, "C.md").read_text()

# bundles: only the Now bundle's tickets are ready; close ships it, moves leftovers to the inbox, promotes Next
for i in "A B C G".split():
    Path(d, f"{i}.md").unlink()
def tb(id, parent, status="todo"):
    Path(d, f"{id}.md").write_text(f"---\nid: {id}\ntitle: {id}\nstatus: {status}\ndeps:\nparent: {parent}\n---\nbody\n")
tb("X1", "x"); tb("X2", "x", "done"); tb("Y1", "y")
Path(d, "BUNDLES.md").write_text("# Bundles\n\n## Now\n- x — Ex. Done when: it works\n\n## Next\n- y — Why\n")
assert "BUNDLES" not in tix.all_tickets()
assert tix.main(["ready"]) == 0 and [i for i, (m, _) in tix.all_tickets().items() if tix.is_ready(m, tix.all_tickets())] == ["X1"]
tix.claim("w")
assert tix.close() == 1, "close refuses while a ticket is doing"
tix.main(["release", "X1"])
assert tix.close() == 0
b = tix.bundles()
assert tix.active(b) == "y" and b["shipped"][0].startswith("x — Ex (") and "X1" in b["inbox"][0]
assert tix.load(Path(d, "X1.md"))[0]["parent"] == "inbox" and "# Bundles" in Path(d, "BUNDLES.md").read_text()
assert tix.claim("w") == 0 and tix.load(Path(d, "Y1.md"))[0]["status"] == "doing"

# kanban: Now bundle's tickets land in their status column (Y1 is doing, so it sits in the 2nd quarter)
import contextlib, io
os.environ["COLUMNS"] = "120"
with contextlib.redirect_stdout(io.StringIO()) as out:
    tix.kanban()
row = next(line for line in out.getvalue().splitlines() if "Y1" in line)
assert 30 <= row.index("Y1") < 60 and "DOING 1" in out.getvalue(), out.getvalue()

# frame: too tall for the pane -> done tickets go first, then the bottom lines
tb("Y2", "y", "done")
full = tix.frame(tix.kanban, 999)
assert any("Y2" in line for line in full)
short = tix.frame(tix.kanban, len(full) - 1)
assert not any("Y2" in line for line in short) and any("DONE 1" in line for line in short), short
assert len(tix.frame(tix.kanban, 3)) == 3
print("ok")

# gate: the Now bundle's human GATE ticket, only once all its deps are done
Path(d, "GATEY.md").write_text("---\nid: GATEY\ntitle: g\nstatus: todo\ndeps: Y1, Y2\nparent: y\nhuman: true\n---\nb\n")
with contextlib.redirect_stdout(io.StringIO()) as out:
    tix.main(["gate"])
assert out.getvalue().strip() == "", "Y1 is still doing"
tix.main(["done", "Y1"])
with contextlib.redirect_stdout(io.StringIO()) as out:
    tix.main(["gate"])
assert out.getvalue().strip() == "GATEY"
print("gate ok")
