{ settings, ... }:
{
  apiVersion = "v1";
  kind = "Service";
  metadata = { name = "freeturn"; namespace = "freeturn"; };
  spec = {
    type = "NodePort";
    selector.app = "freeturn";
    ports = [
      { name = "freeturn"; protocol = "UDP"; nodePort = settings.freeturn.port; port = 56000; targetPort = 56000; }
    ];
  };
}
