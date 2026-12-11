# mk/common.mk — shared build/run recipes for each case.
#
# A case directory is expected to contain:
#   c/main.c       C consumer (compiled against include/abi.h)
#   luajit/test.lua  LuaJIT FFI consumer
#   ctypes/test.py   Python ctypes consumer
#
# The case's own Makefile just does:
#   include ../../config.mk
#   include $(ROOT)/mk/common.mk

C_BIN := build/c_consumer

.PHONY: build run run-c run-luajit run-ctypes clean

build: $(C_BIN)

$(C_BIN): c/main.c $(INC)/abi.h
	@mkdir -p build
	@$(CC) $(CFLAGS) -I$(INC) c/main.c $(LDFLAGS) -o $@

run: run-c run-luajit run-ctypes

run-c: $(C_BIN)
	@$(RUNENV) $(C_BIN)

run-luajit:
	@$(RUNENV) $(LUAJIT) luajit/test.lua

run-ctypes:
	@$(RUNENV) $(PY) ctypes/test.py

clean:
	rm -rf build
