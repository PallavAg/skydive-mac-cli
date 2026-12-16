SHELL := /bin/sh
PREFIX ?= $(HOME)/.local
NAME := skydive-mac-cli
BINDIR ?= $(PREFIX)/bin
ARCH := $(shell uname -m)
FLAGS := -swift-version 5 -O
SRC := $(wildcard Sources/*.swift)
.PHONY: all test check live install universal
all: build/$(NAME)

build bin:
	mkdir -p $@

build/$(NAME): $(SRC) | build
	xcrun swiftc $(FLAGS) -target $(ARCH)-apple-macosx14.0 $(SRC) -o $@

build/$(NAME)-%: $(SRC) | build
	xcrun swiftc $(FLAGS) -target $*-apple-macosx14.0 $(SRC) -o $@

universal: bin/$(NAME)

bin/$(NAME): build/$(NAME)-arm64 build/$(NAME)-x86_64 | bin
	xcrun lipo -create $^ -output $@
	codesign --force --sign - --identifier io.github.pallavag.$(NAME) $@
	codesign --verify --strict --all-architectures $@

test: build/$(NAME)
	/bin/sh tests/cli.sh $<

check: build/$(NAME)
	$< --check

live: build/$(NAME)
	$< --setup
	$< --timing --demo
	$< --timing --panel --demo

install: build/$(NAME)
	install -d "$(DESTDIR)$(BINDIR)"
	install -m 755 $< "$(DESTDIR)$(BINDIR)/$(NAME)"

.PHONY: test-package desktop
test-package: universal
	/bin/sh tests/package.sh
	/bin/sh tests/launcher.sh

desktop: build/$(NAME)
	/bin/sh tests/desktop.sh
