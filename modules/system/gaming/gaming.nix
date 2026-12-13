{ user, ... }: {
    flake.modules.nixos.gaming =
        {
            config,
            lib,
            pkgs,
            ...
        }:
        let
            offload = config.hardware.nvidia.prime.offload.enable;
            # nixpkgs' nvidia-offload vars, plus NODEVICE_SELECT: Mesa's device-select
            # layer runs before NV_optimus and re-sorts the display (boot_vga) iGPU to
            # the front, so native Vulkan games would otherwise take the iGPU.
            offloadEnv = {
                __NV_PRIME_RENDER_OFFLOAD = "1";
                __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
                __GLX_VENDOR_LIBRARY_NAME = "nvidia";
                __VK_LAYER_NV_optimus = "NVIDIA_only";
                NODEVICE_SELECT = "1";
            };
        in
        {
            programs.steam = {
                enable = true;
                gamescopeSession.enable = true;
                extraCompatPackages = with pkgs; [ proton-ge-bin ];
                package = pkgs.steam.override {
                    extraArgs = "--pipewire";
                    # On prime-offload hosts the desktop runs on the iGPU; send Steam and
                    # everything it launches to the NVIDIA GPU.
                    extraEnv = lib.optionalAttrs offload offloadEnv;
                };
            };
            programs.gamescope = {
                enable = true;
                enableWsi = true;
                capSysNice = false;
            };
            # Xbox One/Series (GIP) pads go to xone; xpad is swapped for xpad-noone.
            # Needed for the GameSir G7 Pro dongle: in its XInput mode it presents
            # 3537:1004 over GIP, but xpad's table pins that ID to the Xbox 360
            # protocol (it's also the T4 Kaleid's), so rumble packets are ignored.
            # This is hardware.xone minus the Microsoft-adapter firmware and the
            # mt76x2u blacklist, plus xone PR #228: xone resets the device in probe,
            # the GameSir dongle re-enumerates on reset, and probing loops forever.
            # Drop the patch once xone > 0.5.8 includes it.
            boot.blacklistedKernelModules = [ "xpad" ];
            boot.extraModulePackages = [
                (config.boot.kernelPackages.xone.overrideAttrs (old: {
                    patches = (old.patches or [ ]) ++ [
                        (pkgs.fetchpatch {
                            name = "xone-gamesir-skip-reset.patch";
                            url = "https://github.com/PolybiusPro/xone/commit/ff31585ea713d87803dea91be4c6abbf2aea3693.patch";
                            hash = "sha256-F4uVhFOJFMgcERxIZxOgqCg5/spezSyvMmf7VsQF11E=";
                        })
                    ];
                }))
            ];
            hardware.xpad-noone.enable = true;
            programs.gamemode = {
                enable = true;
                settings.general.renice = 10;
            };
            # gamemode's governor/GPU helpers are polkit-limited to this group.
            users.users.${user.primary}.extraGroups = [ "gamemode" ];
            environment.systemPackages = [
                pkgs.mangohud
                pkgs.vulkan-tools
                pkgs.mesa-demos
                pkgs.libva-utils
                pkgs.moonlight-qt
                pkgs.runelite
                pkgs.bolt-launcher
            ]
            # Replaces nixpkgs' enableOffloadCmd script, which lacks NODEVICE_SELECT.
            ++ lib.optional offload (
                pkgs.writeShellScriptBin "nvidia-offload" ''
                    ${lib.toShellVars offloadEnv}
                    export ${lib.concatStringsSep " " (lib.attrNames offloadEnv)}
                    exec "$@"
                ''
            );
        };
}
