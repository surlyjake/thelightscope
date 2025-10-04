FROM python:3
# Install required tools
# RUN apt-get update
# RUN apt-get install -y dpkg-dev lintian python3-pip
# Use the official Python image as the base
FROM python:3

# Install libpcap development files and runtime libraries
RUN apt-get update && \
    apt-get install -y libpcap-dev libpcap-dev && \
    rm -rf /var/lib/apt/lists/*

# Install the Python package
# RUN pip install python-libpcap

# Install Python dependencies for signing
# RUN pip3 install cryptography psutil
# RUN pip3 install packaging

WORKDIR /app

COPY lightscope/* /app/
COPY pyproject.toml /app/

RUN python3 -m pip install --upgrade .
CMD ./lightscope.py