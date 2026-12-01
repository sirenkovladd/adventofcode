ZIG_MIN := $(shell cat .zig-version)
DAY ?= 1

.PHONY: help check run test new-day fetch-input

help:
	@echo "Advent of Code 2026 — Zig (min $(ZIG_MIN))"
	@echo "  make check                verify Zig >= $(ZIG_MIN)"
	@echo "  make run                  zig build run"
	@echo "  make test                 zig build test --summary all"
	@echo "  make new-day DAY=2        scaffold a new day"
	@echo "  make fetch-input DAY=1    download input (needs AOC_SESSION)"

check:
	./check

run:
	zig build run

test:
	zig build test --summary all

new-day:
	./new-day $(DAY)

fetch-input:
	./fetch-input $(DAY)
