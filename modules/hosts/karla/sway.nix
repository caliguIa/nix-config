let
    # The Framework's built-in UK keyboard reaches sway only through keyd.
    builtinKeyboard = ''
        input "4012:2782:keyd_virtual_keyboard" {
            xkb_layout gb
        }
    '';
in
{
    flake.modules.nixos.host_karla =
        { lib, pkgs, ... }:
        {
            # amdgpu leaves eDP-1's adaptive sync broken after s2idle resume: the
            # panel hitches for ~0.5s every second or two until VRR is re-applied.
            # Waits for the panel to be powered (the lock screen may keep it off
            # until input), then toggles adaptive sync off and on.
            systemd.services.karla-vrr-resume-fix =
                let
                    sleepTargets = [
                        "suspend.target"
                        "hibernate.target"
                        "hybrid-sleep.target"
                        "suspend-then-hibernate.target"
                    ];
                in
                {
                    description = "Re-apply eDP-1 adaptive sync after resume";
                    wantedBy = sleepTargets;
                    after = sleepTargets;
                    path = [
                        pkgs.sway
                        pkgs.jq
                        pkgs.coreutils
                    ];
                    serviceConfig.Type = "simple";
                    script = ''
                        # Give up after an hour; the next resume starts it again.
                        for _ in $(seq 3600); do
                            sleep 1
                            sock=$(ls -t /run/user/*/sway-ipc.*.sock 2>/dev/null | head -n1)
                            [ -n "$sock" ] || continue
                            on=$(swaymsg -s "$sock" -t get_outputs 2>/dev/null \
                                | jq -r '.[] | select(.name == "eDP-1") | (.active and .power)')
                            [ "$on" = true ] || continue
                            sleep 1
                            swaymsg -s "$sock" output eDP-1 adaptive_sync off
                            sleep 1
                            swaymsg -s "$sock" output eDP-1 adaptive_sync on
                            exit 0
                        done
                    '';
                };

            services.displayManager.dux-greeter.compositor.customConfig = builtinKeyboard;
            # The LUKS fallback and TTYs are typed on the built-in keyboard.
            console.useXkbConfig = lib.mkForce false;
            console.keyMap = "uk";
        };

    flake.modules.hjem.host_karla = {
        xdg.config.files."sway/config.d/karla.conf".text = ''
            output eDP-1 scale 1.0 mode 2560x1600@165Hz adaptive_sync on

            ${builtinKeyboard}
            # Named so DMS never adjusts the keyboard backlight or an external monitor.
            bindsym --locked XF86MonBrightnessUp exec dms ipc call brightness increment 5 "backlight:amdgpu_bl1"
            bindsym --locked XF86MonBrightnessDown exec dms ipc call brightness decrement 5 "backlight:amdgpu_bl1"
        '';
    };
}
