{
  lib,
  stdenv,
  binutils,
  autoPatchelfHook,
  makeWrapper,
  gtk3,
  nss,
  libxscrnsaver,
  libxtst,
  at-spi2-core,
  libsecret,
  libnotify,
  libappindicator,
  xdg-utils,
  util-linux,
  alsa-lib,
  libgbm,
  libdrm,
  libxkbcommon,
  dbus,
}:

stdenv.mkDerivation {
  pname = "workbuddy";
  version = "5.11.8.45417984";

  # 本地 deb 打包（WorkBuddy 官方只发 deb/rpm）。
  # deb 必须放在 flake 目录内，纯求值模式不允许引用外部绝对路径。
  # 换版本时替换 pkgs/WorkBuddy.deb 并改上面的 version。
  src = ./WorkBuddy.deb;

  nativeBuildInputs = [
    binutils
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    gtk3
    nss
    libxscrnsaver
    libxtst
    at-spi2-core
    libsecret
    libnotify
    libappindicator
    xdg-utils
    util-linux
    alsa-lib
    libgbm
    libdrm
    libxkbcommon
    dbus
  ];

  autoPatchelfIgnoreMissingDeps = [ "libc.musl-x86_64.so.1" ];

  unpackPhase = ''
    runHook preUnpack
    ar x "$src"
    tar xf data.tar.xz
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/opt/WorkBuddy"
    cp -a opt/WorkBuddy/. "$out/opt/WorkBuddy/"

    substituteInPlace usr/share/applications/workbuddy.desktop \
      --replace "Exec=/opt/WorkBuddy/workbuddy %U" "Exec=$out/bin/workbuddy %U"
    install -Dm644 usr/share/applications/workbuddy.desktop \
      "$out/share/applications/workbuddy.desktop"

    mkdir -p "$out/share/icons"
    cp -a usr/share/icons/. "$out/share/icons/"

    mkdir -p "$out/bin"
    makeWrapper "$out/opt/WorkBuddy/workbuddy" "$out/bin/workbuddy" \
      --add-flags "--no-sandbox"

    runHook postInstall
  '';

  meta = {
    description = "WorkBuddy Desktop - AI Agent Desktop Application";
    homepage = "https://www.workbuddy.cn";
    license = lib.licenses.unfree;
    mainProgram = "workbuddy";
    platforms = [ "x86_64-linux" ];
  };
}
