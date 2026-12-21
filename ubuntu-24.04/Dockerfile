# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# Ubuntu 24.04 runner image for ARC gha-runner-scale-set (label tempus-ubuntu-24.04-4core):
# runner-agent + base CI toolchain.
# Base pinned by digest; bump on weekly rebuild via `docker buildx imagetools inspect`.
FROM ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391

ARG RUNNER_VERSION=2.338.2
# SHA256 of the linux-x64 runner tarball (from release notes); recompute on version bump. x64-only.
ARG RUNNER_SHA256=baebf204307bac6193480852732f0aba2ae97b6c5597c244f4d5558390147c40
# Action archive cache (parity with GitHub-hosted ubuntu-24.04 install-actions-cache.sh): prebundled tarballs of
# common actions the runner resolves offline. Pinned tarball + SHA256 (recompute on bump). ~273 MB.
ARG ACTION_ARCHIVE_CACHE_VERSION=1.0.60
ARG ACTION_ARCHIVE_CACHE_SHA256=bb91db696916cd1a675d3626481e59688f4a9b006a62f57250c88c96d8c4537e
ARG NODE_MAJOR=22
# npm 11, not the npm 10 that Node 22 bundles (GitHub's ubuntu-24.04): 10.9.9 is the last 10.x and its bundled
# deps carry fixed HIGH CVEs. Held below 12, which blocks dependency install scripts by default.
ARG NPM_VERSION=11.21.3
ARG TARGETARCH=amd64
# buildx is pinned, not taken as the latest from the Docker apt repo: persistent BuildKit state depends on
# buildx internals, checked for each version by tests/contracts/buildx-state.sh (ADR-0076).
ARG BUILDX_VERSION=0.39.1-1~ubuntu.24.04~noble
# libicu70 from the jammy pool (as GitHub's ubuntu-24.04 configure-dpkg.sh) for prebuilt binaries linked
# against ICU 70; SHA512 is the one GitHub's ubuntu-24.04 pins.
ARG LIBICU70_SHA512=a6315482d93606e375c272718d2458870b95e4ed4b672ea8640cf7bc2d2c2f41aea13b798b1e417e1ffc472a90c6aad150d3d293aa9bddec48e39106e4042807

# Python toolcache (matches setup-python: same actions/python-versions builds, offline cache hit).
# Exact patches and their SHA256 are pinned (the manifest publishes no hashes) — verify on bump.
ARG PYTHON_310=3.10.22
ARG PYTHON_311=3.11.18
ARG PYTHON_312=3.12.16
ARG PYTHON_313=3.13.18
ARG PYTHON_314=3.14.11
ARG PYTHON_315=3.15.3
ARG PYTHON_310_SHA256=4c96c0e9380150d436c38be322bafa04a5632db7eb2def147b7553ed7e88fd16
ARG PYTHON_311_SHA256=099ef30fc27f0d7067a67be5a5fb7fd66154cfa1e4186c88f71c3a3070c81abc
ARG PYTHON_312_SHA256=dec61ed20cd3e71143f1642ef9966945dea8ae4f3e96b306205a710da4f2191a
ARG PYTHON_313_SHA256=683005a1465d94d40045f6a1a6eb316885b5f08d3360f7922b44ef58a14a9eed
ARG PYTHON_314_SHA256=ded22299dc644bb22b77e27ab224515d19b8488b8bae5693b1504c1fe0926636
ARG PYTHON_315_SHA256=8a3c072dac09429d2fb119d6444cb1bc337c8eb616ddac9777cb668af09464db
# 3.10/3.11 bundle an old setuptools with vulnerable vendored copies (CVE-2026-23949/-24049) —
# upgrade to the fixed version rather than ignoring (3.12+ bundle no setuptools, PEP 632).
ARG SETUPTOOLS_VERSION=84.2.1

# Go toolcache (matches setup-go: offline cache hit, no runtime download per run): 1.26/1.27
# patch-current, plus 1.25 at its final patch. 1.25 is EOL but stays, with its stdlib CVEs accepted,
# while GitHub's ubuntu-24.04 image still caches it; drop it when GitHub does. Older minors (1.22-1.24)
# are not baked — EOL Go is unpatched and its stdlib CVEs are unfixable in the image; anyone needing
# them installs via setup-go from the network. SHA256 from go.dev/dl JSON
# (files[].sha256 field). Recompute on bump (go.dev/dl/?mode=json&include=all).
ARG GO_125=1.25.14
ARG GO_126=1.26.12
ARG GO_127=1.27.5
ARG GO_125_SHA256=a21ae5633a269bcd7e90cf767e48225633795e99d831742cbf3397064fee7712
ARG GO_126_SHA256=625e6b3f7170876645a980a9c5813c1bba8b3182ba2d06f002b8dcbb599b9f1f
ARG GO_127_SHA256=174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91

# Node.js toolcache (matches setup-node: offline cache hit). Newest patch of each cached major
# (22, 24, 26); SHA256 from nodejs.org SHASUMS256.txt. NODE_MAJOR above is the system Node (apt).
ARG NODE_TC_22=22.23.5
ARG NODE_TC_24=24.23.0
ARG NODE_TC_26=26.14.0
ARG NODE_TC_22_SHA256=c54118104acc524633b5abe106bbf44a53126ec8b4e5fa105cb92b5d7de8a1a1
ARG NODE_TC_24_SHA256=87245483164e626bcc267117435d5642609c53df37a26cc51d9545cc9956b49a
ARG NODE_TC_26_SHA256=a7fa9204c3f21869de0e3e6658ad8fbd119ade99de373d5791c3b72a7f34341c

# Ruby toolcache (matches ruby/setup-ruby): prebuilt ruby-builder tarballs for ubuntu-24.04.
ARG RUBY_32=3.2.11
ARG RUBY_33=3.3.14
ARG RUBY_34=3.4.13
ARG RUBY_40=4.0.10
ARG RUBY_32_SHA256=1b89cf6de50def9e15701f369e526c4fbfb79abf1f7576b01eec695291d46299
ARG RUBY_33_SHA256=22e83e840b66c0e3c02d451d55687c71aee8fc7ce0d13f48a966f792ac3b2d5c
ARG RUBY_34_SHA256=8e750fa27c5a8c6522a29e77b09f51dbde1853871d6e79d7f9b92419f1c6924b
ARG RUBY_40_SHA256=1b8d7923945f7e2229e3e71af7be1a48a5e497d120e367f4e5ee15f80389b595

# PyPy toolcache (matches actions/setup-pypy): dir named by the Python-compat version; PyPy build in
# the filename. Tarball symlinks (python3 -> pypy3) are already present. Bumped manually (the
# python<->pypy version pairing has no clean Renovate datasource). *_FILE includes the archive
# extension: PyPy 8 ships .tar.gz only, older lines .tar.bz2; tar auto-detects the compression.
ARG PYPY_39=3.9.19
ARG PYPY_310=3.10.16
ARG PYPY_311=3.11.17
ARG PYPY_39_FILE=pypy3.9-v7.3.16-linux64.tar.bz2
ARG PYPY_310_FILE=pypy3.10-v7.3.19-linux64.tar.bz2
ARG PYPY_311_FILE=pypy3.11-v8.0.1-linux64.tar.gz
ARG PYPY_39_SHA256=16f9c5b808c848516e742986e826b833cdbeda09ad8764e8704595adbe791b23
ARG PYPY_310_SHA256=c73ac2cc2380ac9227fd297482bf2a3e17a80618ba46db7544d535515321ec1e
ARG PYPY_311_SHA256=706965bcf372752ba69dafd59d860e51bc2fadbb0f8a47cec3426125d7058ceb

# Rust via pinned rustup-init (not `curl | sh`): tarball by URL + SHA256 from <url>.sha256.
# default profile = rustc+cargo+rust-std+rustfmt+clippy. Exact toolchain pin for reproducibility.
ARG RUSTUP_VERSION=1.29.3
ARG RUST_VERSION=1.100.1
ARG RUSTUP_SHA256=b1c8cb14e30889e7e2999e6b69e62d9e9b9ffc0f4df8180564d306d9680e6c55

# yq (mikefarah) pinned binary + SHA256 — parity with GitHub-hosted ubuntu-24.04 (jq comes from apt; yq does not).
ARG YQ_VERSION=4.54.3
ARG YQ_SHA256=129534601871538efe0ba4c5e62a34fb1d5f469bcb975c4fddeb467d82974973

# cmake / git-lfs pinned binaries + SHA256 — version parity with GitHub-hosted ubuntu-24.04 (apt ships older).
# Two cmake majors like GitHub's ubuntu-24.04 image: 3.31 is the default `cmake`, 4.x is exposed as `cmake4`.
ARG CMAKE_VERSION=3.31.12
ARG CMAKE_SHA256=0dc2e9a6860f06bf10bd8fadc03e35d9eeb4df46e33763a7e480e987758f385c
ARG CMAKE4_VERSION=4.5.1
ARG CMAKE4_SHA256=83b71181fb62b4fe8f26067a9321448572e7a43bd04ff6c7f54a24c33698f16d
ARG GITLFS_VERSION=3.8.1
ARG GITLFS_SHA256=e72cf723a4a660438862282e8aecf3885fc8123e88bfcad534cf6b941a354b75
# pipx pinned via pip (Ubuntu's apt pipx lags behind GitHub's ubuntu-24.04).
ARG PIPX_VERSION=1.16.7

# zstd built from source + SHA256 (apt zstd lags; upstream ships no prebuilt linux binary).
ARG ZSTD_VERSION=1.6.0
ARG ZSTD_SHA256=2ba599ae2a257976278e7e71e998433a387bfd18aa7b78678229fd5d84f5e9b8
# Ninja from its GitHub release (as GitHub's ubuntu-24.04 image); apt ninja-build stays for meson but is shadowed.
ARG NINJA_VERSION=1.13.2
ARG NINJA_SHA256=5749cbc4e668273514150a80e387a957f933c6ed3f5f11e03fb30955e2bbead6

# kubectl / Helm pinned binaries + SHA256. Helm stays on 3.x (GitHub-hosted ubuntu-24.04 parity), not v4 (major).
ARG KUBECTL_VERSION=1.37.4
ARG KUBECTL_SHA256=dbb78632a3ce9f64c5dbe98bf4200d3063ef67f806745cdf95caf0e1497f4ca8
ARG HELM_VERSION=3.22.2
ARG HELM_SHA256=ceb5ab7ba9f8e973a79c23fe68b5932dbf4f943cb2de0679aaf54e68794a9ffd

# AWS CLI v2 pinned installer + SHA256. Azure CLI and Google Cloud CLI come from vendor apt repos.
ARG AWSCLI_VERSION=2.43.5
ARG AWSCLI_SHA256=79708dd15abac523dbc878ee4354169651b35c3b7590794402ce9bfe01117606
# AWS Session Manager plugin (.deb from AWS S3) — pinned version + SHA256 of the deb.
ARG SSM_PLUGIN_VERSION=1.2.896.0
ARG SSM_PLUGIN_SHA256=53f51fcc67314a4bf85888a38a3967cd41f8d0f28a60a9469a63acf935ba713e
# Amazon ECR Docker credential helper: release binary (apt ships an older one); SHA256 from the
# release's .sha256 file.
ARG ECR_HELPER_VERSION=0.13.0
ARG ECR_HELPER_SHA256=4278f07192fe63b5432dec9d0e3326b2bc11296c8954b7afec1eb1a9b198e015
# ssh.dev.azure.com RSA host key fingerprint as published in the Azure DevOps SSH docs.
ARG AZURE_DEVOPS_SSH_FP=SHA256:ohD8VZEXGWo6Ez8GSEJQ9WpafgLFsOfLOtGGQCQo6Og

# Browser drivers. geckodriver + Selenium server are pinned (SHA256); chromedriver/msedgedriver
# float to match the apt browser version (fetched by version at build, like the browsers themselves).
ARG GECKODRIVER_VERSION=0.37.1
ARG GECKODRIVER_SHA256=e815130ea95983e162ae91843b48d3a3ce991735635fce83a647afde21e09f7e
ARG SELENIUM_VERSION=4.54.0
ARG SELENIUM_SHA256=db1f7498474c00abb467116a832c0e08a99127896c0873dc414c0a0a30419c74
# Chromium snapshot (as GitHub's ubuntu-24.04 image): the chromium-browser-snapshots build nearest at or below the
# Chrome stable revision at pin time. Snapshot objects are immutable; SHA256 computed on the pinned
# zip (cross-checked against the bucket's MD5). Bumped manually alongside a Chrome major.
ARG CHROMIUM_REVISION=1739867
ARG CHROMIUM_SHA256=e3dc14d0c796c4cff0a2e67e1d2d384a5228ab7e6adb4d4822d813772e4b8b4b

# DevOps tools — pinned binaries + SHA256 (Newman/Parcel via npm; Ansible/yamllint via pipx;
# Fastlane via gem; Podman/Buildah/Skopeo from apt).
ARG BAZELISK_VERSION=1.31.0
ARG BAZELISK_SHA256=37c6c243a5a0d2cb6a16a74012c108c47ae9eb5c0455251881e66e7f393a4ce1
# Bazel version bazelisk falls back to without a .bazelversion (USE_BAZEL_FALLBACK_VERSION, as
# GitHub's ubuntu-24.04) — deterministic instead of "latest at run time".
ARG BAZEL_FALLBACK_VERSION=9.3.3
ARG KIND_VERSION=0.33.0
ARG KIND_SHA256=aee6151561422756b764a4ae28e7f44cda5af5a9eead3cc9985112b1de8d8e0d
ARG MINIKUBE_VERSION=1.39.0
ARG MINIKUBE_SHA256=b738496da01be06bbaf80c688f57ce25acd3849fbb518155f3a88e03ef555aa4
ARG KUSTOMIZE_VERSION=5.8.3
ARG KUSTOMIZE_SHA256=cb9e31198d3f63b44848bd0afc4c8efc56e6cfef9c93a4a39a211940e6decd61
ARG PACKER_VERSION=1.16.3
ARG PACKER_SHA256=9d625866a239583652e6ea210234abfd6416a27459cd482e5a03a845b9726d6c
ARG BICEP_VERSION=0.49.2
ARG BICEP_SHA256=0ab9de90c2493f206f8281bae74f9ee2d5ed3605548dab1adf41fef185e1f7c5
ARG AZCOPY_VERSION=10.34.2
ARG AZCOPY_SHA256=36c875841adf5122fced85a1e6d2cf7ba6ea9a44897226bd4121609b57dd16b9
ARG CODEQL_VERSION=2.27.6
ARG CODEQL_SHA256=89824352b54c92eaff54dfcd27cfada6cb579a4c09d6668eba01a32d5a63745d
ARG YARN_VERSION=1.22.22
ARG NEWMAN_VERSION=6.2.3
ARG PARCEL_VERSION=2.16.4
ARG LERNA_VERSION=10.1.3
ARG TYPESCRIPT_VERSION=7.0.2
ARG WEBPACK_VERSION=5.113.0
ARG WEBPACK_CLI_VERSION=7.3.3
ARG GRUNT_VERSION=1.6.3
ARG GULP_VERSION=5.0.1
ARG FASTLANE_VERSION=2.242.0
ARG MULTIJSON_VERSION=1.21.2

# JVM project-management tools — Maven/Gradle pinned (Ant is from apt).
ARG MAVEN_VERSION=3.10.2
ARG MAVEN_SHA512=57d2db6b37e7582119137ade544557bba741b29e62109ef81539a2bdfd6d0e641fdd5d8edb014af1816d0510deac6fac8f347433b3a1aa36316ba85aa77b8119
ARG GRADLE_VERSION=9.9.3
ARG GRADLE_SHA256=4f2135b741f272acc88c168a52202a0a63fceee0cd61ee753da79694cd2b1e4b

# Misc tools: Pulumi (pinned tarball), nvm (git tag), n (npm); Composer + PHPUnit (pinned phars).
# PHP series = GitHub's ubuntu-24.04 toolset-2404.json php.versions.
ARG PHP_VERSION=8.3
ARG PULUMI_VERSION=3.279.0
ARG PULUMI_SHA256=4aefe85aec249a7bfe6b6e49b89563cad2405b67eae91e2e45c6b1ce735d54b0
# OpenTofu (MPL-2.0, OSS) — Terraform-compatible IaC; GitHub's ubuntu-24.04 dropped Terraform (BSL), so this
# is a deliberate OSS extra beyond strict parity.
ARG OPENTOFU_VERSION=1.13.11
ARG OPENTOFU_SHA256=3bbd03884e96daa05e11c94ae3d785ba4506d945993c636868eb9b847e3298ba
ARG NVM_VERSION=0.41.0
ARG N_VERSION=12.0.0
ARG COMPOSER_VERSION=2.11.3
ARG COMPOSER_SHA256=04f8b003da4e3a2459056591fbfebd02b4dc3e5adeb158616b90cf55a65113ec
ARG PHPUNIT_VERSION=8.5.57
ARG PHPUNIT_SHA256=f9bf6e8b61bb6eaafe76412da64874421451f568a5a19cd768c32141dcbc7515

# Language runtimes (Julia/Kotlin pinned binaries; PowerShell tarball; Haskell via ghcup).
ARG JULIA_VERSION=1.13.4
ARG JULIA_SHA256=cf1658f13b91facccd57d41464d7125a0e48a1d24f49062d71532d04d4ec4130
ARG KOTLIN_VERSION=2.4.21
ARG KOTLIN_SHA256=7cc140e76daf416a0424a5557f99afd7ca89ebd463ea1101261e3e01c33e75cd
ARG POWERSHELL_VERSION=7.6.11
ARG POWERSHELL_SHA256=8c0150127a24e1d2058b725d205fde9c64217934f9ff7bb1b5e14ccc68a2d798
ARG GHCUP_VERSION=0.2.7.1
ARG GHCUP_SHA256=d083ff040b5113d65189f2ee1e86d71ce6561c12d270cddb225a4d788a79d0cc
# ghc/cabal/stack are installed through ghcup, so their versions are bounded by ghcup's
# metadata catalog, not upstream GitHub releases — bump only to a ghcup-available version
# (verified by the build). No Renovate manager for these; they track GitHub's ubuntu-24.04 pins.
ARG GHC_VERSION=9.14.2
ARG CABAL_VERSION=3.18.2.0
ARG STACK_VERSION=3.11.1
ARG SWIFT_VERSION=6.4.4
ARG SWIFT_SHA256=d43c5cd756284117b617ffc7a2bfa262073c2777eb13c26ef5f2fc68b6e28ef6

# dotnet-install.sh pinned to a commit + SHA256 (not the rolling dot.net/v1 script); it drives the
# version-pinned SDK installs below. Bump commit + recompute SHA256 together (manual).
ARG DOTNET_INSTALL_COMMIT=ee83f9c42135205be4e0503bd472b6f99c9b7d51
ARG DOTNET_INSTALL_SHA256=082f7685e156738a1b2e2ed8381a621870d4ce8e8c59278034556f05c186eb2e

# Android SDK (cmdline-tools pinned + SHA256); NDK versions match the ANDROID_NDK* env below.
# Manually bumped (no clean Renovate datasource): cmdline-tools build id, NDK/build-tools/platform.
# cmdline-tools held at 12.0, the version GitHub's ubuntu-24.04 ships: from 24.0 sdkmanager is a deprecated
# wrapper over the Android CLI, which changes the `--list` format parsed below and sends usage metrics by default.
ARG ANDROID_CMDLINE_VERSION=11076708
ARG ANDROID_CMDLINE_SHA256=2d2d50857e4eb553af5a6dc3ad507a17adf43d115264b1afc116f95c92e5e258
ARG ANDROID_NDK_VERSION=27.3.13750724
ARG ANDROID_NDK_28_VERSION=28.2.13676358
ARG ANDROID_NDK_29_VERSION=29.0.14206865
ARG ANDROID_NDK_LATEST_VERSION=30.0.16248370
# Full Android matrix (parity with GitHub-hosted ubuntu-24.04): every platforms/build-tools >= the minimum is
# installed dynamically via sdkmanager (mirrors actions/runner-images install-android-sdk.sh), plus
# the m2repository/play-services extras and the sdkmanager CMake builds.
ARG ANDROID_PLATFORM_MIN=34
ARG ANDROID_BUILD_TOOLS_MIN=34.0.0
ARG ANDROID_CMAKE1_VERSION=3.31.6
ARG ANDROID_CMAKE2_VERSION=4.1.2

# Environment managers + AWS SAM. Homebrew/vcpkg are pinned by git tag; Miniconda/SAM by SHA256.
# MINICONDA_VERSION is bumped manually (no Renovate datasource for its pyXXX_NN.N.N-N installer name).
ARG HOMEBREW_VERSION=7.0.20
ARG VCPKG_VERSION=2026.10.16
ARG MINICONDA_VERSION=py314_26.9.4-1
ARG MINICONDA_SHA256=76cf791877078e74410f64e5c2ef7da4e217fd7a433c2c3674c9d9695225c3bb
ARG SAM_VERSION=1.174.1
ARG SAM_SHA256=34e0117b933482f4df54667af67e47fc82b087b64392304b1481442ca6da1005

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    RUNNER_MANUALLY_TRAP_SIG=1 \
    ACTIONS_RUNNER_PRINT_LOG_TO_STDOUT=1 \
    ACTIONS_RUNNER_ACTION_ARCHIVE_CACHE=/opt/actionarchivecache \
    ImageOS=ubuntu24 \
    RUNNER_TOOL_CACHE=/opt/hostedtoolcache \
    AGENT_TOOLSDIRECTORY=/opt/hostedtoolcache \
    CONDA=/usr/share/miniconda \
    VCPKG_INSTALLATION_ROOT=/usr/local/share/vcpkg \
    CHROMEWEBDRIVER=/usr/local/share/chromedriver-linux64 \
    EDGEWEBDRIVER=/usr/local/share/edge_driver \
    GECKOWEBDRIVER=/usr/local/share/gecko_driver \
    SELENIUM_JAR_PATH=/usr/share/java/selenium-server.jar \
    NVM_DIR=/usr/local/nvm \
    ANDROID_HOME=/usr/local/lib/android/sdk \
    ANDROID_SDK_ROOT=/usr/local/lib/android/sdk \
    ANDROID_NDK=/usr/local/lib/android/sdk/ndk/27.3.13750724 \
    ANDROID_NDK_HOME=/usr/local/lib/android/sdk/ndk/27.3.13750724 \
    ANDROID_NDK_ROOT=/usr/local/lib/android/sdk/ndk/27.3.13750724 \
    ANDROID_NDK_LATEST_HOME=/usr/local/lib/android/sdk/ndk/30.0.16248370 \
    ACCEPT_EULA=Y \
    CHROME_BIN=/usr/bin/google-chrome \
    GOROOT_1_25_X64=/opt/hostedtoolcache/go/${GO_125}/x64 \
    GOROOT_1_26_X64=/opt/hostedtoolcache/go/${GO_126}/x64 \
    GOROOT_1_27_X64=/opt/hostedtoolcache/go/${GO_127}/x64 \
    HOMEBREW_NO_AUTO_UPDATE=1 \
    HOMEBREW_CLEANUP_PERIODIC_FULL_DAYS=3650 \
    BOOTSTRAP_HASKELL_NONINTERACTIVE=1 \
    USE_BAZEL_FALLBACK_VERSION=silent:${BAZEL_FALLBACK_VERSION} \
    SWIFT_PATH=/opt/swift/usr/bin \
    PIPX_HOME=/opt/pipx \
    PIPX_BIN_DIR=/opt/pipx_bin \
    DOTNET_ROOT=/usr/share/dotnet \
    DOTNET_NOLOGO=1 \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_MULTILEVEL_LOOKUP=0 \
    DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 \
    ANT_HOME=/usr/share/ant \
    GRADLE_HOME=/opt/gradle-${GRADLE_VERSION} \
    # ~/.dotnet/tools: `dotnet tool install -g` target; ~/.local/bin: `pip install --user` target;
    # /opt/pipx_bin: pipx apps; ~/go/bin: `go install` target; /usr/local/go/bin: default `go`;
    # ~/.cargo/bin: rustup/cargo; /opt/pulumi: Pulumi. Homebrew stays off PATH, as on GitHub-hosted.
    PATH=/home/runner/.config/composer/vendor/bin:/home/runner/.dotnet/tools:/home/runner/.local/bin:/opt/pipx_bin:/home/runner/go/bin:/usr/local/go/bin:/home/runner/.cargo/bin:/usr/local/.ghcup/bin:/opt/pulumi:/opt/swift/usr/bin:/usr/local/lib/android/sdk/cmdline-tools/latest/bin:/usr/local/lib/android/sdk/platform-tools:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# A mirror mid-sync can serve an InRelease newer than its package indices ("File has unexpected
# size ... Mirror sync in progress?"). apt's per-file Acquire::Retries re-fetches the same stale file,
# so the whole update is retried after a pause instead. --error-on=any also turns network failures
# (a warning with exit 0 by default) into a retried error. COPY (not RUN) keeps the script body out of
# the layer history, which Dockle would otherwise read as a bare 'apt-get update'.
COPY --chmod=0755 <<'EOF' /usr/local/sbin/apt-get-update-retry
#!/bin/bash
set -euo pipefail
for attempt in 1 2 3 4 5; do
  apt-get update --error-on=any && exit 0
  [ "$attempt" -lt 5 ] || break
  echo "apt-get update failed (attempt ${attempt}/5), retrying in 20s" >&2
  sleep 20
done
exit 1
EOF

# Build-time only: every curl retries transient network and TLS failures (one dropped connection
# would otherwise fail a long build). Removed in the last layer, so workflows see curl's defaults.
COPY <<'EOF' /root/.curlrc
--retry 5
--retry-all-errors
--retry-delay 3
--connect-timeout 30
EOF

# DL3008 (apt version pinning) is intentionally ignored on the Node/Docker/gh installs below: the
# image pulls fresh security patches (weekly rebuild), pinning every version is impractical.
# Also, as GitHub's ubuntu-24.04 image: libicu70 (pinned deb), clang 18 as the unversioned clang-format/clang-tidy/
# run-clang-tidy, and /etc/pip.conf allowing system pip installs (PEP 668 opt-out). The openssh-server
# host keys generated by the `ssh` package are removed so no private key ships in a public image;
# run `sudo ssh-keygen -A` before starting sshd.
# apt/dpkg defaults match GitHub's ubuntu-24.04 (configure-apt.sh, configure-dpkg.sh): assume yes, keep local
# conffiles without prompting, skip dpkg's fsyncs (the runner is ephemeral), no autoremove hints. The
# base packages get their pending security updates first. C.UTF-8 is built into glibc; update-locale
# records it in /etc/default/locale, which PAM applies to sudo and login sessions. Podman searches
# docker.io and quay.io for short image names, as on GitHub's ubuntu-24.04 image (install-container-tools.sh).
COPY packages.txt /tmp/packages.txt
RUN printf 'APT::Get::Assume-Yes "true";\n' > /etc/apt/apt.conf.d/90assumeyes \
    && printf 'Dpkg::Options {\n  "--force-confdef";\n  "--force-confold";\n  "--force-unsafe-io";\n}\n' > /etc/apt/apt.conf.d/10dpkg-options \
    && printf 'APT::Get::AutomaticRemove "0";\nAPT::Get::HideAutoRemove "1";\n' > /etc/apt/apt.conf.d/10apt-autoremove \
    && apt-get-update-retry \
    && apt-get upgrade -y \
    && xargs -a /tmp/packages.txt apt-get install -y --no-install-recommends \
    && curl -fsSL https://archive.ubuntu.com/ubuntu/pool/main/i/icu/libicu70_70.1-2_amd64.deb -o /tmp/libicu70.deb \
    && echo "${LIBICU70_SHA512}  /tmp/libicu70.deb" | sha512sum -c - \
    && apt-get install -y --no-install-recommends /tmp/libicu70.deb \
    && for t in clang-format clang-tidy run-clang-tidy; do \
         update-alternatives --install "/usr/bin/${t}" "${t}" "/usr/bin/${t}-18" 100 || exit 1; \
       done \
    && rm -f /etc/ssh/ssh_host_* \
    && printf '[global]\nbreak-system-packages = true\n' > /etc/pip.conf \
    && update-locale LANG=C.UTF-8 \
    && printf 'unqualified-search-registries = ["docker.io", "quay.io"]\n' > /etc/containers/registries.conf \
    && rm -rf /var/lib/apt/lists/* /tmp/packages.txt /tmp/libicu70.deb

# Newer Git from the maintainers' PPA (Ubuntu ships an older point release) — version parity.
# add-apt-repository's single-shot Launchpad key fetch intermittently flakes
# (GPGKeyTemporarilyNotFoundError), so retry until it succeeds — a transient hiccup must not break the
# build. (A keyserver curl+dearmor was avoided: its ?op=get&search=0x… URL trips Dockle CIS-DI-0010.)
# hadolint ignore=DL3008
RUN i=0; until add-apt-repository -y ppa:git-core/ppa; do \
      i=$((i+1)); [ "$i" -ge 5 ] && exit 1; echo "add-apt-repository retry ${i}"; sleep 5; \
    done \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends git \
    && git config --system --add safe.directory '*' \
    && rm -rf /var/lib/apt/lists/*

# System-wide SSH known hosts (as GitHub's ubuntu-24.04 image): github.com from GitHub's published host keys
# (api.github.com/meta, not a trust-on-first-use keyscan); ssh.dev.azure.com publishes only a
# fingerprint, so its keyscan result is accepted only if it matches the documented one.
RUN set -euo pipefail; \
    curl -fsSL --retry 5 --retry-all-errors https://api.github.com/meta | jq -r '.ssh_keys[] | "github.com " + .' > /etc/ssh/ssh_known_hosts; \
    [ "$(grep -c '^github.com ' /etc/ssh/ssh_known_hosts)" -ge 3 ]; \
    i=0; \
    until ssh-keyscan -T 10 -t rsa ssh.dev.azure.com 2>/dev/null | grep '^ssh.dev.azure.com ' > /tmp/azure.keys; do \
      i=$((i+1)); [ "$i" -lt 5 ] || exit 1; sleep 5; \
    done; \
    grep -qF " ${AZURE_DEVOPS_SSH_FP} " <<< "$(ssh-keygen -lf /tmp/azure.keys)"; \
    cat /tmp/azure.keys >> /etc/ssh/ssh_known_hosts; \
    rm -f /tmp/azure.keys; \
    chmod 0644 /etc/ssh/ssh_known_hosts

# PHP from the Ubuntu archive with GitHub's ubuntu-24.04 extension set (install-php.sh; same source, no
# third-party PPA). -dev ships php-config: setup-php on self-hosted runners reuses the preinstalled
# PHP only when php-config reports the requested series, otherwise it reinstalls PHP on every run.
# hadolint ignore=DL3008
RUN apt-get-update-retry \
    && apt-get install -y --no-install-recommends php-pear snmp "php${PHP_VERSION}" \
         "php${PHP_VERSION}"-{amqp,apcu,bcmath,bz2,cgi,cli,common,curl,dba,dev,enchant,fpm,gd,gmp,igbinary,imagick} \
         "php${PHP_VERSION}"-{imap,interbase,intl,ldap,mbstring,memcache,memcached,mongodb,mysql,odbc,opcache,pcov} \
         "php${PHP_VERSION}"-{pgsql,phpdbg,pspell,readline,redis,snmp,soap,sqlite3,sybase,tidy,xdebug,xml,xsl,yaml,zip,zmq} \
    && phpdismod -v "${PHP_VERSION}" pcov \
    && mkdir -p /etc/skel/.config/composer \
    && rm -rf /var/lib/apt/lists/*

# pipx pinned via pip (apt pipx lags). --break-system-packages: install into the system interpreter
# on PEP 668; pipx then isolates every app it installs into its own venvs.
RUN python3 -m pip install --break-system-packages --no-cache-dir "pipx==${PIPX_VERSION}"

# Node.js via the NodeSource keyring repo (not `curl | bash`); npm upgraded in place to a pinned fresh
# version. The global prefix then moves to /usr/local (GitHub's ubuntu-24.04 layout) so the global npm CLIs
# below land there and `npm i -g` works as runner without sudo (ownership set with those CLIs).
# corepack provides only pnpm: yarn is the npm-installed 1.x classic, as on GitHub's ubuntu-24.04 image.
# hadolint ignore=DL3008
RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key -o /etc/apt/keyrings/nodesource.asc \
    && chmod a+r /etc/apt/keyrings/nodesource.asc \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/nodesource.asc] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" \
       > /etc/apt/sources.list.d/nodesource.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends nodejs \
    && npm install -g "npm@${NPM_VERSION}" \
    && npm config set prefix /usr/local --location=global \
    && corepack enable pnpm \
    && npm cache clean --force \
    && rm -rf /var/lib/apt/lists/*

# Docker CLI (the daemon is provided by the ARC dind sidecar). Repo key verified by fingerprint.
# hadolint ignore=DL3008
RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc \
    && grep -q 9DC858229FC7DD38854AE2D88D81803C0EBFCD88 <<< "$(gpg --show-keys --with-colons /etc/apt/keyrings/docker.asc)" \
    && chmod a+r /etc/apt/keyrings/docker.asc \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable" \
       > /etc/apt/sources.list.d/docker.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends docker-ce-cli "docker-buildx-plugin=${BUILDX_VERSION}" docker-compose-plugin \
    && rm -rf /var/lib/apt/lists/*

# GitHub CLI (workflows commonly call `gh`).
# hadolint ignore=DL3008
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli.gpg \
    && chmod a+r /etc/apt/keyrings/githubcli.gpg \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/githubcli.gpg] https://cli.github.com/packages stable main" \
       > /etc/apt/sources.list.d/github-cli.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://amazon-ecr-credential-helper-releases.s3.us-east-2.amazonaws.com/${ECR_HELPER_VERSION}/linux-amd64/docker-credential-ecr-login" -o /usr/bin/docker-credential-ecr-login \
    && echo "${ECR_HELPER_SHA256}  /usr/bin/docker-credential-ecr-login" | sha256sum -c - \
    && chmod 0755 /usr/bin/docker-credential-ecr-login

RUN curl -fsSL "https://github.com/mikefarah/yq/releases/download/v${YQ_VERSION}/yq_linux_amd64" -o /usr/local/bin/yq \
    && echo "${YQ_SHA256}  /usr/local/bin/yq" | sha256sum -c - \
    && chmod 0755 /usr/local/bin/yq

RUN curl -fsSL "https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-linux-x86_64.tar.gz" -o /tmp/cmake.tar.gz \
    && echo "${CMAKE_SHA256}  /tmp/cmake.tar.gz" | sha256sum -c - \
    && mkdir -p /opt/cmake \
    && tar -C /opt/cmake --strip-components=1 -xzf /tmp/cmake.tar.gz \
    && ln -sf /opt/cmake/bin/* /usr/local/bin/ \
    && curl -fsSL "https://github.com/Kitware/CMake/releases/download/v${CMAKE4_VERSION}/cmake-${CMAKE4_VERSION}-linux-x86_64.tar.gz" -o /tmp/cmake4.tar.gz \
    && echo "${CMAKE4_SHA256}  /tmp/cmake4.tar.gz" | sha256sum -c - \
    && mkdir -p /opt/cmake-4.x \
    && tar -C /opt/cmake-4.x --strip-components=1 -xzf /tmp/cmake4.tar.gz \
    && ln -sf /opt/cmake-4.x/bin/cmake /usr/local/bin/cmake4 \
    && rm -f /tmp/cmake.tar.gz /tmp/cmake4.tar.gz

RUN curl -fsSL "https://github.com/git-lfs/git-lfs/releases/download/v${GITLFS_VERSION}/git-lfs-linux-amd64-v${GITLFS_VERSION}.tar.gz" -o /tmp/git-lfs.tar.gz \
    && echo "${GITLFS_SHA256}  /tmp/git-lfs.tar.gz" | sha256sum -c - \
    && tar -C /tmp -xzf /tmp/git-lfs.tar.gz \
    && install -m 0755 "/tmp/git-lfs-${GITLFS_VERSION}/git-lfs" /usr/local/bin/git-lfs \
    && git-lfs install --system \
    && rm -rf /tmp/git-lfs.tar.gz "/tmp/git-lfs-${GITLFS_VERSION}"

# zstd from source (newer than apt; the binary is what actions/cache invokes).
RUN curl -fsSL "https://github.com/facebook/zstd/releases/download/v${ZSTD_VERSION}/zstd-${ZSTD_VERSION}.tar.gz" -o /tmp/zstd.tar.gz \
    && echo "${ZSTD_SHA256}  /tmp/zstd.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/zstd.tar.gz -C /tmp \
    && make -C "/tmp/zstd-${ZSTD_VERSION}/programs" -j"$(nproc)" zstd \
    && install -m 0755 "/tmp/zstd-${ZSTD_VERSION}/programs/zstd" /usr/local/bin/zstd \
    && rm -rf /tmp/zstd.tar.gz "/tmp/zstd-${ZSTD_VERSION}"

RUN curl -fsSL "https://github.com/ninja-build/ninja/releases/download/v${NINJA_VERSION}/ninja-linux.zip" -o /tmp/ninja.zip \
    && echo "${NINJA_SHA256}  /tmp/ninja.zip" | sha256sum -c - \
    && unzip -q /tmp/ninja.zip -d /usr/local/bin \
    && chmod 0755 /usr/local/bin/ninja \
    && rm -f /tmp/ninja.zip

RUN curl -fsSL "https://dl.k8s.io/release/v${KUBECTL_VERSION}/bin/linux/amd64/kubectl" -o /usr/local/bin/kubectl \
    && echo "${KUBECTL_SHA256}  /usr/local/bin/kubectl" | sha256sum -c - \
    && chmod 0755 /usr/local/bin/kubectl \
    && curl -fsSL "https://get.helm.sh/helm-v${HELM_VERSION}-linux-amd64.tar.gz" -o /tmp/helm.tar.gz \
    && echo "${HELM_SHA256}  /tmp/helm.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/helm.tar.gz -C /tmp \
    && install -m 0755 /tmp/linux-amd64/helm /usr/local/bin/helm \
    && rm -rf /tmp/helm.tar.gz /tmp/linux-amd64

RUN curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64-${AWSCLI_VERSION}.zip" -o /tmp/awscliv2.zip \
    && echo "${AWSCLI_SHA256}  /tmp/awscliv2.zip" | sha256sum -c - \
    && unzip -q /tmp/awscliv2.zip -d /tmp \
    && /tmp/aws/install \
    && curl -fsSL "https://s3.amazonaws.com/session-manager-downloads/plugin/${SSM_PLUGIN_VERSION}/ubuntu_64bit/session-manager-plugin.deb" -o /tmp/ssm.deb \
    && echo "${SSM_PLUGIN_SHA256}  /tmp/ssm.deb" | sha256sum -c - \
    && dpkg -i /tmp/ssm.deb \
    && rm -rf /tmp/awscliv2.zip /tmp/aws /tmp/ssm.deb

# Azure CLI from the Microsoft apt repo, + the azure-devops extension into a shared extension dir
# (AZURE_EXTENSION_DIR persists to runtime) — matches GitHub's ubuntu-24.04 install-azure-devops-cli.sh. The
# dir is handed to runner (uid 1001) so `az extension add` works without sudo.
ENV AZURE_EXTENSION_DIR=/opt/az/azcliextensions
# hadolint ignore=DL3008
RUN curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /etc/apt/keyrings/microsoft.gpg \
    && chmod a+r /etc/apt/keyrings/microsoft.gpg \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ noble main" \
       > /etc/apt/sources.list.d/azure-cli.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends azure-cli \
    && mkdir -p "${AZURE_EXTENSION_DIR}" \
    && az extension add -n azure-devops \
    && chown -R 1001:1001 "${AZURE_EXTENSION_DIR}" \
    && rm -rf /var/lib/apt/lists/*

# Google Cloud CLI from the Google apt repo.
# hadolint ignore=DL3008
RUN curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | gpg --dearmor -o /etc/apt/keyrings/cloud.google.gpg \
    && chmod a+r /etc/apt/keyrings/cloud.google.gpg \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" \
       > /etc/apt/sources.list.d/google-cloud-sdk.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends google-cloud-cli \
    && rm -rf /var/lib/apt/lists/*

# Eclipse Temurin JDKs 8/11/17/21/25 (matching GitHub's ubuntu-24.04) from the Adoptium apt repo; default 17.
# The JDK trees go to runner (GitHub's ubuntu-24.04 makes /usr/lib/jvm world-writable instead), so a job can
# modify a JDK without sudo. Each cacerts links to the shared /etc/ssl/certs/adoptium/cacerts, which
# stays root-owned (adoptium-ca-certificates regenerates it), so `keytool -cacerts` imports need sudo.
# hadolint ignore=DL3008
RUN curl -fsSL https://packages.adoptium.net/artifactory/api/gpg/key/public | gpg --dearmor -o /etc/apt/keyrings/adoptium.gpg \
    && chmod a+r /etc/apt/keyrings/adoptium.gpg \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/adoptium.gpg] https://packages.adoptium.net/artifactory/deb noble main" \
       > /etc/apt/sources.list.d/adoptium.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends java-common temurin-8-jdk temurin-11-jdk temurin-17-jdk temurin-21-jdk temurin-25-jdk \
    && update-java-alternatives -s temurin-17-jdk-amd64 \
    && for n in 8 11 17 21 25; do chown -R 1001:1001 "$(readlink -f "/usr/lib/jvm/temurin-${n}-jdk-amd64")" || exit 1; done \
    && rm -rf /var/lib/apt/lists/*

# Java toolcache (as GitHub's ubuntu-24.04 install-java-tools.sh): Java_Temurin-Hotspot_jdk/<semver>/x64 links
# each installed JDK + an x64.complete marker, so actions/setup-java (distribution: temurin) gets a
# cache hit. The version is read from the JDK's release file, normalised to semver like upstream.
RUN for n in 8 11 17 21 25; do \
      jdk="/usr/lib/jvm/temurin-${n}-jdk-amd64"; \
      v="$(grep '^SEMANTIC' "${jdk}/release" | cut -d= -f2 | tr -d '"' | tr '+' '-')"; \
      if [ -z "$v" ]; then v="$("${jdk}/bin/java" -fullversion 2>&1 | tr -d '"' | tr '+' '-' | awk '{print $4}')"; fi; \
      if grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' <<< "$v"; then v="$(echo "$v" | sed -E 's/\.[0-9]+-/-/')"; fi; \
      if grep -Eq '^[0-9]+-' <<< "$v"; then v="$(echo "$v" | sed -E 's/-/.0-/')"; fi; \
      if grep -Eq '^[0-9]+\.[0-9]+-' <<< "$v"; then v="$(echo "$v" | sed -E 's/-/.0-/')"; fi; \
      grep -Eq "^${n}\.[0-9]+\.[0-9]+-[0-9]+" <<< "$v" || { echo "bad Java ${n} version: '${v}'" >&2; exit 1; }; \
      d="/opt/hostedtoolcache/Java_Temurin-Hotspot_jdk/${v}"; \
      mkdir -p "$d" && ln -s "$jdk" "$d/x64" && touch "$d/x64.complete" || exit 1; \
    done \
    && chown -R 1001:1001 /opt/hostedtoolcache
ENV JAVA_HOME=/usr/lib/jvm/temurin-17-jdk-amd64 \
    JAVA_HOME_8_X64=/usr/lib/jvm/temurin-8-jdk-amd64 \
    JAVA_HOME_11_X64=/usr/lib/jvm/temurin-11-jdk-amd64 \
    JAVA_HOME_17_X64=/usr/lib/jvm/temurin-17-jdk-amd64 \
    JAVA_HOME_21_X64=/usr/lib/jvm/temurin-21-jdk-amd64 \
    JAVA_HOME_25_X64=/usr/lib/jvm/temurin-25-jdk-amd64

# Databases: PostgreSQL 16 (PGDG repo) + MySQL 8.0 (Ubuntu) — clients and servers (parity). Neither
# server runs by default. MySQL root gets GitHub's ubuntu-24.04 documented password ("root", install-mysql.sh)
# via a debconf preseed, applied by the package while it initialises the data dir (no server needed).
# The postinst leaves /run/mysqld at 0700 (a systemd host recreates it at boot; a container image
# keeps it), which locks non-root clients out of the socket — reset it to the init script's 0755.
COPY <<'EOF' /tmp/mysql.preseed
mysql-server mysql-server/root_password password root
mysql-server mysql-server/root_password_again password root
EOF

# hadolint ignore=DL3008
RUN debconf-set-selections /tmp/mysql.preseed \
    && rm -f /tmp/mysql.preseed \
    && curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /etc/apt/keyrings/pgdg.gpg \
    && chmod a+r /etc/apt/keyrings/pgdg.gpg \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt noble-pgdg main" \
       > /etc/apt/sources.list.d/pgdg.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends postgresql-16 postgresql-client-16 mysql-server mysql-client \
    && install -d -m 0755 -o mysql -g root /run/mysqld \
    && rm -rf /var/lib/apt/lists/*

# Google Chrome + matching ChromeDriver (Chrome for Testing). Chrome floats to latest stable (apt);
# the driver is the latest patch of the installed MAJOR.MINOR.BUILD, as GitHub's install-google-chrome.sh
# does: Chrome for Testing does not publish every apt patch (159.0.8154.58 shipped without a driver).
# hadolint ignore=DL3008
RUN curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /etc/apt/keyrings/google-chrome.gpg \
    && chmod a+r /etc/apt/keyrings/google-chrome.gpg \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" \
       > /etc/apt/sources.list.d/google-chrome.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends google-chrome-stable \
    && CHROME_BUILD="$(google-chrome-stable --product-version)" && CHROME_BUILD="${CHROME_BUILD%.*}" \
    && DRIVER_URL="$(curl -fsSL https://googlechromelabs.github.io/chrome-for-testing/latest-patch-versions-per-build-with-downloads.json \
         | jq -er --arg b "$CHROME_BUILD" '.builds[$b].downloads.chromedriver[] | select(.platform == "linux64") | .url')" \
    && curl -fsSL "$DRIVER_URL" -o /tmp/chromedriver.zip \
    && unzip -q /tmp/chromedriver.zip -d /tmp \
    && mkdir -p /usr/local/share/chromedriver-linux64 \
    && install -m 0755 /tmp/chromedriver-linux64/chromedriver /usr/local/share/chromedriver-linux64/chromedriver \
    && ln -s /usr/local/share/chromedriver-linux64/chromedriver /usr/local/bin/chromedriver \
    && rm -rf /tmp/chromedriver.zip /tmp/chromedriver-linux64 /var/lib/apt/lists/*

# Chromium snapshot into /usr/local/share/chromium + chromium/chromium-browser links (as GitHub's ubuntu-24.04 image).
RUN curl -fsSL "https://www.googleapis.com/download/storage/v1/b/chromium-browser-snapshots/o/Linux_x64%2F${CHROMIUM_REVISION}%2Fchrome-linux.zip?alt=media" -o /tmp/chromium.zip \
    && echo "${CHROMIUM_SHA256}  /tmp/chromium.zip" | sha256sum -c - \
    && mkdir -p /usr/local/share/chromium \
    && unzip -q /tmp/chromium.zip -d /usr/local/share/chromium \
    && ln -s /usr/local/share/chromium/chrome-linux/chrome /usr/bin/chromium \
    && ln -s /usr/local/share/chromium/chrome-linux/chrome /usr/bin/chromium-browser \
    && rm -f /tmp/chromium.zip

# Microsoft Edge + matching msedgedriver (reuses the Microsoft keyring from the Azure CLI step).
# hadolint ignore=DL3008
RUN echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/edge stable main" \
       > /etc/apt/sources.list.d/microsoft-edge.list \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends microsoft-edge-stable \
    && EDGE_VER="$(microsoft-edge-stable --version | grep -oE '[0-9]+(\.[0-9]+){3}')" \
    && curl -fsSL "https://msedgedriver.microsoft.com/${EDGE_VER}/edgedriver_linux64.zip" -o /tmp/edgedriver.zip \
    && unzip -q /tmp/edgedriver.zip -d /tmp/edgedriver \
    && mkdir -p /usr/local/share/edge_driver \
    && install -m 0755 /tmp/edgedriver/msedgedriver /usr/local/share/edge_driver/msedgedriver \
    && ln -s /usr/local/share/edge_driver/msedgedriver /usr/local/bin/msedgedriver \
    && rm -rf /tmp/edgedriver.zip /tmp/edgedriver /var/lib/apt/lists/*

# Firefox from the Mozilla apt repo (not the Ubuntu snap transitional package), pinned above it,
# plus pinned geckodriver (SHA256).
# hadolint ignore=DL3008
RUN curl -fsSL https://packages.mozilla.org/apt/repo-signing-key.gpg -o /etc/apt/keyrings/packages.mozilla.org.asc \
    && chmod a+r /etc/apt/keyrings/packages.mozilla.org.asc \
    && echo "deb [arch=${TARGETARCH} signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main" \
       > /etc/apt/sources.list.d/mozilla.list \
    && printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' > /etc/apt/preferences.d/mozilla \
    && apt-get-update-retry \
    && apt-get install -y --no-install-recommends firefox \
    && curl -fsSL "https://github.com/mozilla/geckodriver/releases/download/v${GECKODRIVER_VERSION}/geckodriver-v${GECKODRIVER_VERSION}-linux64.tar.gz" -o /tmp/geckodriver.tar.gz \
    && echo "${GECKODRIVER_SHA256}  /tmp/geckodriver.tar.gz" | sha256sum -c - \
    && mkdir -p /usr/local/share/gecko_driver \
    && tar -xzf /tmp/geckodriver.tar.gz -C /usr/local/share/gecko_driver geckodriver \
    && chmod 0755 /usr/local/share/gecko_driver/geckodriver \
    && ln -s /usr/local/share/gecko_driver/geckodriver /usr/local/bin/geckodriver \
    && rm -rf /tmp/geckodriver.tar.gz /var/lib/apt/lists/*

RUN mkdir -p /usr/share/java \
    && curl -fsSL "https://github.com/SeleniumHQ/selenium/releases/download/selenium-${SELENIUM_VERSION}/selenium-server-${SELENIUM_VERSION}.jar" -o /usr/share/java/selenium-server.jar \
    && echo "${SELENIUM_SHA256}  /usr/share/java/selenium-server.jar" | sha256sum -c - \
    && printf '#!/usr/bin/env bash\nexec java -jar /usr/share/java/selenium-server.jar "$@"\n' > /usr/local/bin/selenium-server \
    && chmod 0755 /usr/local/bin/selenium-server

# DevOps single-binary tools (pinned + SHA256). bazelisk is installed as `bazel`.
RUN curl -fsSL "https://github.com/bazelbuild/bazelisk/releases/download/v${BAZELISK_VERSION}/bazelisk-linux-amd64" -o /usr/local/bin/bazel \
    && echo "${BAZELISK_SHA256}  /usr/local/bin/bazel" | sha256sum -c - && chmod 0755 /usr/local/bin/bazel && ln -s bazel /usr/local/bin/bazelisk \
    && curl -fsSL "https://github.com/kubernetes-sigs/kind/releases/download/v${KIND_VERSION}/kind-linux-amd64" -o /usr/local/bin/kind \
    && echo "${KIND_SHA256}  /usr/local/bin/kind" | sha256sum -c - && chmod 0755 /usr/local/bin/kind \
    && curl -fsSL "https://github.com/kubernetes/minikube/releases/download/v${MINIKUBE_VERSION}/minikube-linux-amd64" -o /usr/local/bin/minikube \
    && echo "${MINIKUBE_SHA256}  /usr/local/bin/minikube" | sha256sum -c - && chmod 0755 /usr/local/bin/minikube \
    && curl -fsSL "https://github.com/Azure/bicep/releases/download/v${BICEP_VERSION}/bicep-linux-x64" -o /usr/local/bin/bicep \
    && echo "${BICEP_SHA256}  /usr/local/bin/bicep" | sha256sum -c - && chmod 0755 /usr/local/bin/bicep

# DevOps archive tools (pinned + SHA256): kustomize, packer, azcopy.
RUN curl -fsSL "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2Fv${KUSTOMIZE_VERSION}/kustomize_v${KUSTOMIZE_VERSION}_linux_amd64.tar.gz" -o /tmp/kustomize.tgz \
    && echo "${KUSTOMIZE_SHA256}  /tmp/kustomize.tgz" | sha256sum -c - && tar -xzf /tmp/kustomize.tgz -C /usr/local/bin kustomize \
    && curl -fsSL "https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_linux_amd64.zip" -o /tmp/packer.zip \
    && echo "${PACKER_SHA256}  /tmp/packer.zip" | sha256sum -c - && unzip -q -o /tmp/packer.zip -d /usr/local/bin packer \
    && curl -fsSL "https://github.com/Azure/azure-storage-azcopy/releases/download/v${AZCOPY_VERSION}/azcopy_linux_amd64_${AZCOPY_VERSION}.tar.gz" -o /tmp/azcopy.tgz \
    && echo "${AZCOPY_SHA256}  /tmp/azcopy.tgz" | sha256sum -c - && tar -xzf /tmp/azcopy.tgz -C /tmp \
    && install -m 0755 "/tmp/azcopy_linux_amd64_${AZCOPY_VERSION}/azcopy" /usr/local/bin/azcopy \
    && ln -s azcopy /usr/local/bin/azcopy10 \
    && rm -rf /tmp/kustomize.tgz /tmp/packer.zip /tmp/azcopy.tgz "/tmp/azcopy_linux_amd64_${AZCOPY_VERSION}"

# Ansible + yamllint via pipx into the shared $PIPX_HOME/$PIPX_BIN_DIR (/opt/pipx, /opt/pipx_bin — as
# GitHub's ubuntu-24.04); Newman, Parcel, yarn & co. via npm into the /usr/local prefix; Fastlane via gem.
# The pipx and npm global dirs are handed to runner (uid 1001, created later) in this same layer, so
# `pipx install` / `npm i -g` work without sudo — chmod 777 as upstream would also open them to others.
# /usr/local/bin itself is made world-writable (0777, as GitHub's ubuntu-24.04 install-nodejs.sh) so global
# CLIs can link their bins there. It is first in sudo's secure_path and holds the root-owned systemctl
# shim, so any uid can plant a command root then runs: acceptable only because runner already has
# passwordless sudo and the container runs nothing but the job. Directory only (no -R): chmod -R would
# copy every binary into a new layer.
# DL3013: pipx installs apps (not pip libs); versions track latest via weekly rebuild, like apt/npm.
# hadolint ignore=DL3013
RUN pipx install --include-deps ansible \
    && pipx install yamllint \
    && npm install -g "newman@${NEWMAN_VERSION}" "parcel@${PARCEL_VERSION}" "lerna@${LERNA_VERSION}" "n@${N_VERSION}" \
         "typescript@${TYPESCRIPT_VERSION}" "webpack@${WEBPACK_VERSION}" "webpack-cli@${WEBPACK_CLI_VERSION}" \
         "grunt@${GRUNT_VERSION}" "gulp@${GULP_VERSION}" "yarn@${YARN_VERSION}" \
    && npm cache clean --force \
    && chown -R 1001:1001 "${PIPX_HOME}" "${PIPX_BIN_DIR}" /usr/local/lib/node_modules \
    && chmod 0777 /usr/local/bin \
    && gem install --no-document fastlane -v "${FASTLANE_VERSION}" \
    && gem install --no-document multi_json -v "${MULTIJSON_VERSION}"

RUN curl -fsSL "https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz" -o /tmp/maven.tar.gz \
    && echo "${MAVEN_SHA512}  /tmp/maven.tar.gz" | sha512sum -c - \
    && tar -xzf /tmp/maven.tar.gz -C /opt \
    && ln -s "/opt/apache-maven-${MAVEN_VERSION}/bin/mvn" /usr/local/bin/mvn \
    && curl -fsSL "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip" -o /tmp/gradle.zip \
    && echo "${GRADLE_SHA256}  /tmp/gradle.zip" | sha256sum -c - \
    && unzip -q /tmp/gradle.zip -d /opt \
    && ln -s "/opt/gradle-${GRADLE_VERSION}/bin/gradle" /usr/local/bin/gradle \
    && rm -f /tmp/maven.tar.gz /tmp/gradle.zip

RUN curl -fsSL "https://getcomposer.org/download/${COMPOSER_VERSION}/composer.phar" -o /usr/bin/composer \
    && echo "${COMPOSER_SHA256}  /usr/bin/composer" | sha256sum -c - && chmod 0755 /usr/bin/composer \
    && curl -fsSL "https://phar.phpunit.de/phpunit-${PHPUNIT_VERSION}.phar" -o /usr/local/bin/phpunit \
    && echo "${PHPUNIT_SHA256}  /usr/local/bin/phpunit" | sha256sum -c - && chmod 0755 /usr/local/bin/phpunit

RUN curl -fsSL "https://github.com/pulumi/pulumi/releases/download/v${PULUMI_VERSION}/pulumi-v${PULUMI_VERSION}-linux-x64.tar.gz" -o /tmp/pulumi.tar.gz \
    && echo "${PULUMI_SHA256}  /tmp/pulumi.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/pulumi.tar.gz -C /opt \
    && rm -f /tmp/pulumi.tar.gz

RUN curl -fsSL "https://github.com/opentofu/opentofu/releases/download/v${OPENTOFU_VERSION}/tofu_${OPENTOFU_VERSION}_linux_amd64.zip" -o /tmp/tofu.zip \
    && echo "${OPENTOFU_SHA256}  /tmp/tofu.zip" | sha256sum -c - \
    && unzip -q -o /tmp/tofu.zip tofu -d /usr/local/bin \
    && chmod 0755 /usr/local/bin/tofu \
    && rm -f /tmp/tofu.zip

RUN curl -fsSL "https://julialang-s3.julialang.org/bin/linux/x64/${JULIA_VERSION%.*}/julia-${JULIA_VERSION}-linux-x86_64.tar.gz" -o /tmp/julia.tar.gz \
    && echo "${JULIA_SHA256}  /tmp/julia.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/julia.tar.gz -C /opt \
    && ln -s "/opt/julia-${JULIA_VERSION}/bin/julia" /usr/local/bin/julia \
    && curl -fsSL "https://github.com/JetBrains/kotlin/releases/download/v${KOTLIN_VERSION}/kotlin-compiler-${KOTLIN_VERSION}.zip" -o /tmp/kotlin.zip \
    && echo "${KOTLIN_SHA256}  /tmp/kotlin.zip" | sha256sum -c - \
    && unzip -q /tmp/kotlin.zip -d /opt \
    && ln -s /opt/kotlinc/bin/kotlin /usr/local/bin/kotlin \
    && ln -s /opt/kotlinc/bin/kotlinc /usr/local/bin/kotlinc \
    && rm -f /tmp/julia.tar.gz /tmp/kotlin.zip

# Swift toolchain (pinned tarball + SHA256) into /opt/swift; bin on PATH and $SWIFT_PATH via ENV; the
# libsourcekitdInProc.so link in /usr/local/lib is what GitHub's ubuntu-24.04 provides for SourceKit-LSP tooling.
RUN curl -fsSL "https://download.swift.org/swift-${SWIFT_VERSION}-release/ubuntu2404/swift-${SWIFT_VERSION}-RELEASE/swift-${SWIFT_VERSION}-RELEASE-ubuntu24.04.tar.gz" -o /tmp/swift.tar.gz \
    && echo "${SWIFT_SHA256}  /tmp/swift.tar.gz" | sha256sum -c - \
    && mkdir -p /opt/swift \
    && tar -xzf /tmp/swift.tar.gz -C /opt/swift --strip-components=1 \
    && ln -s /opt/swift/usr/lib/libsourcekitdInProc.so /usr/local/lib/libsourcekitdInProc.so \
    && rm -f /tmp/swift.tar.gz

RUN mkdir -p /opt/microsoft/powershell/7 \
    && curl -fsSL "https://github.com/PowerShell/PowerShell/releases/download/v${POWERSHELL_VERSION}/powershell-${POWERSHELL_VERSION}-linux-x64.tar.gz" -o /tmp/pwsh.tar.gz \
    && echo "${POWERSHELL_SHA256}  /tmp/pwsh.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/pwsh.tar.gz -C /opt/microsoft/powershell/7 \
    && chmod +x /opt/microsoft/powershell/7/pwsh \
    && ln -s /opt/microsoft/powershell/7/pwsh /usr/local/bin/pwsh \
    && rm -f /tmp/pwsh.tar.gz \
    && pwsh -NoProfile -Command "Set-PSRepository -Name PSGallery -InstallationPolicy Trusted; \
       Install-Module -Name Az -RequiredVersion 15.6.1 -Scope AllUsers -Force; \
       Install-Module -Name Microsoft.Graph -RequiredVersion 2.41.2 -Scope AllUsers -Force; \
       Install-Module -Name Pester -RequiredVersion 5.9.0 -Scope AllUsers -Force; \
       Install-Module -Name PSScriptAnalyzer -RequiredVersion 1.25.0 -Scope AllUsers -Force"

# ghcup's tree is handed to runner (GitHub's ubuntu-24.04 makes it world-writable) so `ghcup install` works
# without sudo; ~/.ghcup links to it (see the user setup below), as on GitHub's ubuntu-24.04 image.
ENV GHCUP_INSTALL_BASE_PREFIX=/usr/local
RUN curl -fsSL "https://downloads.haskell.org/ghcup/${GHCUP_VERSION}/x86_64-linux-ghcup-${GHCUP_VERSION}" -o /usr/local/bin/ghcup \
    && echo "${GHCUP_SHA256}  /usr/local/bin/ghcup" | sha256sum -c - \
    && chmod 0755 /usr/local/bin/ghcup \
    && ghcup install ghc "${GHC_VERSION}" --set \
    && ghcup install cabal "${CABAL_VERSION}" --set \
    && ghcup install stack "${STACK_VERSION}" --set \
    && chown -R 1001:1001 /usr/local/.ghcup

# .NET SDKs into /usr/share/dotnet — DOTNET_ROOT and actions/setup-dotnet's default Linux install dir,
# so setup-dotnet finds the preinstalled SDKs and adds new ones next to them (dir owned by runner, uid
# 1001, in this same layer). /usr/lib/dotnet stays as a compat link. nbgv goes to /etc/skel/.dotnet/tools
# (copied to ~runner on user creation; on PATH), as GitHub's ubuntu-24.04 image does with its dotnet tools.
# The SDK patch list is bumped manually (no Renovate datasource for the exact-patch set).
RUN curl -fsSL "https://raw.githubusercontent.com/dotnet/install-scripts/${DOTNET_INSTALL_COMMIT}/src/dotnet-install.sh" -o /tmp/dotnet-install.sh \
    && echo "${DOTNET_INSTALL_SHA256}  /tmp/dotnet-install.sh" | sha256sum -c - \
    && chmod +x /tmp/dotnet-install.sh \
    && for v in 8.0.134 8.0.206 8.0.319 8.0.428 9.0.124 9.0.205 9.0.321 10.0.116 10.0.204 10.0.303 10.0.405 11.0.101; do \
         /tmp/dotnet-install.sh --version "${v}" --install-dir "${DOTNET_ROOT}" --no-path || exit 1; \
       done \
    && ln -s "${DOTNET_ROOT}/dotnet" /usr/local/bin/dotnet \
    && ln -s "${DOTNET_ROOT}" /usr/lib/dotnet \
    && "${DOTNET_ROOT}/dotnet" tool install --tool-path /etc/skel/.dotnet/tools nbgv \
    && chown -R 1001:1001 "${DOTNET_ROOT}" \
    && rm -rf /tmp/dotnet-install.sh /root/.dotnet /root/.nuget /tmp/NuGetScratch*

# Miniconda (batch install at $CONDA). As on GitHub's ubuntu-24.04, only `conda` itself is linked into
# /usr/bin; $CONDA/bin (its python, pip) stays off PATH so it doesn't shadow the system Python. Owned
# by runner (GitHub's ubuntu-24.04 makes /usr/share world-writable) so conda can update its base without sudo.
RUN curl -fsSL "https://repo.anaconda.com/miniconda/Miniconda3-${MINICONDA_VERSION}-Linux-x86_64.sh" -o /tmp/miniconda.sh \
    && echo "${MINICONDA_SHA256}  /tmp/miniconda.sh" | sha256sum -c - \
    && bash /tmp/miniconda.sh -b -p /usr/share/miniconda \
    && ln -s /usr/share/miniconda/bin/conda /usr/bin/conda \
    && chown -R 1001:1001 /usr/share/miniconda \
    && rm -f /tmp/miniconda.sh

RUN curl -fsSL "https://github.com/aws/aws-sam-cli/releases/download/v${SAM_VERSION}/aws-sam-cli-linux-x86_64.zip" -o /tmp/sam.zip \
    && echo "${SAM_SHA256}  /tmp/sam.zip" | sha256sum -c - \
    && unzip -q /tmp/sam.zip -d /tmp/sam-install \
    && /tmp/sam-install/install \
    && rm -rf /tmp/sam.zip /tmp/sam-install

# Unprivileged runner (+sudo for setup-* steps) and a toolcache writable by the runner user.
# UID pinned to 1001 (same as the official ARC runner image) — dind volume permissions rely on it.
# docker group pinned to gid 123 — the gid the ARC dind sidecar creates docker.sock with, so the
# runner user can reach the daemon socket instead of getting permission denied. GID pinned to 1001 too:
# earlier layers hand dirs (dotnet, npm/pipx globals, toolcache) to 1001:1001 before the user exists.
# /etc/skel/.config/configstore (as GitHub's ubuntu-24.04 image) exists for $XDG_CONFIG_HOME tools that expect it.
# The shared tool homes are linked into ~runner through /etc/skel, so tools and scripts that assume
# their default home dir (~/.cargo, ~/.rustup, ~/.ghcup, ~/.nvm) find them, as on GitHub's ubuntu-24.04 image.
RUN mkdir -p /etc/skel/.config/configstore \
    && ln -s /usr/local/cargo /etc/skel/.cargo \
    && ln -s /usr/local/rustup /etc/skel/.rustup \
    && ln -s /usr/local/.ghcup /etc/skel/.ghcup \
    && ln -s /usr/local/nvm /etc/skel/.nvm \
    && groupadd -g 1001 runner \
    && useradd -m -u 1001 -g 1001 -s /bin/bash runner \
    && groupadd -g 123 docker \
    && usermod -aG sudo,docker runner \
    && echo "runner ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/runner \
    && chmod 0440 /etc/sudoers.d/runner \
    && mkdir -p /opt/hostedtoolcache \
    && chown runner:runner /opt/hostedtoolcache

WORKDIR /home/runner

# Actions runner (TARGETARCH amd64 -> x64), tarball verified by SHA256. Strip bundled npm/npx/corepack
# from the node runtimes: the runner executes actions via `node`, its npm is unneeded and pulls HIGH
# CVEs; node20/node24 themselves are required (using: node20/node24). A fix rather than an ignore.
RUN RUNNER_ARCH="${TARGETARCH/amd64/x64}" \
    && curl -fsSL "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-${RUNNER_ARCH}-${RUNNER_VERSION}.tar.gz" -o runner.tar.gz \
    && echo "${RUNNER_SHA256}  runner.tar.gz" | sha256sum -c - \
    && tar xzf runner.tar.gz \
    && rm runner.tar.gz \
    && ./bin/installdependencies.sh \
    && rm -rf /var/lib/apt/lists/* \
    && for d in /home/runner/externals/node*/; do \
         rm -rf "${d}lib/node_modules/npm" "${d}lib/node_modules/corepack" \
                "${d}bin/npm" "${d}bin/npx" "${d}bin/corepack"; \
       done \
    && chown -R runner:runner /home/runner

# Action archive cache (matches GitHub's ubuntu-24.04 install-actions-cache.sh): prebundled action tarballs
# the runner resolves offline via $ACTIONS_RUNNER_ACTION_ARCHIVE_CACHE. Pinned tarball + SHA256.
RUN mkdir -p /opt/actionarchivecache \
    && curl -fsSL "https://github.com/actions/action-versions/releases/download/v${ACTION_ARCHIVE_CACHE_VERSION}/action-versions.tar.gz" -o /tmp/action-versions.tar.gz \
    && echo "${ACTION_ARCHIVE_CACHE_SHA256}  /tmp/action-versions.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/action-versions.tar.gz -C /opt/actionarchivecache \
    && rm -f /tmp/action-versions.tar.gz \
    && chown -R runner:runner /opt/actionarchivecache

# Prebake the Python toolcache: tarball for the exact version from the manifest, SHA256 check, then
# the bundled setup.sh (installs into $AGENT_TOOLSDIRECTORY/Python/<v>/x64 + a .complete marker for
# the setup-python cache hit).
# DL3003: setup.sh uses relative paths, a per-version WORKDIR inside the loop is impractical.
# hadolint ignore=DL3003
RUN PY_ARCH="${TARGETARCH/amd64/x64}" \
    && declare -A PY_SHA=( \
         ["${PYTHON_310}"]="${PYTHON_310_SHA256}" \
         ["${PYTHON_311}"]="${PYTHON_311_SHA256}" \
         ["${PYTHON_312}"]="${PYTHON_312_SHA256}" \
         ["${PYTHON_313}"]="${PYTHON_313_SHA256}" \
         ["${PYTHON_314}"]="${PYTHON_314_SHA256}" \
         ["${PYTHON_315}"]="${PYTHON_315_SHA256}" \
       ) \
    && manifest="$(curl -fsSL https://raw.githubusercontent.com/actions/python-versions/main/versions-manifest.json)" \
    && for v in "${PYTHON_310}" "${PYTHON_311}" "${PYTHON_312}" "${PYTHON_313}" "${PYTHON_314}" "${PYTHON_315}"; do \
         echo "== prebake Python ${v} ==" \
         && url="$(printf '%s' "${manifest}" | PY_V="${v}" PY_A="${PY_ARCH}" python3 -c 'import json,os,sys; d=json.load(sys.stdin); print(next(f["download_url"] for r in d if r["version"]==os.environ["PY_V"] for f in r["files"] if f["platform"]=="linux" and f["arch"]==os.environ["PY_A"] and f["platform_version"]=="24.04"))')" \
         && work="/tmp/py-${v}" \
         && mkdir -p "${work}" \
         && curl -fsSL "${url}" -o "/tmp/py-${v}.tar.gz" \
         && echo "${PY_SHA[${v}]}  /tmp/py-${v}.tar.gz" | sha256sum -c - \
         && tar xzf "/tmp/py-${v}.tar.gz" -C "${work}" \
         && ( cd "${work}" && bash ./setup.sh ) \
         && py="/opt/hostedtoolcache/Python/${v}/x64/bin/python3" \
         && if PIP_ROOT_USER_ACTION=ignore "${py}" -m pip show setuptools >/dev/null 2>&1; then \
              PIP_ROOT_USER_ACTION=ignore "${py}" -m pip install --quiet --no-warn-script-location \
                --upgrade "setuptools==${SETUPTOOLS_VERSION}"; \
            fi \
         && rm -rf "${work}" "/tmp/py-${v}.tar.gz" || exit 1; \
       done \
    && rm -rf /tmp/* \
    && find /opt/hostedtoolcache/Python -depth -type d -name __pycache__ -exec rm -rf {} + \
    && chown -R runner:runner /opt/hostedtoolcache

# Prebake the Go toolcache (matches setup-go): go.dev tarball for the exact version + SHA256, the
# contents of go/ go into $RUNNER_TOOL_CACHE/go/<v>/x64 + a <v>/x64.complete marker (setup-go layout
# for the cache hit). 1.26 is also symlinked to /usr/local/go and put on PATH as the default `go`
# (GitHub's ubuntu-24.04 image likewise exposes a cached Go as its system Go) — so tools that assume
# a system Go (e.g. pre-commit golang hooks) work without downloading a toolchain.
RUN GO_ARCH="${TARGETARCH/amd64/x64}" \
    && declare -A GO_SHA=( \
         ["${GO_125}"]="${GO_125_SHA256}" \
         ["${GO_126}"]="${GO_126_SHA256}" \
         ["${GO_127}"]="${GO_127_SHA256}" \
       ) \
    && for v in "${GO_125}" "${GO_126}" "${GO_127}"; do \
         echo "== prebake Go ${v} ==" \
         && curl -fsSL "https://go.dev/dl/go${v}.linux-amd64.tar.gz" -o "/tmp/go-${v}.tar.gz" \
         && echo "${GO_SHA[${v}]}  /tmp/go-${v}.tar.gz" | sha256sum -c - \
         && dest="/opt/hostedtoolcache/go/${v}/${GO_ARCH}" \
         && mkdir -p "${dest}" \
         && tar xzf "/tmp/go-${v}.tar.gz" -C "${dest}" --strip-components=1 \
         && touch "/opt/hostedtoolcache/go/${v}/${GO_ARCH}.complete" \
         && rm -f "/tmp/go-${v}.tar.gz" || exit 1; \
       done \
    && rm -rf /tmp/* \
    && ln -sfn "/opt/hostedtoolcache/go/${GO_126}/x64" /usr/local/go \
    && chown -R runner:runner /opt/hostedtoolcache/go

# Prebake the Node toolcache (matches setup-node): nodejs.org tarball + SHA256 into
# $RUNNER_TOOL_CACHE/node/<v>/x64 + a <v>/x64.complete marker (setup-node layout, offline cache hit).
RUN NODE_ARCH="${TARGETARCH/amd64/x64}" \
    && declare -A NODE_SHA=( \
         ["${NODE_TC_22}"]="${NODE_TC_22_SHA256}" \
         ["${NODE_TC_24}"]="${NODE_TC_24_SHA256}" \
         ["${NODE_TC_26}"]="${NODE_TC_26_SHA256}" \
       ) \
    && for v in "${NODE_TC_22}" "${NODE_TC_24}" "${NODE_TC_26}"; do \
         echo "== prebake Node ${v} ==" \
         && curl -fsSL "https://nodejs.org/dist/v${v}/node-v${v}-linux-x64.tar.gz" -o "/tmp/node-${v}.tar.gz" \
         && echo "${NODE_SHA[${v}]}  /tmp/node-${v}.tar.gz" | sha256sum -c - \
         && dest="/opt/hostedtoolcache/node/${v}/${NODE_ARCH}" \
         && mkdir -p "${dest}" \
         && tar -xzf "/tmp/node-${v}.tar.gz" -C "${dest}" --strip-components=1 \
         && touch "/opt/hostedtoolcache/node/${v}/${NODE_ARCH}.complete" \
         && rm -f "/tmp/node-${v}.tar.gz" || exit 1; \
       done \
    && rm -rf /tmp/* \
    && chown -R runner:runner /opt/hostedtoolcache/node

# Prebake the Ruby toolcache (matches ruby/setup-ruby): ruby-builder tarball (top-level x64/) + SHA256
# into $RUNNER_TOOL_CACHE/Ruby/<v>/x64 + a <v>/x64.complete marker (offline cache hit).
RUN declare -A RUBY_SHA=( \
         ["${RUBY_32}"]="${RUBY_32_SHA256}" \
         ["${RUBY_33}"]="${RUBY_33_SHA256}" \
         ["${RUBY_34}"]="${RUBY_34_SHA256}" \
         ["${RUBY_40}"]="${RUBY_40_SHA256}" \
       ) \
    && for v in "${RUBY_32}" "${RUBY_33}" "${RUBY_34}" "${RUBY_40}"; do \
         echo "== prebake Ruby ${v} ==" \
         && curl -fsSL "https://github.com/ruby/ruby-builder/releases/download/ruby-${v}/ruby-${v}-ubuntu-24.04-x64.tar.gz" -o "/tmp/ruby-${v}.tar.gz" \
         && echo "${RUBY_SHA[${v}]}  /tmp/ruby-${v}.tar.gz" | sha256sum -c - \
         && mkdir -p "/opt/hostedtoolcache/Ruby/${v}" \
         && tar -xzf "/tmp/ruby-${v}.tar.gz" -C "/opt/hostedtoolcache/Ruby/${v}" \
         && touch "/opt/hostedtoolcache/Ruby/${v}/x64.complete" \
         && rm -f "/tmp/ruby-${v}.tar.gz" || exit 1; \
       done \
    && rm -rf /tmp/* \
    && chown -R runner:runner /opt/hostedtoolcache/Ruby

# Prebake the PyPy toolcache (matches actions/setup-pypy): downloads.python.org tarball + SHA256 into
# $RUNNER_TOOL_CACHE/PyPy/<python-version>/x64 (dir named by Python-compat version) + x64.complete.
RUN declare -A PYPY_FILE=( \
         ["${PYPY_39}"]="${PYPY_39_FILE}" \
         ["${PYPY_310}"]="${PYPY_310_FILE}" \
         ["${PYPY_311}"]="${PYPY_311_FILE}" \
       ) \
    && declare -A PYPY_SHA=( \
         ["${PYPY_39}"]="${PYPY_39_SHA256}" \
         ["${PYPY_310}"]="${PYPY_310_SHA256}" \
         ["${PYPY_311}"]="${PYPY_311_SHA256}" \
       ) \
    && for v in "${PYPY_39}" "${PYPY_310}" "${PYPY_311}"; do \
         echo "== prebake PyPy ${v} ==" \
         && curl -fsSL "https://downloads.python.org/pypy/${PYPY_FILE[${v}]}" -o "/tmp/pypy-${v}.tar" \
         && echo "${PYPY_SHA[${v}]}  /tmp/pypy-${v}.tar" | sha256sum -c - \
         && dest="/opt/hostedtoolcache/PyPy/${v}/x64" \
         && mkdir -p "${dest}" \
         && tar -xf "/tmp/pypy-${v}.tar" -C "${dest}" --strip-components=1 \
         && touch "/opt/hostedtoolcache/PyPy/${v}/x64.complete" \
         && rm -f "/tmp/pypy-${v}.tar" || exit 1; \
       done \
    && rm -rf /tmp/* \
    && chown -R runner:runner /opt/hostedtoolcache/PyPy

# CodeQL bundle into the toolcache (matches github/codeql-action offline lookup) + on PATH.
RUN curl -fsSL "https://github.com/github/codeql-action/releases/download/codeql-bundle-v${CODEQL_VERSION}/codeql-bundle-linux64.tar.gz" -o /tmp/codeql.tar.gz \
    && echo "${CODEQL_SHA256}  /tmp/codeql.tar.gz" | sha256sum -c - \
    && mkdir -p "/opt/hostedtoolcache/CodeQL/${CODEQL_VERSION}/x64" \
    && tar -xzf /tmp/codeql.tar.gz -C "/opt/hostedtoolcache/CodeQL/${CODEQL_VERSION}/x64" \
    && touch "/opt/hostedtoolcache/CodeQL/${CODEQL_VERSION}/x64.complete" \
    && touch "/opt/hostedtoolcache/CodeQL/${CODEQL_VERSION}/x64/pinned-version" \
    && ln -s "/opt/hostedtoolcache/CodeQL/${CODEQL_VERSION}/x64/codeql/codeql" /usr/local/bin/codeql \
    && chown -R runner:runner /opt/hostedtoolcache/CodeQL \
    && rm -f /tmp/codeql.tar.gz

# Homebrew (Linux), pinned by git tag and owned by runner (brew refuses to run as root). Off PATH, as
# on GitHub's ubuntu-24.04: `eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"` enables it.
RUN git clone --depth 1 --branch "${HOMEBREW_VERSION}" https://github.com/Homebrew/brew /home/linuxbrew/.linuxbrew/Homebrew \
    && mkdir -p /home/linuxbrew/.linuxbrew/bin \
    && ln -s /home/linuxbrew/.linuxbrew/Homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew \
    && chown -R runner:runner /home/linuxbrew

# vcpkg, pinned by git tag, bootstrapped, owned by runner ($VCPKG_INSTALLATION_ROOT).
RUN git clone --depth 1 --branch "${VCPKG_VERSION}" https://github.com/microsoft/vcpkg /usr/local/share/vcpkg \
    && /usr/local/share/vcpkg/bootstrap-vcpkg.sh -disableMetrics \
    && ln -s /usr/local/share/vcpkg/vcpkg /usr/local/bin/vcpkg \
    && chown -R runner:runner /usr/local/share/vcpkg

# nvm (pinned git tag) at $NVM_DIR, owned by runner (it writes node installs there).
RUN git clone --depth 1 --branch "v${NVM_VERSION}" https://github.com/nvm-sh/nvm /usr/local/nvm \
    && chown -R runner:runner /usr/local/nvm

# Android SDK + NDK (cmdline-tools pinned + SHA256; full matrix via sdkmanager on Temurin): NDK 27/28/29/30,
# the m2repository/play-services extras, two sdkmanager CMake builds, platform-tools, and every
# platforms/build-tools >= the pinned minimums (resolved from `sdkmanager --list`, like GitHub's ubuntu-24.04
# install-android-sdk.sh). Owned by runner. sdkmanager verifies downloads against Google's signed repo.
# The parsed matrix is checked before installing, so a listing format change fails here, not in the smoke
# tests an hour later. sdkmanager (Java) ignores .curlrc and has no retry: re-running it installs only what is
# still missing, so the install is retried as a whole.
RUN set -euo pipefail; \
    sdk=/usr/local/lib/android/sdk; mgr="$sdk/cmdline-tools/latest/bin/sdkmanager"; \
    mkdir -p "$sdk/cmdline-tools"; \
    curl -fsSL "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMDLINE_VERSION}_latest.zip" -o /tmp/cmdtools.zip; \
    echo "${ANDROID_CMDLINE_SHA256}  /tmp/cmdtools.zip" | sha256sum -c -; \
    unzip -q /tmp/cmdtools.zip -d /tmp/cmdtools; \
    mv /tmp/cmdtools/cmdline-tools "$sdk/cmdline-tools/latest"; \
    yes 2>/dev/null | "$mgr" --sdk_root="$sdk" --licenses >/dev/null || true; \
    listing="$("$mgr" --sdk_root="$sdk" --list)"; \
    components=( "extras;android;m2repository" "extras;google;m2repository" "extras;google;google_play_services" \
                 "cmake;${ANDROID_CMAKE1_VERSION}" "cmake;${ANDROID_CMAKE2_VERSION}" "platform-tools" \
                 "ndk;${ANDROID_NDK_VERSION}" "ndk;${ANDROID_NDK_28_VERSION}" "ndk;${ANDROID_NDK_29_VERSION}" "ndk;${ANDROID_NDK_LATEST_VERSION}" ); \
    for p in $(printf '%s\n' "$listing" | sed -n '/Available Packages:/,/^$/p' | grep 'platforms;android-[0-9]' | cut -d'|' -f1 | tr -d ' ' | sort -u); do \
      v="$(printf '%s' "$p" | grep -oE '[0-9.]+' | head -n1)"; \
      if [ "$(printf '%s\n%s\n' "${ANDROID_PLATFORM_MIN}" "$v" | sort -V | head -n1)" = "${ANDROID_PLATFORM_MIN}" ]; then components+=("$p"); fi; \
    done; \
    for b in $(printf '%s\n' "$listing" | grep -oE 'build-tools;[0-9.]+(-rc[0-9]+)?' | grep -v rc | sort -u); do \
      v="${b#build-tools;}"; \
      if [ "$(printf '%s\n%s\n' "${ANDROID_BUILD_TOOLS_MIN}" "$v" | sort -V | head -n1)" = "${ANDROID_BUILD_TOOLS_MIN}" ]; then components+=("$b"); fi; \
    done; \
    np="$(printf '%s\n' "${components[@]}" | grep -c '^platforms;')"; nb="$(printf '%s\n' "${components[@]}" | grep -c '^build-tools;')"; \
    if [ "$np" -lt 4 ] || [ "$nb" -lt 4 ]; then echo "sdkmanager --list parse: ${np} platforms, ${nb} build-tools (expected >=4 each)" >&2; exit 1; fi; \
    for attempt in 1 2 3; do \
      echo y | "$mgr" --sdk_root="$sdk" "${components[@]}" >/dev/null && break; \
      [ "$attempt" -lt 3 ] || { echo "sdkmanager install failed after 3 attempts" >&2; exit 1; }; \
      echo "sdkmanager install failed (attempt ${attempt}/3), retrying in 20s" >&2; sleep 20; \
    done; \
    for c in "${components[@]}"; do [ -d "$sdk/${c//;//}" ] || { echo "missing after install: $c" >&2; exit 1; }; done; \
    rm -rf /tmp/cmdtools.zip /tmp/cmdtools; \
    chown -R runner:runner /usr/local/lib/android

# Rust via pinned rustup-init (not `curl | sh`): tarball + SHA256, then an offline install of the
# exact toolchain. The default profile installs rustc+cargo+rust-std+rustfmt+clippy. Installed into
# /usr/local/{rustup,cargo}, owned by runner and linked as ~/.rustup and ~/.cargo: RUSTUP_HOME and
# CARGO_HOME stay unset, so both resolve to their defaults in the home dir, as on GitHub's ubuntu-24.04 image.
RUN curl -fsSL "https://static.rust-lang.org/rustup/archive/${RUSTUP_VERSION}/x86_64-unknown-linux-gnu/rustup-init" -o /tmp/rustup-init \
    && echo "${RUSTUP_SHA256}  /tmp/rustup-init" | sha256sum -c - \
    && chmod +x /tmp/rustup-init \
    && RUSTUP_HOME=/usr/local/rustup CARGO_HOME=/usr/local/cargo \
       /tmp/rustup-init -y --no-modify-path --profile default --default-toolchain "${RUST_VERSION}" \
    && rm -f /tmp/rustup-init \
    && chown -R runner:runner /usr/local/rustup /usr/local/cargo

# systemctl shim: the runner is a container without systemd as PID 1, so GitHub's ubuntu-24.04 workflows
# (`sudo systemctl start mysql.service`) would fail. Map the service-control verbs to the SysV
# `service` scripts; everything else (and any host where systemd is PID 1) goes to the real systemctl.
# Installed last so no package maintainer script reaches it during the build.
COPY --chmod=0755 <<'EOF' /usr/local/bin/systemctl
#!/bin/bash
set -euo pipefail
real() {
  [ -x /usr/bin/systemctl ] && exec /usr/bin/systemctl "$@"
  echo "systemctl: '$*' needs systemd, which is not PID 1 in this container" >&2
  exit 1
}
[ "$(cat /proc/1/comm 2>/dev/null)" = systemd ] && real "$@"
quiet=0
args=()
for a in "$@"; do
  case "$a" in
    -q|--quiet) quiet=1 ;;
    --no-pager|--no-block) ;;
    -*) real "$@" ;;
    *) args+=("$a") ;;
  esac
done
verb="${args[0]:-}"
case "$verb" in start|stop|restart|reload|status|is-active) ;; *) real "$@" ;; esac
[ "${#args[@]}" -ge 2 ] || real "$@"
rc=0
for unit in "${args[@]:1}"; do
  svc="${unit%.service}"
  case "$verb" in
    is-active)
      if service "$svc" status >/dev/null 2>&1; then state=active; else state=inactive; rc=3; fi
      [ "$quiet" -eq 1 ] || echo "$state" ;;
    status) service "$svc" status || rc=$? ;;
    *) if [ "$quiet" -eq 1 ]; then service "$svc" "$verb" >/dev/null || rc=$?; else service "$svc" "$verb" || rc=$?; fi ;;
  esac
done
exit "$rc"
EOF

# Public image metadata in GitHub's ubuntu-24.04 imagedata.json format (configure-image-data.sh) plus a
# Runner line. The runner itself only reads .setup_info, which the pod entrypoint writes at runtime
# and may source from this file; the image deliberately ships no .setup_info.
ARG IMAGE_VERSION=dev
ARG IMAGE_REVISION=main
RUN install -d -m 0755 /imagegeneration \
    && IMAGE_VERSION="${IMAGE_VERSION}" IMAGE_REVISION="${IMAGE_REVISION}" RUNNER_VERSION="${RUNNER_VERSION}" \
       python3 -c 'import json, os, platform; e = os.environ; repo = "https://github.com/tempusbuild/runner-images"; \
os_name = platform.freedesktop_os_release()["PRETTY_NAME"].replace(" ", "\n"); \
detail = "\n".join([ \
    "Image: ubuntu-24.04", \
    "Version: " + e["IMAGE_VERSION"], \
    "Runner: " + e["RUNNER_VERSION"], \
    "Included Software: " + repo + "/blob/" + e["IMAGE_REVISION"] + "/ubuntu-24.04/README.md", \
    "Image Release: " + repo + "/pkgs/container/runner-ubuntu-24.04"]); \
print(json.dumps([{"group": "Operating System", "detail": os_name}, {"group": "Runner Image", "detail": detail}], indent=2))' \
       > /imagegeneration/imagedata.json \
    && chmod 0644 /imagegeneration/imagedata.json

# Static OCI metadata; dynamic labels (created/revision/version) are added by CI (docker/metadata-action).
LABEL org.opencontainers.image.title="runner-ubuntu-24.04" \
      org.opencontainers.image.description="Ubuntu 24.04 GitHub Actions runner image for tempus.build (ARC gha-runner-scale-set) — full GitHub-hosted ubuntu-24.04 toolset parity: languages + offline toolcaches, DevOps/cloud/Kubernetes CLIs, databases, browsers + drivers, and Android SDK/NDK" \
      org.opencontainers.image.source="https://github.com/tempusbuild/runner-images" \
      org.opencontainers.image.documentation="https://github.com/tempusbuild/runner-images/blob/main/ubuntu-24.04/README.md" \
      org.opencontainers.image.url="https://tempus.build" \
      org.opencontainers.image.vendor="tempus.build" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.base.name="docker.io/library/ubuntu:24.04"

# ImageVersion rolls with each build (vYYYYMMDD in CI, dev locally), as on GitHub's ubuntu-24.04 image.
# Per-user config dir (as GitHub's ubuntu-24.04 image); set last so root build steps never write into ~runner.
ENV ImageVersion=${IMAGE_VERSION} \
    XDG_CONFIG_HOME=/home/runner/.config

# Leave the system as GitHub's ubuntu-24.04 image does:
# - apt sources: the Ubuntu archive plus Microsoft's prod repo (install-ms-repos.sh). The other vendor
#   repos used at build time are dropped (keyrings stay, so a workflow can re-add one), together with
#   the Chrome/Edge cron jobs that would re-create theirs;
# - the package lists are kept (compressed, per the base image's docker-gzip-indexes), so `apt-get install`
#   works without an `apt-get update` first;
# - docker-clean goes after the update (no pkgcache.bin in the layer): apt then keeps downloaded .debs,
#   so /var/cache/apt/archives can be cached;
# - /etc/environment mirrors the image ENV, so sudo and login sessions get it through pam_env. It is an
#   allowlist of the names declared with ENV in this Dockerfile (comment lines dropped first, as BuildKit
#   does inside continuations), because a RUN also sees build ARGs and builder-injected variables
#   (proxies, OTEL_*/TRACEPARENT tracing), none of which belong in the image;
# - the runtime apt client settings of configure-apt.sh (phased updates included, no proxy caching or
#   pipelining, 1 retry with 15s timeouts, no DEP-11 metadata) are written only after the last build
#   `apt-get update`, so they change workflow behaviour, not the build;
# - nofile/stack limits and pam_limits as configure-limits.sh (they apply to sudo/login sessions; the
#   container's own ulimits come from the runtime);
# - /opt and /usr/share writable by any user, as configure-system.sh, but not recursively: the trees
#   installed into them keep their owners and modes.
# - /etc/machine-id emptied (systemd's postinst generates one at install): every runner from a public
#   image must not share an ID; empty is the base image's state.
RUN --mount=type=bind,source=Dockerfile,target=/tmp/Dockerfile \
    find /etc/apt/sources.list.d -mindepth 1 ! -name ubuntu.sources -delete \
    && rm -f /etc/cron.daily/google-chrome* /etc/cron.daily/microsoft-edge* \
    && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/24.04/prod noble main" \
       > /etc/apt/sources.list.d/microsoft-prod.list \
    && apt-get-update-retry \
    && rm -f /etc/apt/apt.conf.d/docker-clean \
    && python3 -c 'import os, re; \
src = re.sub(r"(?m)^[ \t]*#.*\n", "", open("/tmp/Dockerfile").read()).replace(chr(92) + chr(10), " "); \
names = {n for line in re.findall(r"^\s*ENV\s+(.+)$", src, re.M) \
         for n in re.findall(r"(?:^|\s)([A-Za-z_][A-Za-z0-9_]*)=", line)}; \
assert {"ImageOS", "ImageVersion", "LANG", "JAVA_HOME", "PATH"} <= names, "ENV names not parsed"; \
missing = sorted(n for n in names if n not in os.environ); \
assert not missing, missing; \
env = {k: os.environ[k] for k in names}; \
bad = [k for k, v in env.items() if "\n" in v or v[:1] in (chr(34), chr(39)) or v.endswith(chr(92))]; \
assert not bad, bad; \
print("".join(k + "=" + v + "\n" for k, v in sorted(env.items())), end="")' > /etc/environment \
    && chmod 0644 /etc/environment \
    && printf 'Acquire::Retries "1";\nAcquire::http::Timeout "15";\nAcquire::https::Timeout "15";\n' > /etc/apt/apt.conf.d/zz-retries \
    && printf 'APT::Get::Always-Include-Phased-Updates "true";\n' > /etc/apt/apt.conf.d/99-phased-updates \
    && printf 'Acquire::IndexTargets::deb::DEP-11::DefaultEnabled "false";\n' > /etc/apt/apt.conf.d/90-index-targets \
    && printf 'Acquire::http::Pipeline-Depth 0;\nAcquire::http::No-Cache true;\nAcquire::https::Pipeline-Depth 0;\nAcquire::https::No-Cache true;\nAcquire::BrokenProxy true;\n' > /etc/apt/apt.conf.d/99bad_proxy \
    && printf 'session required pam_limits.so\n' | tee -a /etc/pam.d/common-session >> /etc/pam.d/common-session-noninteractive \
    && printf '* soft nofile 65536\n* hard nofile 65536\n* soft stack 16384\n* hard stack 16384\n' >> /etc/security/limits.conf \
    && chmod 0777 /opt /usr/share \
    && : > /etc/machine-id && rm -f /var/lib/dbus/machine-id \
    && rm -f /root/.curlrc

USER 1001

# ARC sets the command itself; CMD is just a default for manual runs.
CMD ["/home/runner/run.sh"]
