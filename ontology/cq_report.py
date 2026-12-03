"""Run the Datalog knowledge base and report the competency-question answers.

Produces, in ontology/results/:
  - cq_answers.csv        one row per answer, grouped by competency question
  - cq_answer_counts.png  bar chart of the number of answers per question

Usage (from the repository root):
    uv run python ontology/cq_report.py
"""

import csv
import re
from pathlib import Path

import clingo
import matplotlib

matplotlib.use("Agg")  # render to file, no window needed
import matplotlib.pyplot as plt

ONTOLOGY_DIR = Path(__file__).resolve().parent
DATALOG_DIR = ONTOLOGY_DIR / "datalog"
RESULTS_DIR = ONTOLOGY_DIR / "results"
PROGRAM_FILES = ["world.lp", "story.lp", "rules.lp", "queries.lp"]

# Answer predicates are named like "cq7_altered"; the number identifies the question.
CQ_PREDICATE_PATTERN = re.compile(r"^cq(\d+)_")
# Questions are documented in queries.lp as comments like "% CQ3: Where should ...?"
CQ_COMMENT_PATTERN = re.compile(r"^%\s*CQ(\d+):\s*(.+)$")

BAR_COLOR = "#257de0"
TEXT_PRIMARY = "#191919"
TEXT_SECONDARY = "#666666"
GRID_COLOR = "#e5e5e5"


def read_question_texts() -> dict[int, str]:
    """Map each competency-question number to its wording in queries.lp."""
    questions = {}
    for line in (DATALOG_DIR / "queries.lp").read_text().splitlines():
        match = CQ_COMMENT_PATTERN.match(line.strip())
        if match:
            questions[int(match.group(1))] = match.group(2)
    return questions


def solve_knowledge_base() -> list[clingo.Symbol]:
    """Ground and solve the program; return the shown atoms of the single model."""
    control = clingo.Control()
    for file_name in PROGRAM_FILES:
        control.load(str(DATALOG_DIR / file_name))
    control.ground([("base", [])])

    shown_atoms = []

    def collect_model(model: clingo.Model) -> None:
        shown_atoms.extend(model.symbols(shown=True))

    control.solve(on_model=collect_model)
    return shown_atoms


def group_answers_by_question(atoms: list[clingo.Symbol]) -> dict[int, list[clingo.Symbol]]:
    answers_by_question: dict[int, list[clingo.Symbol]] = {}
    for atom in atoms:
        match = CQ_PREDICATE_PATTERN.match(atom.name)
        if match is None:
            continue  # e.g. violation/2, which is not a competency question
        question_number = int(match.group(1))
        answers_by_question.setdefault(question_number, []).append(atom)
    return answers_by_question


def write_csv(
    questions: dict[int, str],
    answers_by_question: dict[int, list[clingo.Symbol]],
    csv_path: Path,
) -> None:
    all_atoms = [atom for atoms in answers_by_question.values() for atom in atoms]
    max_arity = max((len(atom.arguments) for atom in all_atoms), default=0)
    argument_columns = [f"arg{index}" for index in range(1, max_arity + 1)]

    with csv_path.open("w", newline="") as csv_file:
        writer = csv.writer(csv_file)
        writer.writerow(["question", "question_text", "predicate", *argument_columns])
        for question_number in sorted(questions):
            atoms = sorted(answers_by_question.get(question_number, []), key=str)
            for atom in atoms:
                arguments = [str(argument) for argument in atom.arguments]
                padding = [""] * (max_arity - len(arguments))
                writer.writerow(
                    [f"CQ{question_number}", questions[question_number], atom.name, *arguments, *padding]
                )


def plot_answer_counts(
    questions: dict[int, str],
    answers_by_question: dict[int, list[clingo.Symbol]],
    chart_path: Path,
) -> None:
    question_numbers = sorted(questions)
    labels = [f"CQ{number}" for number in question_numbers]
    counts = [len(answers_by_question.get(number, [])) for number in question_numbers]

    figure, axes = plt.subplots(figsize=(10, 5))
    bars = axes.bar(labels, counts, width=0.5, color=BAR_COLOR, zorder=2)
    axes.bar_label(bars, padding=3, color=TEXT_PRIMARY, fontsize=9)

    axes.set_title("Number of answers per competency question", color=TEXT_PRIMARY, loc="left")
    axes.set_ylabel("Answers", color=TEXT_SECONDARY)
    axes.tick_params(colors=TEXT_SECONDARY, length=0)
    axes.grid(axis="y", color=GRID_COLOR, linewidth=1, zorder=0)
    for side in ("top", "right", "left"):
        axes.spines[side].set_visible(False)
    axes.spines["bottom"].set_color(GRID_COLOR)

    figure.tight_layout()
    figure.savefig(chart_path, dpi=150)
    plt.close(figure)


def main() -> None:
    RESULTS_DIR.mkdir(exist_ok=True)
    questions = read_question_texts()
    answers_by_question = group_answers_by_question(solve_knowledge_base())

    csv_path = RESULTS_DIR / "cq_answers.csv"
    chart_path = RESULTS_DIR / "cq_answer_counts.png"
    write_csv(questions, answers_by_question, csv_path)
    plot_answer_counts(questions, answers_by_question, chart_path)

    for question_number in sorted(questions):
        answer_count = len(answers_by_question.get(question_number, []))
        print(f"CQ{question_number:<3} {answer_count:>4} answers")
    print(f"Wrote {csv_path.relative_to(ONTOLOGY_DIR.parent)} and {chart_path.relative_to(ONTOLOGY_DIR.parent)}")


if __name__ == "__main__":
    main()
