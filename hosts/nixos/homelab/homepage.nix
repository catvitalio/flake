{ config, devices, ... }:

let
  domain = "dash.catvitalio.com";
in
{
  services.homepage-dashboard = {
    enable = true;
    allowedHosts = domain;

    settings = {
      title = "Homelab";
      favicon = "https://${domain}/favicon.ico";
      theme = "dark";
      color = "slate";
      background = {
        blur = "sm";
        brightness = 0.6;
        opacity = 15;
      };
    };

    widgets = [
      {
        resources = {
          cpu = true;
          memory = true;
          disk = "/";
          uptime = true;
          cputemp = true;
          network = devices.homelab.lanInterface;
          refresh = 3000;
        };
      }
    ];

    services = [
      {
        "Services" = [
          {
            "AdGuard Home" = {
              href = "https://adguard.catvitalio.com";
              description = "DNS filtering";
            };
          }
          {
            "Nextcloud" = {
              href = "https://nextcloud.catvitalio.com";
              description = "Files";
            };
          }
          {
            "Vaultwarden" = {
              href = "https://bitwarden.catvitalio.com";
              description = "Passwords";
            };
          }
          {
            "SingBox" = {
              href = "https://clash.catvitalio.com";
              description = "SingBox";
            };
          }
          {
            "Home Assistant" = {
              href = "https://assistant.catvitalio.com";
              description = "Smart home";
            };
          }
        ];
      }
    ];
  };

  my.reverseProxy.${domain} = {
    proxyPort = config.services.homepage-dashboard.listenPort;
    proxyWebsockets = true;
  };
}
