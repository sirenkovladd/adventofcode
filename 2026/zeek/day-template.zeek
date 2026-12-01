# Advent of Code 2026 — Day __DAY__ (Zeek)
module AOC;

export {
    global part1: function(lines: vector of string): string;
    global part2: function(lines: vector of string): string;
}

# lines contains every line of ../assert/day__DAY__.txt, in order, with no
# trailing newline. Replace these two bodies with your solution.
#
# Numbers/strings: use cat() to turn a numeric answer into a string.
# Example:
#   local total: int = 0;
#   for ( _, line in lines )
#       total += to_int(line);
#   return cat(total);

function part1(lines: vector of string): string
    {
    return cat(|lines|);
    }

function part2(lines: vector of string): string
    {
    return "TODO";
    }
