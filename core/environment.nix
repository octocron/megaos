{
  inputs,
  pkgs,
  ...
}:
{
  #-----------------------ENVIRONMENT-------------------#
  environment = {
    systemPackages = with pkgs; [
      inputs.megavim.packages.${pkgs.system}.default
      #inputs.nox.packages.${pkgs.system}.default

      cifs-utils # for mounting SMB shares
      curl
      dmidecode # dmidecode -t memory
      file
      git
      memtester # check ram for errors
      nebula # GO: overlay mesh network
      nix-output-monitor
      nvd
      parted
      vim
      wget
      zsh
    ];
  };
}
