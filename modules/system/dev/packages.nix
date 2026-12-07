{ inputs, ... }: {
    flake.modules.nixos.dev =
        { pkgs, ... }:
        {
            nixpkgs.overlays = [ inputs.llm-agents.overlays.shared-nixpkgs ];
            environment.systemPackages = with pkgs; [
                gnumake
                gnupg
                herdr-desktop
                lazydocker
                llm-agents.orca
            ];
        };
}
