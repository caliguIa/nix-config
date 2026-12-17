{
    # tarr-specific gaming tuning; the rationale for each knob (and for the ones
    # deliberately left out) is in GAMING.md.
    flake.modules.nixos.host_tarr = {
        # The NVIDIA driver caps each shader disk cache at 1 GiB. Steam already
        # gives every game its own cache dir and skips cleanup, but never raises
        # the cap, and Cyberpunk's cache alone sits at ~850 MiB. SKIP_CLEANUP
        # covers non-Steam launchers, where Steam's own setting doesn't apply.
        environment.sessionVariables = {
            __GL_SHADER_DISK_CACHE_SIZE = toString (10 * 1024 * 1024 * 1024);
            __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
        };

        boot.kernel.sysctl = {
            # Swap is zram: no seek cost, so prefer it over dropping page cache
            # and don't read ahead on swap-in.
            "vm.swappiness" = 180;
            "vm.page-cluster" = 0;
            # The P310 is DRAM-less QLC; cap dirty pages (256M / 128M) so a Steam
            # download can't build a multi-GB writeback burst while a game is
            # streaming assets. The default is 20% of RAM (~6 GiB).
            "vm.dirty_bytes" = 268435456;
            "vm.dirty_background_bytes" = 134217728;
        };
    };
}
