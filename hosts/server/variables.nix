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
      tunnelVlessWs = {
        enabled = false;
        port = 33000;
        token = "CLOUDFLARED_TOKEN";
      };
      hy2Turn = {
        enabled = false;
        port = 32000;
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

  turnProxy = {
    enabled = false;

    freeturn = {
      port = 32001;
      obfKey = "OBF_KEY";
    };
    srtp.port = 32002;

    wireguard = {
      port = 51820;
      address = "10.77.0.1/24";
      privateKey = "WIREGUARD_PRIVATE_KEY";
    };

    bitwarden.usersSecretId = "TURN_USERS_SECRET_ID";
  };

  vkTurnProxy = {
    enabled = false;
    obfKey = "OBF_KEY";
  };

  vaultwarden = {
    enabled = false;
    domain = "DOMAIN_NAME";
  };
}
