@load base/frameworks/input

# Without this, Zeek exits before the Input framework has delivered any lines.
redef exit_only_after_terminate = T;

module AOC_RUNNER;

type Line: record {
    s: string;
};

global lines: vector of string = vector();

event line(description: Input::EventDescription, tpe: Input::Event, s: string)
    {
    lines += s;
    }

event Input::end_of_data(name: string, source: string)
    {
    if ( name != "aoc-input" )
        return;

    print fmt("day %s", getenv("AOC_DAY"));
    print fmt("part1: %s", AOC::part1(lines));
    print fmt("part2: %s", AOC::part2(lines));
    Input::remove("aoc-input");
    exit(0);
    }

event zeek_init()
    {
    local input = getenv("AOC_INPUT");
    if ( input == "" )
        {
        print "AOC_INPUT is not set";
        exit(1);
        }

    Input::add_event([$source=input, $reader=Input::READER_RAW,
                      $name="aoc-input", $fields=Line, $ev=line,
                      $want_record=F]);
    }
