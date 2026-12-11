{
  apiVersion = "v1";
  kind = "PersistentVolumeClaim";
  metadata = { name = "telegram-mcp"; namespace = "telegram-mcp"; };
  spec = {
    accessModes = [ "ReadWriteOnce" ];
    storageClassName = "local-path";
    resources.requests.storage = "1Gi";
  };
}
