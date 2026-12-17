{ inputs, ... }: {
    flake.modules.nixos.host_tarr =
        {
            config,
            lib,
            pkgs,
            modulesPath,
            ...
        }:
        {
            imports = [
                (modulesPath + "/installer/scan/not-detected.nix")
                inputs.lanzaboote.nixosModules.lanzaboote
            ];

            environment.systemPackages = [
                pkgs.sbctl
                pkgs.lm_sensors
            ];

            # Lanzaboote replaces the systemd-boot module.
            boot.loader.systemd-boot.enable = false;
            boot.lanzaboote = {
                enable = true;
                pkiBundle = "/var/lib/sbctl";
            };

            boot.initrd.availableKernelModules = [
                "xhci_pci"
                "ahci"
                "nvme"
                "usb_storage"
                "usbhid"
                "sd_mod"
            ];
            boot.kernelModules = [
                "kvm-amd"
                "ntsync"
                "nct6775"
            ];

            boot.initrd.luks.devices."luks-a647cd97-fe51-4803-a017-c095d426733b" = {
                device = "/dev/disk/by-uuid/a647cd97-fe51-4803-a017-c095d426733b";
                crypttabExtraOpts = [ "tpm2-device=auto" ];
                # NVMe + AES-NI: encrypt inline instead of bouncing every bio through
                # the dm-crypt workqueues (lower read latency while streaming assets).
                bypassWorkqueues = true;
            };

            fileSystems."/" = {
                device = "/dev/mapper/luks-a647cd97-fe51-4803-a017-c095d426733b";
                fsType = "btrfs";
                options = [
                    "noatime"
                    "compress=zstd"
                ];
            };

            fileSystems."/home" = {
                device = "/dev/mapper/luks-a647cd97-fe51-4803-a017-c095d426733b";
                fsType = "btrfs";
                options = [
                    "subvol=home"
                    "noatime"
                    "compress=zstd"
                ];
            };

            fileSystems."/nix" = {
                device = "/dev/mapper/luks-a647cd97-fe51-4803-a017-c095d426733b";
                fsType = "btrfs";
                options = [
                    "subvol=nix"
                    "noatime"
                    "compress=zstd"
                ];
            };

            fileSystems."/boot" = {
                device = "/dev/disk/by-uuid/9E44-9801";
                fsType = "vfat";
                options = [
                    "fmask=0077"
                    "dmask=0077"
                ];
            };

            nixpkgs.hostPlatform = "x86_64-linux";
            hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
            hardware.nvidia = {
                open = true;
                modesetting.enable = true;
                powerManagement.enable = true;
                # The monitor hangs off the iGPU's HDMI (FreeSync over HDMI is amdgpu-only),
                # so sway composites on the iGPU and games are offloaded to the 3080.
                # On Wayland prime only gates the offload env in the gaming module
                # (Steam + nvidia-offload); the bus IDs feed X11 config that never runs.
                # Bus IDs are decimal: 0c:00.0 -> 12.
                prime = {
                    offload.enable = true;
                    amdgpuBusId = "PCI:12@0:0:0";
                    nvidiaBusId = "PCI:1@0:0:0";
                };
            };

            services.xserver.videoDrivers = [ "nvidia" ];

            # The display GPU must exist before greetd starts its sway; loaded from
            # the root fs, amdgpu came up ~2s after greetd and only just won the race.
            hardware.amdgpu.initrd.enable = true;

            # FreeSync range is 48-75 Hz; stay under the top so VRR, not vsync, paces frames.
            # DXVK 3.x dropped DXVK_FRAME_RATE; a launch option setting DXVK_CONFIG
            # replaces this. vkd3d-proton (D3D12) still reads VKD3D_FRAME_RATE.
            # MangoHud covers the rest.
            environment.sessionVariables = {
                DXVK_CONFIG = "dxvk.maxFrameRate = 72";
                VKD3D_FRAME_RATE = "72";
            };

            services.btrfs.autoScrub = {
                enable = true;
                interval = "monthly";
                fileSystems = [ "/" ];
            };

            swapDevices = [ ];
        };
}
