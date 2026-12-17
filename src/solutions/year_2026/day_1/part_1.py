import math
from typing import Iterable, Counter


def run(puzzle_input: Iterable[str]) -> int:

    numbers = [int(x) for x in puzzle_input]

    counts = Counter(numbers)
    top_three_counts = list(reversed(sorted(counts.values())))[:3]

    top_three_most_common = [key for key, count in counts.items() if count in top_three_counts]
    return math.prod(top_three_most_common)
