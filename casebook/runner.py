"""Run the casebook queries.

    python -m casebook.runner list
    python -m casebook.runner run 14            # by number
    python -m casebook.runner run cohort        # or part of the file name
    python -m casebook.runner run 02 --csv out.csv
    python -m casebook.runner report            # every query -> RESULTS.md
"""
import argparse
import csv
import re
import sqlite3
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
QUERY_DIR = ROOT / "queries"
DEFAULT_DB = ROOT / "data" / "shop.db"


@dataclass
class Query:
    path: Path

    @property
    def number(self):
        return self.path.name.split("_", 1)[0]

    @property
    def slug(self):
        return self.path.stem.split("_", 1)[1]

    @property
    def sql(self):
        return self.path.read_text(encoding="utf-8")

    @property
    def question(self):
        m = re.search(r"^-- Question:\s*(.+)$", self.sql, re.MULTILINE)
        return m.group(1).strip() if m else self.slug.replace("_", " ")


def all_queries():
    return [Query(p) for p in sorted(QUERY_DIR.glob("[0-9][0-9]_*.sql"))]


def find(key):
    queries = all_queries()
    exact = [q for q in queries if q.number == key.zfill(2)] if key.isdigit() else []
    if exact:
        return exact[0]
    matches = [q for q in queries if key.lower() in q.slug]
    if len(matches) == 1:
        return matches[0]
    if not matches:
        raise LookupError(f"no query matches {key!r}")
    raise LookupError(f"{key!r} matches several queries: " + ", ".join(q.path.stem for q in matches))


def connect(db_path):
    db_path = Path(db_path)
    if not db_path.exists():
        raise FileNotFoundError(f"{db_path} not found. Build it first with: python -m casebook.seed")
    # read-only: the casebook never changes the data
    return sqlite3.connect(f"file:{db_path}?mode=ro", uri=True)


def execute(conn, query):
    cur = conn.execute(query.sql)
    columns = [d[0] for d in cur.description]
    return columns, cur.fetchall()


def _fmt(value):
    if value is None:
        return ""
    if isinstance(value, float):
        return f"{value:,.2f}" if abs(value) >= 1000 else f"{value:g}"
    if isinstance(value, int):
        return f"{value:,}" if abs(value) >= 10000 else str(value)
    return str(value)


def text_table(columns, rows, limit=None):
    shown = rows[:limit] if limit else rows
    cells = [[_fmt(v) for v in r] for r in shown]
    widths = [max([len(c)] + [len(r[i]) for r in cells]) for i, c in enumerate(columns)]
    numeric = [all(isinstance(r[i], (int, float)) or r[i] is None for r in shown) for i in range(len(columns))]

    def line(values):
        return "  ".join(v.rjust(w) if num else v.ljust(w) for v, w, num in zip(values, widths, numeric))

    out = [line(columns), "  ".join("-" * w for w in widths)] + [line(r) for r in cells]
    if limit and len(rows) > limit:
        out.append(f"... {len(rows) - limit} more rows")
    return "\n".join(out)


def markdown_table(columns, rows, limit=None):
    shown = rows[:limit] if limit else rows
    out = ["| " + " | ".join(columns) + " |", "|" + "|".join("---" for _ in columns) + "|"]
    out += ["| " + " | ".join(_fmt(v) for v in r) + " |" for r in shown]
    if limit and len(rows) > limit:
        out.append(f"\n_{len(rows) - limit} more rows not shown_")
    return "\n".join(out)


def write_report(conn, path, limit=15):
    parts = ["# Results", "",
             "Output of every query against the sample database (`python -m casebook.runner report`).",
             f"Long results are cut to the first {limit} rows.", ""]
    for q in all_queries():
        columns, rows = execute(conn, q)
        parts += [f"## {q.number}. {q.question}", "",
                  f"[`queries/{q.path.name}`](queries/{q.path.name})", "",
                  markdown_table(columns, rows, limit), ""]
    Path(path).write_text("\n".join(parts), encoding="utf-8")


def main(argv=None):
    parser = argparse.ArgumentParser(prog="casebook")
    parser.add_argument("--db", default=str(DEFAULT_DB))
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list")
    run = sub.add_parser("run")
    run.add_argument("query")
    run.add_argument("--limit", type=int, default=40)
    run.add_argument("--csv", help="also write the full result to this CSV file")
    rep = sub.add_parser("report")
    rep.add_argument("--out", default=str(ROOT / "RESULTS.md"))
    args = parser.parse_args(argv)

    if args.command == "list":
        for q in all_queries():
            print(f"{q.number}  {q.question}")
        return 0

    try:
        conn = connect(args.db)
        if args.command == "report":
            write_report(conn, args.out)
            print(f"wrote {args.out}")
            return 0
        q = find(args.query)
        columns, rows = execute(conn, q)
    except (LookupError, FileNotFoundError, sqlite3.Error) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1

    print(f"{q.number}. {q.question}\n")
    print(text_table(columns, rows, args.limit))
    print(f"\n({len(rows)} row{'s' if len(rows) != 1 else ''})")
    if args.csv:
        with open(args.csv, "w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            writer.writerow(columns)
            writer.writerows(rows)
    return 0


if __name__ == "__main__":
    sys.exit(main())
