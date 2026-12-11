{ settings, ... }:
[
  {
    apiVersion = "v1";
    kind = "Secret";
    metadata = { name = "bitwarden-sm-auth"; namespace = "telegram-mcp"; };
    type = "Opaque";
    stringData.token = settings.bitwarden.accessToken;
  }
  {
    apiVersion = "k8s.bitwarden.com/v1";
    kind = "BitwardenSecret";
    metadata = { name = "telegram-mcp-config"; namespace = "telegram-mcp"; };
    spec = {
      organizationId = settings.bitwarden.organizationId;
      secretName = "telegram-mcp-config";
      authToken = { secretName = "bitwarden-sm-auth"; secretKey = "token"; };
      map = [ {
        bwSecretId = settings.telegramMcp.bitwarden.configSecretId;
        secretKeyName = "config.toml";
      } ];
    };
  }
]
