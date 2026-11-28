# Counted Out Football build
#
#   make          browser build (WebAssembly) into dist/
#   make native   console build with the system C++ compiler
#   make serve    serve dist/ at http://localhost:8000
#   make clean    remove build output
#
# The browser build needs Emscripten on PATH (source emsdk_env.sh first).
#
# Recipe lines start with ">" instead of a tab, so this file still works
# after being copied and pasted (tabs often turn into spaces).
.RECIPEPREFIX := >

SRC      := src/main.cpp
DIST     := dist

EMXX     ?= em++
CXX      ?= g++
CXXSTD   := -std=c++17
WARNINGS := -Wall -Wextra -Wpedantic

# Emscripten settings
#   -lembind                 C++ classes exposed to JS via EMSCRIPTEN_BINDINGS
#   MODULARIZE + EXPORT_ES6  game.js exports a factory: import createGameModule from './game.js'
#   INVOKE_RUN=0             don't run main(); the console game stays native-only
#   ENVIRONMENT=web          browser-only glue code (smaller output)
#   FILESYSTEM=0             no virtual file system needed
EMFLAGS := -O2 -lembind -sMODULARIZE=1 -sEXPORT_ES6=1 -sEXPORT_NAME=createGameModule
EMFLAGS += -sINVOKE_RUN=0 -sENVIRONMENT=web -sFILESYSTEM=0 -sALLOW_MEMORY_GROWTH=0

.PHONY: all web native serve clean

all: web

web: $(DIST)/game.js $(DIST)/index.html $(DIST)/style.css $(DIST)/app.js

$(DIST)/game.js: $(SRC) | $(DIST)
> $(EMXX) $(CXXSTD) $(WARNINGS) $(EMFLAGS) $(SRC) -o $@

$(DIST)/%: web/% | $(DIST)
> cp $< $@

$(DIST):
> mkdir -p $(DIST)

native: counted_out_football

counted_out_football: $(SRC)
> $(CXX) $(CXXSTD) $(WARNINGS) -O2 $(SRC) -o $@

serve: web
> python3 -m http.server 8000 --directory $(DIST)

clean:
> rm -rf $(DIST) counted_out_football
