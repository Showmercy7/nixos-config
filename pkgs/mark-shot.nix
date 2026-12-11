{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  fontconfig,
  freetype,
  openssl,
  libxkbcommon,
  libxcb,
  libdrm,
  libgbm,
  libva,
  libpulseaudio,
  pipewire,
  wayland,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mark-shot";
  version = "0.2.8";

  # 上游只发布预编译包（Rust + 自带 FFmpeg/OpenH264 的录制库，源码编译要几十分钟）。
  # 这里用官方 Linux x86_64 便携包，配合 autoPatchelf 改掉 Debian 的 RPATH。
  # 换版本：改 version 与 hash（nix-prefetch-url --type sha256 <url>）。
  src = fetchurl {
    url = "https://github.com/jswysnemc/mark-shot/releases/download/v${finalAttrs.version}/mark-shot-native-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-zEKUfqzjsMmyosreGs1FTuTmxDO9IBw6lJrImRjwWVM=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    fontconfig
    freetype
    openssl
    libxkbcommon
    libxcb
    libdrm
    libgbm
    libva
    libpulseaudio
    pipewire
    wayland
  ];

  # 预编译二进制留了 glibc 下的可执行栈/文本重定位，不用管；只禁止它找自己的发行版私有库
  autoPatchelfIgnoreMissingDeps = true;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/mark-shot"
    install -Dm755 usr/lib/mark-shot/mark-shot "$out/lib/mark-shot/mark-shot"
    cp -a usr/lib/mark-shot/media "$out/lib/mark-shot/media"

    mkdir -p "$out/share"
    cp -a usr/share/. "$out/share/"

    substituteInPlace "$out/share/applications/io.github.jswysnemc.MarkShot.desktop" \
      --replace-fail "Exec=/usr/bin/mark-shot" "Exec=$out/bin/mark-shot"

    makeWrapper "$out/lib/mark-shot/mark-shot" "$out/bin/mark-shot" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libpulseaudio
          stdenv.cc.cc.lib
        ]
      }:/run/opengl-driver/lib"

    runHook postInstall
  '';

  meta = {
    description = "Native screenshot, annotation, pin, local OCR and screen recording tool";
    homepage = "https://github.com/jswysnemc/mark-shot";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "mark-shot";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
