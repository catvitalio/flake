{
  homelab = {
    lanIp = "192.168.1.2";
    lanInterface = "eno1";
    wireguard = {
      ip = "10.100.0.1";
      publicKey = "TkdsA32GzAWl2GTESZgJeoTwIodaDvSzYTCuvy9oRRk=";
    };
  };

  macbook.wireguard = {
    ip = "10.100.0.10";
    publicKey = "b1/FwJYCTsUN5d/fV4fKHh9K44Am6u+4HbxKbT1ApgI=";
  };

  iphone.wireguard = {
    ip = "10.100.0.11";
    publicKey = "uddb9FT16NaVNHYh0cRk8fEL9I25KBQSanLb+Dz2QnM=";
  };

  steam.wireguard = {
    ip = "10.100.0.12";
    publicKey = "aevcJc31KAERcLYbJJVIAosRppFTyKsBv0aH71wAIS8=";
  };

  keenetic.wireguard = {
    ip = "10.100.0.13";
    publicKey = "My6sL9VAgCY+kcw96KUxkIfqEH2e1C1hrHJsUrk3yhc=";
  };

  tv = {
    lanIp = "192.168.1.35";
    mac = "4c:6b:b8:02:9c:8a";
  };
}
