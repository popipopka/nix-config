{ settings, ... }:
{
  apiVersion = "v1";
  kind = "Service";
  metadata = { name = "turn-proxy"; namespace = "turn-proxy"; };
  spec = {
    type = "NodePort";
    selector.app = "turn-proxy";
    ports = [
      { name = "freeturn"; protocol = "UDP"; nodePort = settings.turnProxy.freeturn.port; port = 56000; targetPort = 56000; }
      { name = "srtp"; protocol = "UDP"; nodePort = settings.turnProxy.srtp.port; port = 56001; targetPort = 56001; }
    ];
  };
}
