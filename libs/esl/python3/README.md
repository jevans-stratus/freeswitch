# FreeSWITCH ESL Python3 Library Build Guide

This directory contains a complete Docker-based solution for building the FreeSWITCH ESL (Event Socket Library) Python3 library with Python 3.12 and SWIG 4.1.

## Overview

The FreeSWITCH ESL library provides a Python interface to interact with FreeSWITCH through the Event Socket interface. This build system addresses compatibility issues by using the correct SWIG version (4.1) and targeting Python 3.12.

## Files

- **`Dockerfile`** - Docker image definition with Python 3.12, SWIG 4.1, and build tools
- **`build.sh`** - Main build script that runs inside the container
- **`docker-build.sh`** - Wrapper script to build and run everything with Docker
- **`README.md`** - This documentation

## Requirements

- Docker installed and running
- Sufficient disk space for the Docker image (~500MB)

## Quick Start

To build the ESL Python3 library:

### Single Architecture
```bash
cd /path/to/freeswitch/libs/esl/python3
./docker-build.sh
```

### Multiple Architectures
```bash
# Build for x86_64 (Intel/AMD servers)
./docker-build-multiarch.sh linux/amd64

# Build for ARM64 (Apple Silicon/ARM servers)  
./docker-build-multiarch.sh linux/arm64

# Or build both at once
./build-all-architectures.sh
```

This will:
1. Build a Docker image with Python 3.12 and SWIG 4.1
2. Compile the ESL static library
3. Generate new SWIG wrapper code with SWIG 4.1
4. Build the Python extension module
5. Copy the built files to `build_output/`

## Build Output

After a successful build, you'll find these files in `build_output/`:

- **`_ESL.so`** - The compiled Python extension module
- **`ESL.py`** - The Python wrapper module

## Testing the Build

To test the built library:

```bash
cd build_output
python3 -c "import ESL; print('ESL module imported successfully!')"
```

## Installation

### Local Installation (for testing)
```bash
# Add to your Python path
export PYTHONPATH=/path/to/build_output:$PYTHONPATH
python3 -c "import ESL"
```

### System-wide Installation
```bash
# Copy to Python site-packages
sudo cp build_output/_ESL.so build_output/ESL.py $(python3 -c "import sysconfig; print(sysconfig.get_path('platlib'))")
```

### Virtual Environment Installation
```bash
# In your virtual environment
cp build_output/_ESL.so build_output/ESL.py $VIRTUAL_ENV/lib/python3.12/site-packages/
```

## Usage Example

```python
import ESL

# Connect to FreeSWITCH
con = ESL.ESLconnection("127.0.0.1", "8021", "ClueCon")

# Check if connected
if con.connected():
    # Send API command
    e = con.api("status")
    print(e.getBody())
    
    # Subscribe to events
    con.events("plain", "all")
    
    # Receive events
    while True:
        e = con.recvEvent()
        if e:
            print(f"Event: {e.getType()}")
```

## Build Details

### Dependencies Built

- **ESL Static Library** (`libesl.a`) - Core ESL functionality in C/C++
- **SWIG Wrapper** - Auto-generated C++ wrapper for Python binding
- **Python Extension** - Compiled shared library for Python import

### SWIG Configuration

The build uses SWIG 4.1 with these options:
- `-module ESL` - Module name
- `-classic` - Use classic SWIG behavior  
- `-python` - Generate Python bindings
- `-c++` - Input is C++
- `-DMULTIPLICITY` - Thread-safe Python
- `-threads` - Thread support

### Compiler Flags

- **C++ Flags**: `-fPIC -O2 -g` (Position independent code, optimized, debug info)
- **Includes**: ESL headers, Python headers
- **Libraries**: `-lncurses -lpthread -lm` (ncurses, pthread, math)

## Troubleshooting

### Common Issues

1. **Docker not running**
   ```
   Error: Cannot connect to Docker daemon
   ```
   Solution: Start Docker service

2. **Permission denied on scripts**
   ```
   Permission denied: ./docker-build.sh
   ```
   Solution: `chmod +x *.sh`

3. **Python import errors**
   ```
   ImportError: dynamic module does not define module export function
   ```
   Solution: Verify Python version matches (3.12) and rebuild

4. **Missing dependencies in Docker**
   ```
   Error: Package not found
   ```
   Solution: Check Dockerfile package list, rebuild image

### Debugging Build Issues

To debug inside the container:

```bash
# Build image only
docker build -t freeswitch-esl-python3 -f Dockerfile ../../..

# Run interactive session
docker run -it --rm freeswitch-esl-python3 bash

# Inside container
cd /workspace/libs/esl/python3
./build.sh
```

### Log Files

Build logs are shown in real-time. For verbose output, modify `build.sh`:

```bash
# Add verbose flags
make -f Makefile.docker -j$(nproc) VERBOSE=1
```

## Architecture Support

This build system supports:
- **x86_64** (Intel/AMD 64-bit) - `linux/amd64`
- **ARM64** (Apple Silicon, ARM servers) - `linux/arm64`

The multi-architecture build system uses Docker buildx to create native binaries for each target platform.

### Build Outputs
- **Single arch**: `build_output/` 
- **x86_64**: `build_output_amd64/`
- **ARM64**: `build_output_arm64/`

## Version Compatibility

- **Python**: 3.12.x (tested)
- **SWIG**: 4.1.1 (required for FreeSWITCH)
- **GCC**: 11+ (C++14 support required)
- **Docker**: 20+ (BuildKit support)

## Advanced Usage

### Custom Python Version

To use a different Python version, modify the Dockerfile:

```dockerfile
FROM python:3.11-bookworm  # Change version here
```

### Custom SWIG Options

Modify the SWIG command in `build.sh`:

```bash
swig -module ESL -classic -python -c++ -DMULTIPLICITY -threads \
     -your-custom-options \
     -I../src/include -o esl_wrap.cpp ../ESL.i
```

### Cross-compilation

For cross-compilation, use multi-arch Docker:

```bash
docker buildx build --platform linux/arm64 -t freeswitch-esl-python3:arm64 .
```

## Contributing

When making changes:

1. Test on both x86_64 and ARM64 if possible
2. Verify Python import works after build
3. Run the example code to test functionality
4. Update this README if adding new features

## License

This build system follows the FreeSWITCH license. The ESL library itself is licensed under the FreeSWITCH license terms.