{
    flake.modules.nixos.gui =
        { lib, ... }:
        {
            programs.dux-calendar = {
                enable = true;
                systemd.enable = true;
                systemd.target = "sway-session.target";
            };
            systemd.user.services.dcal.path = lib.mkForce [ ];
        };
}
