# Top-level Makefile for abi-ffi.

include config.mk

.PHONY: build lib generated-c test clean

build: lib

lib:
	$(MAKE) -C nimlib all

generated-c:
	$(MAKE) -C nimlib generated-c

test: lib
	bash scripts/test_all.sh

clean:
	$(MAKE) -C nimlib clean
	rm -rf cases/*/build
