# Ubuntu build runner

The `Build Mako` workflow publishes a Mako image containing the runtime,
headers, static library, pkg-config metadata, and matching Debian packages.
It then calls `build-ubuntu-image.yml` to build this Actions runner image from
those packages. No Mako source checkout or release download is needed.

The runner includes native build and Debian packaging tools, Node.js,
Playwright Chromium, Lua/LuaRocks/luacheck, Sphinx, AWS CLI, and ESP-IDF/QEMU.
Mako is installed after the toolchains so Mako updates can reuse their cache.

Images are published under the configured registry/project as
`ubuntu-build:<VERSION_BUILD>`. The repository-root `VERSION_BUILD` supplies
both the runner image tag and the Mako package build number; update that
single file for a new build version.

For a local build and push, run from this directory with a Mako image built
by the updated workflow (older runtime-only images do not contain the SDK):

```sh
MAKO_IMAGE=registry.example.com/project/mako:4.3.123 ./build.sh
```

The registry credentials used locally must allow pulling the Mako image and
pushing the runner image. The first build still downloads the ESP-IDF tools;
the workflow stores reusable layers in the registry's `ubuntu-build-cache`.

