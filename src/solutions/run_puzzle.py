import pathlib

from solutions.utils.io import read_lines
from solutions.utils.load_module import load_module
from solutions.utils.paths import Paths


def run_puzzle(year: int, day: int, part_nr: int) -> None:
    path_solutions = pathlib.Path(".").absolute() / "solutions"
    path_solution = path_solutions / f"year_{year}" / f"day_{day}" / f"part_{part_nr}.py"
    module = load_module(path_solution)
    puzzle_input = read_lines(path=Paths(year=year, day=day).path_puzzle_input)
    return module.run(puzzle_input=puzzle_input)


if __name__ == "__main__":
    print(run_puzzle(year=2026, day=1, part_nr=1))
