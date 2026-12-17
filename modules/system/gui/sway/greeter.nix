{ user, ... }:
{
    flake.modules.nixos.gui =
        { config, ... }:
        {
            services.displayManager.dux-greeter = {
                enable = true;
                compositor.name = "sway";
                configHome = config.users.users.${user.primary}.home;
                # The greeter sway has no config of its own, so it would type in
                # xkbcommon's default (us) while the session uses the NixOS layout.
                compositor.customConfig = ''
                    input type:keyboard {
                        xkb_layout ${config.services.xserver.xkb.layout}
                    }
                '';
            };
            # The flake module ran the greeter as `greeter`; nixpkgs uses `dms-greeter`
            # and only fixes the top dir, so the old-owned .cache (where the UI is
            # unpacked) would be unreadable and the greeter would fail to start.
            systemd.tmpfiles.settings."10-dms-greeter"."/var/lib/dms-greeter".Z = {
                user = "dms-greeter";
                group = "dms-greeter";
            };
            security.pam.services.login.fprintAuth = false;
        };
}
