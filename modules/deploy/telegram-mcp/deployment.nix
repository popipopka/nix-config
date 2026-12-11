{
  apiVersion = "apps/v1";
  kind = "Deployment";
  metadata = { name = "telegram-mcp"; namespace = "telegram-mcp"; };
  spec = {
    replicas = 1;
    strategy.type = "Recreate";
    selector.matchLabels.app = "telegram-mcp";
    template = {
      metadata.labels.app = "telegram-mcp";
      spec = {
        securityContext.fsGroup = 10001;
        containers = [ {
          name = "telegram-mcp";
          image = "ghcr.io/n24q02m/telegram:latest";
          readinessProbe.httpGet = { path = "/health"; port = 8080; };
          volumeMounts = [
            { name = "state"; mountPath = "/home/appuser/.n24q02m/telegram"; }
            {
              name = "config";
              mountPath = "/home/appuser/.n24q02m/telegram/config.toml";
              subPath = "config.toml";
              readOnly = true;
            }
          ];
        } ];
        volumes = [
          { name = "state"; persistentVolumeClaim.claimName = "telegram-mcp"; }
          { name = "config"; secret.secretName = "telegram-mcp-config"; }
        ];
      };
    };
  };
}
