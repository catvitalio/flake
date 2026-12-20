{
  lan = {
    gateway = "192.168.1.1";
    prefixLength = 24;
  };

  wireguard = {
    subnet = "10.100.0.0/24";
    port = 51820;
  };

  dns.bootstrap = "77.88.8.8";
}
