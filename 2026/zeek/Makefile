ZEEK_MIN := $(shell cat .zeek-version)
DAY ?= 1
INPUT ?=

.PHONY: help check run test new-day fetch-input

help:
	@echo "Advent of Code 2026 — Zeek (min $(ZEEK_MIN))"
	@echo "  make check                    verify Zeek >= $(ZEEK_MIN)"
	@echo "  make run DAY=1 [INPUT=path]   run a day"
	@echo "  make test                     run the day-1 smoke test"
	@echo "  make new-day DAY=2            scaffold a new day"
	@echo "  make fetch-input DAY=1        download input (needs AOC_SESSION)"

check:
	./run --check

run:
	./run $(DAY) $(if $(INPUT),"$(INPUT)")

test:
	./test

new-day:
	./new-day $(DAY)

fetch-input:
	./fetch-input $(DAY)
