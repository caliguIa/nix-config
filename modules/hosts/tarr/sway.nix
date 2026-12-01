{
    flake.modules.hjem.host_tarr = {
        xdg.config.files."sway/config.d/tarr.conf".text = ''
            # Dell S2719DC on the iGPU's HDMI. 74.968 Hz is offered but sway defaults to
            # 59.95 Hz. Connector numbers are shared across both GPUs and follow driver
            # probe order, so the iGPU's port can come up as either name.
            output HDMI-A-1 mode 2560x1440@74.968Hz adaptive_sync on
            output HDMI-A-2 mode 2560x1440@74.968Hz adaptive_sync on
        '';

        # Same 72 fps cap for games launched with `mangohud` (native/OpenGL ones
        # that DXVK_FRAME_RATE doesn't reach).
        xdg.config.files."MangoHud/MangoHud.conf".text = ''
            fps_limit=72
        '';
    };
}
