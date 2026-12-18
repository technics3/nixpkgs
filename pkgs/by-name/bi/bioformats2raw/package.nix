{
  lib,
  stdenv,
  fetchzip,
  jdk11,
  bftools,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bioformats2raw";
  version = "0.14.0";

  src = fetchzip {
    url = "https://github.com/glencoesoftware/bioformats2raw/releases/download/v${finalAttrs.version}/bioformats2raw-${finalAttrs.version}.zip";
    hash = "sha256-c8m7VtoO+GFUnrAP4a+i1zXccw9XfKILBhsA9i02KbE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    jdk11
    bftools
  ];

  installPhase = ''
    mkdir -p "$out/bin" "$out/lib/config"
    find . -name "*.jar" -exec install -Dm644 {} "$out/lib/" \;
    find . -name "logback.xml" -exec install -Dm644 {} "$out/lib/config/" \;

    cat > "$out/bin/bioformats2raw" <<EOF
    #!/bin/sh
    export JAVA_OPTS="--add-opens java.base/java.lang=ALL-UNNAMED"
    exec ${jdk11}/bin/java \$JAVA_OPTS -cp "$out/lib/*:${bftools}/share/java/bioformats_package.jar" com.glencoesoftware.bioformats2raw.Converter "\$@"
    EOF
    chmod +x "$out/bin/bioformats2raw"
  '';

  meta = {
    description = "Java application to convert image file formats to OME-NGFF Zarr";
    homepage = "https://github.com/glencoesoftware/bioformats2raw";
    license = lib.licenses.gpl2;
    mainProgram = "bioformats2raw";
    platforms = lib.platforms.all;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    maintainers = with lib.maintainers; [ technics3 ];
  };
})
