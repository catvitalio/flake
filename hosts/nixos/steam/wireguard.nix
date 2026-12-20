{
  config,
  devices,
  network,
  ...
}:

{
  networking.nameservers = [ devices.homelab.wireguard.ip ];

  networking.wireguard.interfaces.wg0 = {
    ips = [ "${devices.steam.wireguard.ip}/32" ];
    privateKeyFile = config.age.secrets.wireguardSteamKey.path;
    mtu = 1420;
    peers = [
      {
        inherit (devices.homelab.wireguard) publicKey;
        allowedIPs = [ "0.0.0.0/0" ];
        endpoint = "${devices.homelab.lanIp}:${toString network.wireguard.port}";
        persistentKeepalive = 25;
      }
    ];
  };
}
