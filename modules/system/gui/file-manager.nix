{
    flake.modules.nixos.gui = {
        programs.dux-files = {
            enable = true;
            portal.enable = true;
            systemd.enable = true;
        };
        xdg.portal.config.common."org.freedesktop.impl.portal.FileChooser" = [ "dfiles" ];
        services.gvfs.enable = true;
    };
}
