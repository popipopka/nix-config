{
  timeZone = "Europe/Moscow";

  disk = "/dev/vda";

  network = {
    interface = "ens3";
    address = "PUBLIC_IPV4";
    egressAddress = "EGRESS_IPV4";
    prefixLength = 32;
    gateway = "GATEWAY_IPV4";
  };

  k3s.workersAddr = [
    "WORKER_IPV4"
  ];

  singbox = {
    enabled = false;
    domain = "DOMAIN_NAME";

    proxy = {
      cloudflare = {
        enabled = false;
        token = "CLOUDFLARED_TOKEN";
      };
      tunnelVlessWs = {
        enabled = false;
        port = 33000;
      };
      naive = {
        enabled = false;
        port = 31001;
      };
      tuic = {
        enabled = false;
        port = 31003;
      };
      anytls = {
        enabled = false;
        port = 31002;
      };
    };

    bitwarden.usersSecretId = "SECRET_ID";
  };

  bitwarden = {
    accessToken = "ACCESS_TOKEN";
    organizationId = "ORG_ID";
  };

  freeturn = {
    enabled = false;

    port = 32000;
    obfKey = "OBF_KEY";

    wireguard = {
      port = 51820;
      address = "10.77.0.1/24";
      privateKey = "WIREGUARD_PRIVATE_KEY";
    };

    bitwarden.usersSecretId = "TURN_USERS_SECRET_ID";
  };

  telegramMcp = {
    enabled = false;
    bitwarden.configSecretId = "TELEGRAM_MCP_CONFIG_SECRET_ID";
  };

  vaultwarden = {
    enabled = false;
    domain = "DOMAIN_NAME";
  };
}
