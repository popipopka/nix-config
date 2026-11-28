{
  timeZone = "Europe/Moscow";


  disk = "/dev/vda";

  network = {
    interface = "ens3";
    address = "PUBLIC_IPV4";
    prefixLength = 32;
    gateway = "GATEWAY_IPV4";
  };

  k3s.serverAddr = "SERVER_IPV4";

  vkTurnProxy = {
    enabled = false;

    obfKey = "OBF_KEY";
  };

  vaultwarden = {
    enabled = false;
    domain = "DOMAIN_NAME";
  };

  singbox = {
    enabled = false;
    proxy = {
      hy2Turn = { enabled = true; port = 4443; };
      naive = { enabled = true; port = 31001; };
      tuic = { enabled = false; port = 31003; };
      anytls = { enabled = false; port = 31002; };
    };
  };
}
