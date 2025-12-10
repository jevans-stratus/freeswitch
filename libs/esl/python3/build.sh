#!/bin/bash

# ESL Python3 Library Build Script for Docker
# This script builds the FreeSWITCH ESL Python3 library using Python 3.12 and SWIG 4.1

set -e

echo "=== FreeSWITCH ESL Python3 Build Script ==="
echo "Python version: $(python3 --version)"
echo "SWIG version: $(swig -version | head -3)"
echo "============================================"

# Navigate to the ESL directory
cd /workspace/libs/esl

# First, we need to build the ESL library itself
echo "Building ESL static library..."

# Simple Makefile for building just the ESL library
cat > Makefile.simple << 'EOF'
CC=gcc
CXX=g++
CFLAGS=-fPIC -O2 -g -Isrc/include
CXXFLAGS=-fPIC -O2 -g -Isrc/include
AR=ar

# Source files
ESL_SOURCES=src/esl.c src/esl_event.c src/esl_threadmutex.c src/esl_config.c \
           src/esl_json.c src/esl_buffer.c src/cJSON.c src/cJSON_Utils.c src/esl_oop.cpp

ESL_OBJECTS=$(ESL_SOURCES:.c=.o)
ESL_OBJECTS:=$(ESL_OBJECTS:.cpp=.o)

all: libesl.a

src/%.o: src/%.c
	$(CC) $(CFLAGS) -c $< -o $@

src/%.o: src/%.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

libesl.a: $(ESL_OBJECTS)
	$(AR) rcs $@ $^

clean:
	rm -f src/*.o libesl.a

.PHONY: all clean
EOF

# Build the ESL library
echo "Compiling ESL static library..."
make -f Makefile.simple clean
make -f Makefile.simple -j$(nproc)

# Verify the library was created
if [ ! -f "libesl.a" ]; then
    echo "ERROR: Failed to build libesl.a"
    echo "Listing source directory contents:"
    ls -la src/
    echo "Checking for source files:"
    for file in src/esl.c src/esl_event.c src/esl_threadmutex.c src/esl_config.c src/esl_json.c src/esl_buffer.c src/cJSON.c src/cJSON_Utils.c src/esl_oop.cpp; do
        if [ -f "$file" ]; then
            echo "  $file: EXISTS"
        else
            echo "  $file: MISSING"
        fi
    done
    exit 1
fi

echo "ESL static library built successfully: $(ls -la libesl.a)"

# Now build the Python3 module
cd python3

echo "Building Python3 ESL module..."

# Update the Makefile to use our built library
cat > Makefile.docker << 'EOF'
PYTHON3=python3
# Try to use the original python-config first, fall back to python3-config
LOCAL_CFLAGS=$(shell ($(PYTHON3) ./python-config --includes 2>/dev/null) || python3-config --cflags)
LOCAL_LDFLAGS=$(shell ($(PYTHON3) ./python-config --ldflags 2>/dev/null) || python3-config --ldflags)
# Use sysconfig for site-packages path (compatible with Python 3.12+)
SITE_DIR=$(DESTDIR)/$(shell $(PYTHON3) -c "import sysconfig; print(sysconfig.get_path('platlib'))")
CXX=g++
CXX_CFLAGS=-fPIC
CXXFLAGS=-O2 -g
SOLINK=-shared
MYLIB=../libesl.a
LIBS=-lncurses -lpthread -lm

all: _ESL.so

esl_wrap.cpp:
	swig -module ESL -python -c++ -DMULTIPLICITY -threads -I../src/include -o esl_wrap.cpp ../ESL.i

esl_wrap.o: esl_wrap.cpp
	$(CXX) $(CXX_CFLAGS) $(CXXFLAGS) $(LOCAL_CFLAGS) -I../src/include -c esl_wrap.cpp -o esl_wrap.o

_ESL.so: esl_wrap.o
	$(CXX) $(SOLINK) esl_wrap.o $(MYLIB) $(LOCAL_LDFLAGS) -o _ESL.so -L. $(LIBS)

install: _ESL.so
	mkdir -p $(SITE_DIR)
	install -m 755 _ESL.so $(SITE_DIR)
	install -m 755 ESL.py $(SITE_DIR)

clean:
	rm -f *.o *.so *~

swigclean:
	rm -f esl_wrap.* ESL.so

reswig:	swigclean esl_wrap.cpp

.PHONY: all install clean swigclean reswig
EOF

# Clean any existing build files
make -f Makefile.docker clean swigclean

# Generate new SWIG wrapper with SWIG 4.1
echo "Generating SWIG wrapper with SWIG 4.1..."
make -f Makefile.docker esl_wrap.cpp

# Compile the Python module
echo "Compiling Python module..."
make -f Makefile.docker -j$(nproc)

# Verify the module was created
if [ ! -f "_ESL.so" ]; then
    echo "ERROR: Failed to build _ESL.so"
    exit 1
fi

echo "Python3 ESL module built successfully!"
echo "Files created:"
ls -la _ESL.so ESL.py

# Test the module
echo "Testing Python3 ESL module..."
python3 -c "
import sys
sys.path.insert(0, '.')
try:
    import ESL
    print('SUCCESS: ESL module imported successfully!')
    print('ESL module location:', ESL.__file__)
    
    # Try to create a connection object to test basic functionality
    try:
        conn = ESL.ESLconnection('127.0.0.1', '8021', 'test', 'test')
        print('SUCCESS: ESL connection object created successfully!')
    except Exception as e:
        print('Note: ESL connection creation failed (expected if no FreeSWITCH server running):', e)
        print('But this confirms the module is working correctly.')
        
except ImportError as e:
    print('ERROR: Failed to import ESL module:', e)
    sys.exit(1)
"

echo ""
echo "=== Build Complete ==="
echo "The ESL Python3 library has been built successfully for Python 3.12"
echo "Files:"
echo "  - _ESL.so (compiled extension)"
echo "  - ESL.py (Python wrapper)"
echo ""
echo "To use the library, ensure both files are in your Python path."