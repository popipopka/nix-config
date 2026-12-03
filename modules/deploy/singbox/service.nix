{ lib, settings, ... }:
let
  inherit (settings.singbox) proxy;
  ports = []
    ++ lib.optional proxy.naive.enabled {
        name = "naive";
        protocol = "TCP";
        nodePort = proxy.naive.port;
        port = 1443;
        targetPort = 1443;
      }
    ++ lib.optional proxy.anytls.enabled {
        name = "anytls";
        protocol = "TCP";
        nodePort = proxy.anytls.port;
        port = 2443;
        targetPort = 2443;
      }
    ++ lib.optional proxy.tuic.enabled {
        name = "tuic";
        protocol = "UDP";
        nodePort = proxy.tuic.port;
        port = 3443;
        targetPort = 3443;
      };
in
[]
++ lib.optional (ports != []) {
  apiVersion = "v1";
  kind = "Service";
  metadata = {
    name = "singbox";
    namespace = "singbox";
  };
  spec = {
    type = "NodePort";
    selector.app = "singbox";
    inherit ports;
  };
}
