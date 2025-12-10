# Dockerfile for building FreeSWITCH ESL Python3 library with Python 3.12 and SWIG 4.1
FROM python:3.12-bookworm

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    wget \
    pkg-config \
    libncurses5-dev \
    libncursesw5-dev \
    autotools-dev \
    autoconf \
    automake \
    libtool \
    bison \
    libpcre2-dev \
    python3-dev \
    python3-distutils \
    python3-setuptools \
    && rm -rf /var/lib/apt/lists/*

# Install distutils for Python 3.12+ compatibility
RUN python3 -m pip install --no-cache-dir setuptools

# Install SWIG 4.1.1 from source (Debian bookworm has older version)
WORKDIR /tmp
RUN wget https://github.com/swig/swig/archive/v4.1.1.tar.gz \
    && tar -xzf v4.1.1.tar.gz \
    && cd swig-4.1.1 \
    && ./autogen.sh \
    && ./configure --prefix=/usr/local \
    && make -j$(nproc) \
    && make install \
    && cd .. \
    && rm -rf swig-4.1.1 v4.1.1.tar.gz

# Verify installations
RUN python3 --version && swig -version

# Set working directory
WORKDIR /workspace

# Copy the ESL source files
COPY . .

# Set environment variables for build
ENV PYTHON3=python3
ENV CXX=g++
ENV CXX_CFLAGS="-fPIC"
ENV CXXFLAGS="-O2 -g"
ENV SOLINK="-shared"
ENV MYLIB="../../../src/.libs/libesl.a"
ENV LIBS="-lncurses -lpthread -lm"

# Build script will be run when container starts
CMD ["/bin/bash"]