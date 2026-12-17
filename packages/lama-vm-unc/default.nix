{ pkgs, ... }:

import ../lama-vm {
  inherit pkgs;
  unconditional = true;
}
