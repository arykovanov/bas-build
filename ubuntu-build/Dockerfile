ARG MAKO_IMAGE
FROM ${MAKO_IMAGE} AS mako

FROM ghcr.io/actions/actions-runner:latest

RUN sudo apt-get update \
    && sudo apt-get install -y \
        build-essential \
        binutils \
        bison \
        bzip2 \
        ca-certificates \
        ccache \
        curl \
        dfu-util \
        flex \
        git \
        gperf \
        docker.io \
        dpkg-dev \
        gzip \
        libffi-dev \
        libgcrypt20 \
        libglib2.0-0 \
        libncurses-dev \
        libpixman-1-0 \
        libreadline-dev \
        libsdl2-2.0-0 \
        libslirp0 \
        libssl-dev \
        libusb-1.0-0-dev \
        lintian \
        ninja-build \
        pkg-config \
        unzip \
        wget \
        zip \
        openssh-client \
        openssl \
        tar \
        xz-utils \
        gettext \
        python3 \
        python3-pip \
        python3-venv \
        python3-sphinx \
        sphinx-intl \
        python3-sphinx-rtd-theme \
    && sudo rm -rf /var/lib/apt/lists/*

# Keep these pins aligned with OPC-UA/doc/requirements.txt.
COPY opcua-doc-requirements.txt /tmp/opcua-doc-requirements.txt
RUN sudo install -d -o "$(id -u)" -g "$(id -g)" /opt/opcua-doc \
    && python3 -m venv /opt/opcua-doc \
    && /opt/opcua-doc/bin/python -m pip install --no-cache-dir -r /tmp/opcua-doc-requirements.txt \
    && sudo ln -sf /opt/opcua-doc/bin/sphinx-build /usr/local/bin/sphinx-build \
    && sudo rm /tmp/opcua-doc-requirements.txt \
    && sphinx-build --version

RUN  cd /tmp \
     && curl -o- https://nodejs.org/dist/v22.12.0/node-v22.12.0-linux-x64.tar.xz | tar -xJ \
     && cd node-v22.12.0-linux-x64 && sudo cp -rvf bin include lib share /usr/ \
     && rm -rf /tmp/node* \
     && echo "npm version: $(npm --version)" \
     && echo "node version: $(node --version)"

# Keep this version aligned with @playwright/test in the OPC-UA workspaces.
ARG PLAYWRIGHT_VERSION=1.61.1
ENV PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright \
    PLAYWRIGHT_DOWNLOAD_CONNECTION_TIMEOUT=120000
RUN sudo install -d -o "$(id -u)" -g "$(id -g)" "$PLAYWRIGHT_BROWSERS_PATH" \
    && npx --yes "playwright@${PLAYWRIGHT_VERSION}" install --with-deps chromium \
    && sudo rm -rf /var/lib/apt/lists/*

RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "/tmp/awscliv2.zip" && \
    unzip /tmp/awscliv2.zip -d /tmp && \
    sudo /tmp/aws/install && \
    rm -rf /tmp/awscliv2.zip /tmp/aws && \
    echo "aws version: $(aws --version)"

RUN cd /tmp \
    && curl -L -R -O https://www.lua.org/ftp/lua-5.5.0.tar.gz \
    && tar zxf lua-5.5.0.tar.gz \
    && cd lua-5.5.0 \
    && make all test \
    && sudo make install \
    && cd /tmp \
    && rm -rf lua-5.5.0 lua-5.5.0.tar.gz \
    && echo "lua version: $(lua -v)"

RUN cd /tmp \
    && curl -L -R -O https://luarocks.org/releases/luarocks-3.13.0.tar.gz \
    && tar zxf luarocks-3.13.0.tar.gz \
    && cd luarocks-3.13.0 \
    && ./configure --lua-version=5.5 --with-lua=/usr/local \
    && make \
    && sudo make install \
    && cd /tmp \
    && rm -rf luarocks-3.13.0 luarocks-3.13.0.tar.gz \
    && echo "luarocks version: $(luarocks --version)"

RUN sudo luarocks install --server=https://luarocks.org/manifests/lunarmodules luacheck \
    && echo "luacheck version: $(luacheck --version)"

# Match the paths used by OPC-UA's ESP32 autotest workflow.
ENV IDF_PATH=/opt/esp-idf \
    IDF_TOOLS_PATH=/opt/esp-tools

# Install as the runner user so the SDK and Python environment remain writable.
RUN sudo install -d -o "$(id -u)" -g "$(id -g)" "$IDF_PATH" "$IDF_TOOLS_PATH" \
    && git clone --branch v6.1 --depth 1 --recursive --shallow-submodules \
        https://github.com/espressif/esp-idf.git "$IDF_PATH" \
    && test "$(git -C "$IDF_PATH" rev-parse HEAD)" = "fff9895c82d744c7237be8847347bdd1b07c6643" \
    && "$IDF_PATH/install.sh" esp32s3 \
    && python3 "$IDF_PATH/tools/idf_tools.py" install cmake qemu-xtensa \
    && rm -rf "$IDF_TOOLS_PATH/dist" \
    && bash -c 'source "$IDF_PATH/export.sh" && idf.py --version && qemu-system-xtensa --version'

# Install Mako last so runtime/SDK updates reuse the toolchain layers.
COPY --from=mako /opt/mako-packages/ /tmp/mako-packages/
RUN sudo apt-get update \
    && sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y /tmp/mako-packages/*.deb \
    && test "$(dpkg-query --show --showformat='${Version}' mako)" = "$(dpkg-query --show --showformat='${Version}' mako-dev)" \
    && test -s "$(pkg-config --variable=includedir mako)/lua.h" \
    && sudo rm -rf /tmp/mako-packages /var/lib/apt/lists/*

