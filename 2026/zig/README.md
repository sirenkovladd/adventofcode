# Advent of Code 2026 — Zig

Ready-to-code Zig scaffold for the 2026 event. Zig 0.17.1 is the current
stable release (official download page, 2026-11-02). It is already active on
this machine via mise; .mise.toml, .zig-version, and the
.minimum_zig_version field in build.zig.zon pin 0.17.1.

AoC 2026 unlocks on December 1 at midnight EST and runs through mid-December.
The scaffold accepts days 1–25, so it works regardless of the exact last day.

## Quick start

~~~text
cd 2026/zig
make check          # zig 0.17.1 (>= 0.17.1)
zig build run       # day1.1: <input line count> / day1.2: TODO
zig build test      # unit tests in src/day1.zig
~~~

Day 1 is already scaffolded at src/day1.zig. With the sample input it prints:

~~~text
day1.1: 3
day1.2: TODO
~~~

With your personal input in ../assert/day1.local.txt it prints the real line
count instead. part1 just counts lines; part2 is a placeholder. Replace both
function bodies with the real solutions.

## Daily workflow

~~~text
export AOC_SESSION='your adventofcode.com session cookie'
./fetch-input 2               # writes ../assert/day2.local.txt
./new-day 2                   # creates src/day2.zig and updates src/main.zig
zig build run                 # prints every wired day
~~~

Or write your personal input to ../assert/dayN.local.txt yourself (it is
gitignored). build.zig prefers dayN.local.txt when present and falls back to
the committed sample dayN.txt. It already adds anonymous imports for day1 …
day25, so ./new-day only needs to create the source/sample files and add them
to src/main.zig. To rerun a downloaded input, use ./fetch-input --force N.

Committed files under 2026/assert/dayN.txt are small samples, not personal
inputs. AoC asks that puzzle text and personal inputs not be published in
public repositories, so real inputs stay in *.local.txt and are never pushed.
Never commit AOC_SESSION.

## Layout

~~~text
2026/
  assert/day1.txt          committed sample input
  assert/day1.local.txt     your personal input (gitignored, fetched via Brave)
  zig/
    .mise.toml             pin Zig 0.17.1
    .zig-version           0.17.1
    Makefile               check / run / test / new-day / fetch-input
    README.md              this file
    build.zig              prefers dayN.local.txt, falls back to dayN.txt
    build.zig.zon          package metadata, min Zig 0.17.1
    check                  version guard
    day-template.zig       copied by ./new-day
    fetch-input            ./fetch-input [--force] DAY
    new-day                ./new-day DAY
    src/main.zig           day runner
    src/day1.zig           first stub
~~~

## Writing a day

Each day file exports two functions:

~~~text
pub fn result1(input: []const u8) ?usize { ... }
pub fn result2(input: []const u8) ?usize { ... }
~~~

input is a []const u8 slice with the whole input file. Return a ?usize answer,
or null to leave TODO in the runner output. main.zig pairs each day module
with its @embedFile input and prints dayN.1 / dayN.2.

Zig 0.17.1 docs:

~~~text
https://ziglang.org/documentation/0.17.1/
https://ziglang.org/download/0.17.0/release-notes.html
~~~
