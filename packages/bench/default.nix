{
  pkgs,
  inputs,
  perSystem,
  ...
}:

pkgs.writeShellApplication {
  name = "bench";
  runtimeInputs = with pkgs; [
    coreutils
    nushell
    python3
    pkgs.lama
    perSystem.self.lama-vm
  ];
  text = ''
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT

    export LAMA_DIR=${pkgs.lama}/share/Lama
    export LAMAC=${pkgs.lama}/bin/lamac
    export ITER=${perSystem.self.lama-vm}/bin/lama-custom-vm
    export REF=${pkgs.lama}/bin/lamavm

    WORK="$work/bench" ${pkgs.python3}/bin/python3 ${inputs.self}/scripts/bench.py "$@"
  '';
  meta = {
    description = "Render three-VM benchmark tables with Nushell and rusage";
    mainProgram = "bench";
    platforms = [ "x86_64-linux" ];
  };
}
