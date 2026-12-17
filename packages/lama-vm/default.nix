{
  pkgs,
  unconditional ? false,
  ...
}:

let
  inherit (pkgs) lib;
  binary = if unconditional then "lama-custom-vm-unc" else "lama-custom-vm";
in

pkgs.stdenv.mkDerivation (finalAttrs: {
  pname = binary;
  version = "0.1.0";
  src = lib.cleanSourceWith {
    src = ./.;
    filter =
      path: type:
      lib.cleanSourceFilter path type
      && !(type == "directory" && lib.hasPrefix "build" (baseNameOf path));
  };

  makeFlags = [
    "LAMA_DIR=${pkgs.lama}/share/Lama"
    "BINARY=${binary}"
  ]
  ++ lib.optionals unconditional [ "CPPFLAGS=-DLAMA_VM_UNCHECKED" ];

  installPhase = ''
    runHook preInstall
    install -Dm755 build/${binary} "$out/bin/${binary}"
    runHook postInstall
  '';

  passthru.tests = lib.optionalAttrs (!unconditional) (
    import ../../nix/checks.nix {
      inherit pkgs;
      lama = pkgs.lama;
      lama-vm = finalAttrs.finalPackage;
    }
  );

  meta = {
    description =
      if unconditional then
        "Unchecked iterative interpreter for valid Lama bytecode"
      else
        "Iterative interpreter for the Lama stack machine";
    mainProgram = binary;
    platforms = [ "x86_64-linux" ];
  };
})
