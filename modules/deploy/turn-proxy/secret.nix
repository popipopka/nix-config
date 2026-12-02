{ settings, ... }:
[
  {
    apiVersion = "v1";
    kind = "Secret";
    metadata = { name = "bitwarden-sm-auth"; namespace = "turn-proxy"; };
    type = "Opaque";
    stringData.token = settings.bitwarden.accessToken;
  }
  {
    apiVersion = "k8s.bitwarden.com/v1";
    kind = "BitwardenSecret";
    metadata = { name = "turn-users"; namespace = "turn-proxy"; };
    spec = {
      organizationId = settings.bitwarden.organizationId;
      secretName = "turn-users";
      authToken = { secretName = "bitwarden-sm-auth"; secretKey = "token"; };
      map = [ {
        bwSecretId = settings.turnProxy.bitwarden.usersSecretId;
        secretKeyName = "users.json";
      } ];
    };
  }
]
