{ lib, settings, ... }:
{
  imports = []
    ++ lib.optional settings.singbox.enabled ./singbox
    ++ lib.optional settings.vaultwarden.enabled ./vaultwarden
    ++ lib.optional (settings.freeturn.enabled or false) ./freeturn
    ++ lib.optional (settings.telegramMcp.enabled or false) ./telegram-mcp;
}
