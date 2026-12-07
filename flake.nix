{
    description = "NixOS system configuration";
    outputs =
        inputs:
        let
            import-tree = import ./lib/recursivelyImport.nix { lib = inputs.nixpkgs.lib; };
        in
        inputs.flake-parts.lib.mkFlake { inherit inputs; } {
            imports = import-tree [ ./modules ];
        };
    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        flake-parts.url = "github:hercules-ci/flake-parts";
        nixos-hardware.url = "github:NixOS/nixos-hardware/master";
        hjem = {
            url = "github:feel-co/hjem";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        agenix = {
            url = "github:ryantm/agenix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        lanzaboote = {
            url = "github:nix-community/lanzaboote";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        apple-silicon.url = "github:nix-community/nixos-apple-silicon";
        nvim-nightly.url = "github:nix-community/neovim-nightly-overlay";
        zen-browser = {
            url = "github:0xc000022070/zen-browser-flake";
            inputs.nixpkgs.follows = "nixpkgs";
            inputs.home-manager.follows = "";
        };
        dms = {
            url = "github:duxlabs-dev/dux-shell";
            inputs.nixpkgs.follows = "nixpkgs";
            inputs.flake-compat.follows = "";
        };
        dank-greeter = {
            url = "github:duxlabs-dev/dux-greeter";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        dankcalendar = {
            url = "github:duxlabs-dev/dux-calendar";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        dms-screen-recorder = {
            url = "github:arqueon/dms-screen-recorder";
            flake = false;
        };
        ableton-linux.url = "github:shibco/ableton-linux";
        zmk-nix = {
            url = "github:lilyinstarlight/zmk-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        llm-agents.url = "github:numtide/llm-agents.nix";
    };
}
