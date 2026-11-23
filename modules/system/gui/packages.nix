{
    flake.modules.nixos.gui = { pkgs, ... }: {
        programs.nix-ld = {
            enable = true;
            libraries = with pkgs; [ ];
        };
        environment.systemPackages = with pkgs; [
            bruno
            claude-code
            dua
            glib.bin
            herdr
            keyguard
            laravel-artisan
            skills
            slack
            supersonic
            tableplus
        ];
    };
}
