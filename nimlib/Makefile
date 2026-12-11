# Build the Nim library into build/libabi.so, and optionally emit the
# transcompiled C (--compileOnly) into build/generated_c/ for inspection.

include ../config.mk

NIMFLAGS := --app:lib --nimcache:$(BUILD)/nimcache
SRC := src/libabi.nim

.PHONY: all generated-c clean

all: $(LIB)

$(LIB): $(SRC)
	@mkdir -p $(BUILD)
	$(NIM) c $(NIMFLAGS) -o:$(LIB) $(SRC)

generated-c: $(SRC)
	@mkdir -p $(BUILD)/generated_c
	$(NIM) c --app:lib --compileOnly --nimcache:$(BUILD)/generated_c $(SRC)
	@echo "transcompiled C written to $(BUILD)/generated_c"

clean:
	rm -rf $(BUILD)
