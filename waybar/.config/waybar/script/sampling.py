"""Shared Linux CPU and memory sampling."""

from pathlib import Path


def cpu_ticks() -> tuple[int, int]:
    fields = Path("/proc/stat").read_text().splitlines()[0].split()

    if fields[0] != "cpu" or len(fields) < 9:
        raise ValueError("Invalid CPU statistics")

    counters = list(map(int, fields[1:9]))
    return sum(counters), counters[3] + counters[4]


def cpu_usage(
    before: tuple[int, int],
    after: tuple[int, int],
) -> int:
    total = after[0] - before[0]
    idle = after[1] - before[1]

    if total <= 0:
        return 0

    return max(0, min(100, round(100 * (total - idle) / total)))


def memory_info() -> dict[str, int]:
    fields = {}

    for line in Path("/proc/meminfo").read_text().splitlines():
        key, _, value = line.partition(":")

        if key in {"MemAvailable", "MemTotal"}:
            fields[key] = int(value.split()[0])

    total = fields.get("MemTotal", 0)
    available = fields.get("MemAvailable", -1)

    if total <= 0 or not 0 <= available <= total:
        raise ValueError("Invalid memory statistics")

    return fields


def ram_usage() -> int:
    data = memory_info()
    return round(100 * (1 - data["MemAvailable"] / data["MemTotal"]))
