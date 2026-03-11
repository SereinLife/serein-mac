.PHONY: build clean check

build:
	swift build

clean:
	swift package clean

check:
	swift build 2>&1 | head -50
