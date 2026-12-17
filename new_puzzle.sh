#!/usr/bin/env bash
# Usage: ./new_puzzle.sh <year> <day>
set -euo pipefail

year=${1:?Usage: $0 <year> <day>}
day=${2:?Usage: $0 <year> <day>}
echo "The year is set to: $year"
echo "The day is set to: $day"

# For reference: https://github.com/wimglenn/advent-of-code-wim/issues/1
token=${AOC_TOKEN:-}

new_src_dir="src/solutions/year_$year/day_$day"
new_tests_dir="tests/year_$year"
new_data_dir="data/year_$year/day_$day"
new_data_tests_dir="data/tests/year_$year/day_$day"

# Add new scripts to src
if [[ ! -d $new_src_dir ]]; then
    mkdir -p "$new_src_dir"
    touch "$new_src_dir/__init__.py"
    cat > "$new_src_dir/part_1.py" <<EOF
from typing import Iterable


def run(puzzle_input: Iterable[str]) -> int:
    return -1

EOF
    cp "$new_src_dir/part_1.py" "$new_src_dir/part_2.py"
else
    echo "Source folder tree for $new_src_dir has already been created."
fi

# Add new tests
if [[ ! -d $new_tests_dir ]]; then
    mkdir -p "$new_tests_dir"
else
    echo "Tests folder tree for $new_tests_dir has already been created."
fi

for part in 1 2; do
    test_file="$new_tests_dir/test_year_${year}_day_${day}_part_${part}.py"
    if [[ -e $test_file ]]; then
        echo "$test_file already exists, not overwriting."
        continue
    fi
    cat > "$test_file" <<EOF
import pytest
from typing_extensions import Iterable

from solutions.year_$year.day_$day.part_$part import run
from solutions.utils.io import read_lines
from solutions.utils.paths import Paths


@pytest.mark.parametrize(
    "test_input, expected", [(read_lines(path=Paths(year=$year, day=$day).path_data_tests / "example_$part.txt"), None)]
)
def test_run(test_input: Iterable[str], expected: int) -> None:
    assert run(puzzle_input=test_input) == expected
EOF
done

# Add puzzle example data
if [[ ! -d $new_data_tests_dir ]]; then
    mkdir -p "$new_data_tests_dir"
    touch "$new_data_tests_dir/example_1.txt" "$new_data_tests_dir/example_2.txt"
else
    echo "Test data folder tree for $new_data_tests_dir has already been created."
fi

# Add puzzle input data
input_file="$new_data_dir/puzzle_input.txt"
if [[ -f $input_file ]]; then
    echo "Puzzle input already obtained"
    exit 0
fi

if [[ -z $token ]]; then
    echo "AOC_TOKEN is not set, cannot download puzzle input." >&2
    exit 1
fi

mkdir -p "$new_data_dir"
url="https://adventofcode.com/$year/day/$day/input"

# Without a session cookie, an available puzzle input returns 400
status_code=$(curl -s --head -o /dev/null -w '%{http_code}' "$url") || true

if [[ $status_code == 400 ]]; then
    curl -sS --fail "$url" -H "Cookie: session=$token" -o "$input_file"
else
    echo "Status code is: $status_code."
fi
