{ config, lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../modules/splashscreen.nix

    ../modules/sops

    ../modules/openssh.nix
    ../modules/xserver.nix
    ../modules/intel.nix
    ../modules/audio.nix
    ../modules/maintain-ssh-connection
  ];

  fileSystems = {
    "/".options = [ "compress=zstd" ];
    "/home".options = [ "compress=zstd" ];
    "/nix".options = [
      "compress=zstd"
      "noatime"
    ];
    "/swap".options = [ "noatime" ];
  };

  swapDevices = [
    {
      device = "/swap/swapfile";
      size = 64 * 1024;
    }
  ];

  services.power-profiles-daemon.enable = true;

  services.xserver.videoDrivers = [ "modesetting" ];

  networking = {
    hostName = "nixos-mtrybus";
    networkmanager.enable = true;
    firewall.allowedTCPPorts = [
      80
      1883 # mqtt
      5001 # stbproxy
      18080 # temporal server
    ];
    extraHosts = lib.strings.concatStrings (
      map (s: "${s}\n") [
        "192.168.136.53 client client.internal"
        "192.168.136.52 proxy proxy.internal"
        "192.168.136.87 cdn cdn.internal"
      ]
    );
  };

  maintainSshConnection.user = config.users.users.komar.name;
  maintainSshConnection.host = "thinkcentre-tunnel";

  services.udisks2.enable = true;

  services.printing.enable = true;

  services.lighttpd = {
    enable = true;
    document-root = "/var/www";
  };

  virtualisation.docker.rootless.daemon.settings = {
    bip = "10.9.1.5/24";
    default-address-pools = [
      {
        base = "10.10.0.0/16";
        size = 24;
      }
    ];
  };

  programs.nix-ld.enable = true;

  system.stateVersion = "25.05";
}
