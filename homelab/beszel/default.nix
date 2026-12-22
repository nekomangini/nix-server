{ config, ... }:

{
  age.secrets.beszel-agent.file = ../../secrets/beszel-env.age;

  services = {
    beszel = {
      hub = {
        enable = true;
        host = "0.0.0.0";
        port = 8090;
        environment = {
          # APP_URL = "http://192.168.1.200:8090";
          APP_URL = "http://beszel.home";
        };
      };
      agent = {
        enable = true;
        environmentFile = config.age.secrets.beszel-agent.path;
        environment.LISTEN = "127.0.0.1:45876";

      };
    };
  };

  networking.firewall.allowedTCPPorts = [ 8090 ];
}
