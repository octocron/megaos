{
  lib,
  config,
  ...
}:
with lib;
let
  cfg = config.drivers.nvidiaHL;
in
{
  # NOTE: nvidia-smi
  options.drivers.nvidiaHL = {
    enable = mkEnableOption "Enable Nvidia Drivers";
  };
  config = mkIf cfg.enable {
    hardware.nvidia = {
      open = false;
      nvidiaSettings = true;
      modesetting.enable = true;
      powerManagement = {
        enable = true;
        finegrained = true; # For 5000+ series
      };
      package = config.boot.kernelPackages.nvidiaPackages.stable; # INFO: [ latest || stable]
    };
  };
}
