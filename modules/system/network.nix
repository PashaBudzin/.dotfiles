{ lib, config, ... }:

with lib;

{
  networking.nftables.enable = true;

  networking.firewall = {
    enable = true;
    # 11000: Subnautica Nitrox (LiteNetLib), UDP only
    allowedUDPPorts = [
      3773
      11000
    ];
    allowedTCPPorts = [ 3773 ];

    trustedInterfaces = [ config.services.tailscale.interfaceName ];
  };

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--ssh" ];
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  # ZeroTier: installed and available, but not started at boot.
  # Start it manually with: sudo systemctl start zerotierone
  services.zerotierone.enable = true;
  systemd.services.zerotierone.wantedBy = mkForce [ ];

  systemd.network.wait-online.enable = false;
  boot.initrd.systemd.network.wait-online.enable = false;
}
