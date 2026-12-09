# runner-ubuntu-24.04 (full)

Full runner image for ARC `gha-runner-scale-set`, label `tempus-ubuntu-24.04-4core`.

## Contents

| Component                     | Version                                                                                                                                                                    | Source (verify before bumping)                                                        |
| ----------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| Base                          | Ubuntu 24.04 (noble), pinned by digest `sha256:168a88cc…`                                                                                                                  | hub.docker.com/\_/ubuntu — bump digest on weekly rebuild                              |
| Actions runner                | `2.338.2` (ARG `RUNNER_VERSION`)                                                                                                                                           | github.com/actions/runner/releases                                                    |
| Node.js                       | LTS, major `22` (ARG `NODE_MAJOR`)                                                                                                                                         | nodejs.org/en/about/previous-releases                                                 |
| Python (system)               | 3.12 (system on 24.04) + `pip`, `venv`, dev headers (`python3-dev`)                                                                                                        | packages.ubuntu.com                                                                   |
| Python (toolcache, prebake)   | `3.10.22`, `3.11.18`, `3.12.16`, `3.13.18`, `3.14.11`, `3.15.3` in `/opt/hostedtoolcache/Python/<v>/x64` (ARG `PYTHON_31x`)                                                | actions/python-versions `versions-manifest.json` — same builds `setup-python` fetches |
| Go (toolcache, prebake)       | `1.25.14`, `1.26.12`, `1.27.5` (1.25 / 1.26 / 1.27) in `/opt/hostedtoolcache/go/<v>/x64` (ARG `GO_125`/`GO_126`/`GO_127`)                                                  | go.dev/dl — SHA256 from `?mode=json&include=all`; `setup-go` layout (cache hit)       |
| Rust (rustup)                 | toolchain `1.100.1` (rustup `1.29.3`), default profile = rustc+cargo+rust-std+rustfmt+clippy; default homes `~/.rustup` / `~/.cargo` (ARG `RUST_VERSION`/`RUSTUP_VERSION`) | static.rust-lang.org — pinned `rustup-init` + SHA256                                  |
| pipx                          | `1.16.7`, pinned via `pip` (ARG `PIPX_VERSION`) — isolated installs of Python CLI tools                                                                                    | PyPI                                                                                  |
| CMake / Git LFS               | `3.31.12` (+ `4.5.1` as `cmake4`) / `3.8.1` — pinned binaries + SHA256 (ARG `CMAKE_VERSION`/`CMAKE4_VERSION`/`GITLFS_VERSION`)                                             | github.com/Kitware/CMake, github.com/git-lfs/git-lfs releases                         |
| yq (mikefarah)                | `4.54.3` — pinned binary + SHA256 (ARG `YQ_VERSION`)                                                                                                                       | github.com/mikefarah/yq releases                                                      |
| GitHub CLI (`gh`)             | from the cli.github.com repo (workflows commonly call `gh`)                                                                                                                | cli.github.com                                                                        |
| Docker CLI + buildx + compose | from the download.docker.com repo                                                                                                                                          | docs.docker.com                                                                       |
| Base tools                    | see `packages.txt` (incl. `zstd` — speeds up `actions/cache`)                                                                                                              | —                                                                                     |

The table above lists the core pinned components; the **full toolset at parity with GitHub-hosted ubuntu-24.04** (all
languages, toolcaches, DevOps/cloud/DB/browser/mobile tooling) is in
[Toolset](#toolset-full-parity-with-github-hosted-ubuntu-2404) below.

The Docker daemon is not included — it is provided by the ARC dind sidecar (`containerMode: dind`).
The image ships the Docker CLI only.

The Python toolcache is prebaked so that `actions/setup-python` with
`python-version: "3.10|3.11|3.12|3.13|3.14|3.15"` gets an offline cache hit (the `<v>/x64.complete` marker
exists) instead of downloading a runtime on every run. Versions are pinned in the Dockerfile
(ARG `PYTHON_310…PYTHON_315`) — the exact latest stable patch from the `actions/python-versions`
manifest for `linux/24.04/x64` at build time. Verify the manifest on bump.

## Build / checks

```bash
just build   # docker build -t tempusbuild/runner-ubuntu-24.04:dev ubuntu-24.04
just test    # smoke tests from ../tests inside the image
just scan    # trivy: HIGH/CRITICAL, ignore-unfixed, --ignorefile .trivyignore.yaml
```

## Usage

Consumed via ARC: `ghcr.io/tempusbuild/runner-ubuntu-24.04:<tag>`.
After publishing to ghcr, pin `tag@sha256:` on the consumer side.

## Toolset (full parity with GitHub-hosted ubuntu-24.04)

Included:

- system `python3` (3.12) + `pip` + `venv` + dev headers (`python3-dev`), build toolchain
  (`build-essential`, `pkg-config`, `ninja-build`, `meson`, `ccache`, `protobuf-compiler`) and a
  broad set of dev libraries for native builds — imaging (`libjpeg-dev`, `libpng-dev`,
  `libfreetype-dev`, `libwebp-dev`, `libtiff-dev`, `liblcms2-dev`, `libopenjp2-7-dev`, `libvips-dev`),
  crypto/auth (`libssl-dev`, `libsodium-dev`, `libsasl2-dev`, `libkrb5-dev`, `libldap-dev`),
  DB/connectors (`libpq-dev`, `default-libmysqlclient-dev`, `libmemcached-dev`, `unixodbc-dev`),
  compression (`zlib1g-dev`, `libbz2-dev`, `liblzma-dev`, `libzstd-dev`, `liblz4-dev`, `libsnappy-dev`),
  data/IO (`libhdf5-dev`, `librdkafka-dev`, `libopenblas-dev`, `liblapack-dev`), and system/runtime
  (`libffi-dev`, `libcurl4-openssl-dev`, `libgmp-dev`, `libxml2-dev`, `libxslt1-dev`, `libmagic-dev`,
  `libreadline-dev`, `libncurses-dev`, `libgdbm-dev`, `tk-dev`, `uuid-dev`, `libsystemd-dev`,
  `libdbus-1-dev`, `libglib2.0-dev`, `libsqlite3-dev`, `libyaml-dev`) — many beyond GitHub's ubuntu-24.04
  set, so common native wheels (`pylibmc`, `mysqlclient`, `python-ldap`, `pycurl`, `Pillow`, `pyodbc`,
  `PyNaCl`, `h5py`…) compile out of the box;
- `pipx` for isolated CLI tools, with the shared `PIPX_HOME=/opt/pipx` / `PIPX_BIN_DIR=/opt/pipx_bin`
  (on `PATH`) as on GitHub's ubuntu-24.04 image — both writable by `runner`, so `pipx install` needs no `sudo`;
- `/etc/pip.conf` sets `break-system-packages = true` (as GitHub's ubuntu-24.04 image), so `pip install` into the
  system `python3` works — see the PEP 668 note below;
- system settings as GitHub's ubuntu-24.04 image: apt includes phased updates, never pipelines or
  caches through a proxy and retries once with 15 s timeouts; `pam_limits` with `nofile 65536` /
  `stack 16384` for sudo and login sessions; `/opt` and `/usr/share` writable by any user (the
  directories themselves, not their contents);
- toolcache Python 3.10 / 3.11 / 3.12 / 3.13 / 3.14 / 3.15 → `setup-python` resolves offline (cache hit);
- toolcache Go 1.25 / 1.26 / 1.27 → `actions/setup-go` resolves offline (cache hit), with
  `GOROOT_1_25_X64` / `GOROOT_1_26_X64` / `GOROOT_1_27_X64` set as on GitHub's ubuntu-24.04 image. The
  default `go` on `PATH` is 1.26, as there;
- toolcache Node 22 / 24 / 26 → `actions/setup-node` resolves offline (cache hit);
- toolcache Ruby 3.2 / 3.3 / 3.4 / 4.0 → `ruby/setup-ruby` resolves offline (ruby-builder builds);
- toolcache PyPy 3.9 / 3.10 / 3.11 → `actions/setup-pypy` resolves offline (cache hit); the 3.11
  slot is PyPy 8.0;
- toolcache Java (Temurin 8 / 11 / 17 / 21 / 25) → `actions/setup-java` (`distribution: temurin`)
  resolves offline: `Java_Temurin-Hotspot_jdk/<version>/x64` links to each installed JDK;
- Rust via `rustup` (versions in the table above). As on GitHub's ubuntu-24.04, `RUSTUP_HOME`/`CARGO_HOME`
  are unset and `~/.cargo/bin` is on `PATH`: `~/.rustup` and `~/.cargo` link to the shared install in
  `/usr/local/rustup` / `/usr/local/cargo`, owned by `runner`, so `cargo install` and `rustup` work
  without `sudo`; native crates build (`build-essential`, `pkg-config`, `libssl-dev` present);
- common CLIs on `PATH`: `git`/`git-lfs`, `gh`, `ssh` (openssh-client), `gpg`/`gnupg2`, `rsync`,
  `jq`/`yq`, `sqlite3`, `cmake`, `clang`, `kubectl`, `helm`, `zstd`/`zip`/`unzip`, `yarn` 1.22 (npm,
  as on GitHub's ubuntu-24.04 image) and `pnpm` (via `corepack`);
- npm global prefix `/usr/local` (GitHub's ubuntu-24.04 layout): `/usr/local/lib/node_modules` is owned
  by `runner` and `/usr/local/bin` is world-writable (`0777`, as on GitHub's ubuntu-24.04 image), so `npm i -g`
  needs no `sudo`;
- Git: `safe.directory = *` in the system gitconfig, and a system `ssh_known_hosts` with github.com
  (GitHub's published host keys) and ssh.dev.azure.com, as on GitHub's ubuntu-24.04 image;
- `openssh-server` (the `ssh` package, as on GitHub's ubuntu-24.04 image): nothing starts it, and the image ships
  no SSH host keys — run `sudo ssh-keygen -A` before starting `sshd`;
- `libicu70` (pinned deb, as on GitHub's ubuntu-24.04 image) alongside the system `libicu74`, for prebuilt
  binaries linked against ICU 70;
- cloud CLIs on `PATH`: `aws` (AWS CLI v2), `az` (Azure CLI, with the `azure-devops` extension in
  `$AZURE_EXTENSION_DIR`, writable by `runner`, so `az extension add` needs no `sudo`), `gcloud`
  (Google Cloud CLI);
- Java: Eclipse Temurin JDK 8 / 11 / 17 / 21 / 25 (default 17 via `update-java-alternatives`;
  `JAVA_HOME` + `JAVA_HOME_<v>_X64` set). The JDK trees are owned by `runner` (GitHub's ubuntu-24.04 makes
  them world-writable); each `cacerts` links to the shared, root-owned
  `/etc/ssl/certs/adoptium/cacerts`, so `keytool -importcert -cacerts` needs `sudo`;
- compilers: GCC 12 / 13 / 14 (+ `gfortran`), Clang/LLVM 16 / 17 / 18 with `clang-format`,
  `clang-tidy` and `lld` per version, plus `lldb` 18 (noble's `python3-lldb-N` packages conflict,
  so only one lldb version can be installed — GitHub's ubuntu-24.04 likewise ends up with 18 only); the
  unversioned `clang-format` / `clang-tidy` / `run-clang-tidy` point to 18;
  the unversioned `gcc`/`cc`/`g++`/`make` (build-essential) plus the autotools chain (`autoconf`,
  `automake`, `libtool`, `m4`, `bison`, `flex`, `swig`, `patchelf`, `dpkg-dev`, `fakeroot`, `rpm`);
- base apt utilities (parity with GitHub-hosted ubuntu-24.04): `shellcheck`, `p7zip-full` (`7z`), `parallel`,
  `mercurial` (`hg`), `python-is-python3` (`python` → `python3`), `perl`, `xvfb` (headless display
  for the browsers above), `libnss3-tools` (`certutil`), `file`, `tree`, `time`, `locales`,
  compression (`brotli`, `pigz`, `lz4`, `xz-utils`, `zsync`), network diagnostics (`net-tools`,
  `bind9-dnsutils`, `iproute2`, `iputils-ping`, `netcat-openbsd`, `inetutils-telnet`), and
  `aria2`/`upx`/`mediainfo`/`haveged`/`texinfo`/`sshpass`/`pollinate`;
- Ruby 3.2 (system) on `PATH`; `zstd` 1.6.0 (built from source); `ninja` 1.13 (release binary in
  `/usr/local/bin`, as on GitHub's ubuntu-24.04 image; apt `ninja-build` stays for `meson`);
- databases: PostgreSQL 16 (PGDG) and MySQL 8.0 — clients and servers, not running at container
  start (nor are Apache2 and Nginx).
  As on GitHub's ubuntu-24.04, MySQL's `root` password is `root`. Start them with
  `sudo systemctl start mysql.service` / `postgresql.service`: the container has no systemd, so a
  `systemctl` shim maps `start`/`stop`/`restart`/`reload`/`status`/`is-active` to the SysV `service`
  scripts and passes everything else to the real `systemctl` (so `enable --now`, `daemon-reload`
  and the like still need systemd and fail here);
- browsers + drivers: Google Chrome + ChromeDriver (`CHROME_BIN` set), a pinned Chromium snapshot
  (`/usr/local/share/chromium`, `chromium` / `chromium-browser`), Microsoft Edge + msedgedriver,
  Firefox (from the Mozilla apt repo, not snap) + geckodriver, and Selenium Server
  (`selenium-server`, runs on Temurin);
- DevOps: Ansible, Bazel/Bazelisk, Podman/Buildah/Skopeo, Kind, Minikube (default container runtime
  is containerd since 1.39), Kustomize, Packer, Bicep, AzCopy (`azcopy`/`azcopy10`), Newman, Parcel,
  Fastlane, yamllint, the CodeQL bundle (in the toolcache with its `pinned-version` marker + on
  `PATH`), the Amazon ECR credential helper (`docker-credential-ecr-login` 0.13.0, pinned release
  binary) and the AWS Session Manager plugin
  (`session-manager-plugin`); plus OpenTofu (`tofu`, MPL-2.0) — the OSS Terraform-compatible IaC
  tool (GitHub's ubuntu-24.04 dropped Terraform under its BSL license);
- the runner **action archive cache** (`ACTIONS_RUNNER_ACTION_ARCHIVE_CACHE=/opt/actionarchivecache`,
  parity with GitHub-hosted ubuntu-24.04's `install-actions-cache.sh`): prebundled tarballs of common actions so
  the runner resolves them offline instead of downloading on every run;
- environment managers + AWS SAM: Homebrew (`HOMEBREW_NO_AUTO_UPDATE=1`; off `PATH` as on
  GitHub's ubuntu-24.04 — run `eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"` to use `brew`),
  Miniconda (at `$CONDA`, owned by `runner` so `conda` can update its base without `sudo`, with
  `conda` linked into `/usr/bin` as on GitHub's ubuntu-24.04 image; the rest of `$CONDA/bin` stays off `PATH`),
  vcpkg (`$VCPKG_INSTALLATION_ROOT`), and `sam`;
- JVM build tools: Maven, Gradle (`GRADLE_HOME`), Ant + `ant-optional` (`ANT_HOME`); global npm
  CLIs `lerna`, `typescript` (`tsc`), `webpack` + `webpack-cli`, `grunt`, `gulp`;
- webdriver env vars set as on GitHub's ubuntu-24.04 image: `CHROMEWEBDRIVER`, `EDGEWEBDRIVER`, `GECKOWEBDRIVER`,
  `SELENIUM_JAR_PATH`;
- PHP 8.3 with the full extension set of GitHub's ubuntu-24.04 image — the same Ubuntu-archive build GitHub's ubuntu-24.04
  installs (incl. `memcache`/`memcached`; Xdebug enabled, PCOV installed-but-disabled). `php8.3-dev`
  provides `php-config`, so `shivammathur/setup-php` reuses the preinstalled PHP instead of
  reinstalling it on every run. Composer at `/usr/bin/composer` (home `~/.config/composer`, its global `vendor/bin` on
  `PATH`),
  PHPUnit; Pulumi; `n` and `nvm` (`$NVM_DIR`, also reachable as `~/.nvm`); `git-ftp`;
  Sphinx search server;
- more languages: Swift 6.4, Julia 1.13, Kotlin 2.4, Haskell (GHC 9.14 / Cabal / Stack via `ghcup`;
  `/usr/local/.ghcup`, linked as `~/.ghcup` and writable by `runner`, as on GitHub's ubuntu-24.04 image),
  .NET SDK 8/9/10/11 in `/usr/share/dotnet` (`DOTNET_ROOT`; `actions/setup-dotnet`'s default install
  dir, writable by `runner`, so it reuses the preinstalled SDKs) with `~/.dotnet/tools` on `PATH`
  (+ `nbgv`), PowerShell 7.6 (+ Az / Microsoft.Graph / Pester / PSScriptAnalyzer);
- GitHub's ubuntu-24.04 environment contract also includes `ImageOS=ubuntu24`, `ImageVersion` (the image
  release, `vYYYYMMDD`), `ACCEPT_EULA=Y`, `XDG_CONFIG_HOME=$HOME/.config`, `SWIFT_PATH`,
  `BOOTSTRAP_HASKELL_NONINTERACTIVE=1` and `USE_BAZEL_FALLBACK_VERSION` (Bazel 9.3.3 without a
  `.bazelversion`); `LANG=C.UTF-8` is the default locale;
- web servers: Apache2 and Nginx;
- Android: the full matrix of GitHub's ubuntu-24.04 image via `sdkmanager` — cmdline-tools, platform-tools, every
  `platforms;android-*` and `build-tools` ≥ 34 (incl. the `-ext` platform variants), NDK 27 / 28 / 29 / 30,
  the `m2repository` / Google Play services extras, and two CMake builds (3.31 / 4.1), with
  `ANDROID_HOME`/`ANDROID_NDK*` env (default NDK 27, latest 30).

## Inclusion policy

The image provides **full drop-in parity** with the documented toolset of GitHub-hosted
`ubuntu-24.04` (not `ubuntu-latest`, which GitHub moved to Ubuntu 26.04) — the official
[Ubuntu2404 readme](https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2404-Readme.md)
is the contract. That covers the languages/runtimes, the prebaked toolcaches that `setup-*` actions
resolve offline, DevOps/cloud/Kubernetes tooling, databases, browsers + drivers, environment
managers, and the env contract `setup-*`/builds expect (`ImageOS`, `RUNNER_TOOL_CACHE`,
`JAVA_HOME_<v>_X64`, `ANDROID_*`, `CHROMEWEBDRIVER`, …). Every downloaded artifact is pinned
(exact version + SHA256/512, or a key-verified apt repo) — the image's supply-chain bar.

Deliberate exceptions:

- **Go 1.22–1.24 are NOT baked** (security): Go patches only the last two minors, so a baked
  toolcache for an EOL minor carries image-unfixable HIGH/CRITICAL stdlib CVEs. 1.26/1.27 are baked
  patch-current. 1.25 is EOL and stays at its final patch, with its stdlib CVEs accepted, only while
  GitHub's ubuntu-24.04 image still caches it. Older minors install via `actions/setup-go` from the
  network.
- **Patch-currency and the long tail track the newest pinned set**: toolcache patches
  (Python/Go/Node/Ruby/PyPy) are pinned to a current set; versions outside it install on demand via
  `setup-*` (no cache hit). Python 3.10 (EOL since October 2026, final patch 3.10.22) stays baked
  although GitHub's ubuntu-24.04 image no longer caches it, so existing workflows pinned to 3.10 keep
  an offline cache hit; it will be removed in a later release. The Android matrix is resolved at
  build (every platform/build-tools ≥ the pinned minimum, like GitHub's ubuntu-24.04 image);
  components published after a build install via `sdkmanager`.
- **npm is 11.x, not the npm 10 bundled with Node 22** (security): GitHub's ubuntu-24.04 ships npm 10.9.9, the
  last 10.x release, whose bundled dependencies carry fixed HIGH CVEs. Visible differences: `npm init`
  writes `"type": "commonjs"`, and `npm install` warns about dependency install scripts not covered by
  `allowScripts` (the scripts still run). npm 12, which blocks those scripts by default, is not used.
- **`systemd-coredump` is installed but collects nothing**: core dumps go wherever the node kernel's
  `kernel.core_pattern` sends them, a host-wide setting a container cannot change, so `coredumpctl`
  exists (as on GitHub's ubuntu-24.04 image) but reports "No coredumps found".
- **GitHub Agentic Workflows plumbing is NOT included** (`copilot-cli`, the `awf` agentic-workflow
  firewall): these are GitHub-product-specific agents for the `gh-aw` preview — not general-purpose
  developer tooling, and absent from GitHub's ubuntu-24.04 software report — so they are out of scope for
  a runner executing standard CI.
- **A curated superset beyond GitHub's ubuntu-24.04** (batteries-included): a broad set of native-build dev
  headers and tools (imaging, crypto, compression, DB/ODBC, systemd, kafka, BLAS/HDF5 — see the
  toolset list above — plus `protobuf-compiler`, `meson` and `ccache`) is preinstalled so common
  native wheels (`pylibmc`, `mysqlclient`, `python-ldap`, `pycurl`, `Pillow`, `pyodbc`, `PyNaCl`,
  `h5py`…) compile without a per-workflow `apt-get` step. Many are NOT on GitHub's ubuntu-24.04 — workflows
  relying on them are not portable back to GitHub-hosted runners.

**PEP 668 (externally managed):** the system `python3` is marked externally managed, but, as on
GitHub's ubuntu-24.04, `/etc/pip.conf` sets `break-system-packages = true`, so `pip install <pkg>` into the
system interpreter works. It can still conflict with apt-managed Python packages, so the
recommended paths remain `python -m venv`, `actions/setup-python` (toolcache runtimes are not
externally managed) and, for CLI tools, `pipx`.

## Notes

- Full toolset parity with GitHub-hosted ubuntu-24.04 (see the inclusion policy above); the long tail (extra toolcache
  patches, Android components published after the build) installs on demand via `setup-*` / `sdkmanager`.
- "Set up job" image info: the full image ships `/imagegeneration/imagedata.json` (GitHub's ubuntu-24.04
  format plus a runner line) with an **Operating System** group (Ubuntu release) and a
  **Runner Image** group (image name, `vYYYYMMDD` version, runner version, and links to this README
  at the build commit and to the ghcr package). The runtime environment surfaces it in the job log.
- apt sources: as on GitHub's ubuntu-24.04 image, the Ubuntu archive and Microsoft's prod repo
  (`packages.microsoft.com/ubuntu/24.04/prod`, `microsoft-prod.list`) stay configured. The other
  vendor repos used at build time (Docker, NodeSource, GitHub CLI, Azure CLI, Edge, Google, Adoptium,
  PostgreSQL, Mozilla, git-core PPA) are removed after install, so `apt-get update` in a job stays
  fast; their keyrings remain in `/etc/apt/keyrings`, so a workflow can re-add a source when it
  needs one.
- apt behaves as on GitHub's ubuntu-24.04 image: the package lists ship with the image (compressed), so
  `sudo apt-get install` works without an `apt-get update` first (run one for the newest versions);
  `-y` is implied (`APT::Get::Assume-Yes`); dpkg keeps local config files without prompting and skips
  fsyncs (`--force-confdef --force-confold --force-unsafe-io`); downloaded `.deb`s stay in
  `/var/cache/apt/archives`, so that dir can be cached between runs (it is root-owned, so
  restore/save it with sudo).
- Unlike on GitHub's ubuntu-24.04 (a systemd VM), installing a package does not start its service: the
  container has no init, so start it explicitly (`sudo systemctl start <svc>` via the shim above, or
  `sudo service <svc> start`). The preinstalled services (MySQL, PostgreSQL, Apache2, Nginx) are not
  running when a job starts.
- `/etc/environment` carries the image's environment (as GitHub's ubuntu-24.04), so `sudo` and login
  sessions see the same `ImageOS`, `JAVA_HOME_*`, `ANDROID_*`… as the job; `/etc/default/locale`
  sets `LANG=C.UTF-8` for them too.
- Podman/Buildah resolve short image names via `docker.io` then `quay.io`
  (`unqualified-search-registries`, as on GitHub's ubuntu-24.04 image).
- The `minimal` variant (`../ubuntu-24.04-minimal/`) — no Node/Docker, just runner + base.
