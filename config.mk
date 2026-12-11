# config.mk — shared toolchain and paths for the abi-ffi repository.
#
# Every Makefile in the repo includes this file. ROOT is derived from this
# file's own location, so it resolves correctly no matter which subdirectory
# make is run from (each Makefile is invoked via `make -C <dir>`).

NIM      ?= nim
CC       ?= gcc
LUAJIT   ?= luajit
PY       ?= python3

ROOT     := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
BUILD    := $(ROOT)/build
INC      := $(ROOT)/include
NIMLIB   := $(ROOT)/nimlib
LIBNAME  := abi
LIB      := $(BUILD)/lib$(LIBNAME).so

CFLAGS   ?= -std=c11 -Wall -Wextra -O2 -fPIC
LDFLAGS  := -L$(BUILD) -l$(LIBNAME) -Wl,-rpath,$(BUILD)
RUNENV   := LD_LIBRARY_PATH=$(BUILD)
