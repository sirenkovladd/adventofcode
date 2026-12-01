# Advent of Code 2026 — Zeek

Ready-to-code scaffold for the 2026 event. Zeek 9.0.1 is the current LTS
(official Get Zeek page, 2026-10-26; Homebrew stable 9.0.1). It is already
installed on this machine; .zeek-version records the minimum version and
Brewfile reproduces the install.

AoC 2026 unlocks on December 1 at midnight EST and runs through mid-December.
The runner accepts days 1–25, so it works regardless of the exact last day.

## Quick start

~~~text
cd 2026/zeek
make check                    # zeek 9.0.1 (>= 9.0.1)
make test                     # ok: ./run 1 tests/day1.txt
./run 1                       # needs ../assert/day1.txt
~~~

Day 1 is already scaffolded at src/day1.zeek. Its stub prints:

~~~text
day 1
part1: 3
part2: TODO
~~~

That part1 is just the line count of the input, and part2 is a placeholder.
Replace both function bodies with the real solutions.

## Daily workflow

~~~text
export AOC_SESSION='your adventofcode.com session cookie'
./fetch-input 2               # writes ../assert/day2.txt
./new-day 2                   # creates src/day2.zeek from day-template.zeek
./run 2                       # prints day 2 / part1 / part2
~~~

Or paste your input into ../assert/dayN.txt yourself and run ./run N.
Inputs under 2026/assert/day*.txt are gitignored: AoC asks that puzzle inputs
not be committed to public repositories. Never commit AOC_SESSION.

To rerun a downloaded input, use ./fetch-input --force N. To run against a
different file (for example the puzzle example), pass it as the second
argument:

~~~text
./run 1 tests/day1.txt
~~~

## Layout

~~~text
2026/
  assert/                  personal puzzle inputs (gitignored)
  zeek/
    .zeek-version          9.0.1
    Brewfile               brew "zeek"
    Makefile               check / run / test / new-day / fetch-input
    README.md              this file
    day-template.zeek      copied by ./new-day
    runner.zeek            reads input lines, calls AOC::part1/part2, exits
    run                    ./run DAY [INPUT]
    new-day                ./new-day DAY
    fetch-input            ./fetch-input [--force] DAY
    test                   smoke test
    src/day1.zeek          first stub
    tests/day1.txt         three-line smoke-test input
    tests/day1.expected    expected smoke-test output
~~~

## Writing a day

Each day file lives in module AOC and exports two functions:

~~~text
module AOC;

export {
    global part1: function(lines: vector of string): string;
    global part2: function(lines: vector of string): string;
}

function part1(lines: vector of string): string
    {
    return cat(|lines|);
    }

function part2(lines: vector of string): string
    {
    return "TODO";
    }
~~~

lines is a vector of string, one entry per input line, in file order, with the
newline removed. Use cat() to convert a count/int/double answer to a string.
Useful built-ins include to_int(), to_count(), to_double(), split_string(),
fmt(), vector, table, and set. See the Zeek 9.0.1 docs:

~~~text
https://docs.zeek.org/en/v9.0.1/
https://docs.zeek.org/en/v9.0.1/frameworks/input.html
~~~

The runner uses zeek -b (bare mode) plus the Input framework's RAW reader, so
no pcap or network capture is involved. It waits for Input::end_of_data,
prints both answers, then exits cleanly with exit(0).
