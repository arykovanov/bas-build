FROM ubuntu:24.04

# Keep the packages so build images can install this exact runtime and SDK.
COPY mako-*.deb /opt/mako-packages/
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends /opt/mako-packages/*.deb \
    && test "$(dpkg-query --show --showformat='${Version}' mako)" = "$(dpkg-query --show --showformat='${Version}' mako-dev)" \
    && test -s /usr/include/realtimelogic/lua.h \
    && mkdir -p /barracuda \
    && ln -s /usr/lib/realtimelogic/mako/mako /barracuda/mako \
    && ln -s /usr/lib/realtimelogic/mako/mako.zip /barracuda/mako.zip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /barracuda

ENTRYPOINT ["/barracuda/mako"]
