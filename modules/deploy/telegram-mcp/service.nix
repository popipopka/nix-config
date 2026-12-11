{
  apiVersion = "v1";
  kind = "Service";
  metadata = { name = "telegram-mcp"; namespace = "telegram-mcp"; };
  spec = {
    type = "ClusterIP";
    selector.app = "telegram-mcp";
    ports = [ { port = 8080; targetPort = 8080; } ];
  };
}
