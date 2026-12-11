{ settings, ... }:
{
  apiVersion = "v1";
  kind = "ConfigMap";
  metadata = {
    name = "singbox";
    namespace = "singbox";
  };
  data = {
    "config.json" = builtins.toJSON {
      log = {
        level = "info";
        timestamp = true;
      };
      inbounds = []
        ++ (if settings.singbox.proxy.naive.enabled then [
          {
            type = "naive";
            tag = "naive-in";
            listen = "::";
            listen_port = 1443;
            network = "tcp";
            tls = {
              enabled = true;
              server_name = settings.singbox.domain;
              certificate_path = "/etc/sing-box/tls.crt";
              key_path = "/etc/sing-box/tls.key";
            };
          }
        ] else [])
        ++ (if settings.singbox.proxy.anytls.enabled then [
          {
            type = "anytls";
            tag = "anytls-in";
            listen = "::";
            listen_port = 2443;
            tls = {
              enabled = true;
              server_name = settings.singbox.domain;
              certificate_path = "/etc/sing-box/tls.crt";
              key_path = "/etc/sing-box/tls.key";
            };
          }
        ] else [])
        ++ (if settings.singbox.proxy.tuic.enabled then [
          {
            type = "tuic";
            tag = "tuic-in";
            listen = "::";
            listen_port = 3443;
            congestion_control = "cubic";
            zero_rtt_handshake = false;
            tls = {
              enabled = true;
              server_name = settings.singbox.domain;
              certificate_path = "/etc/sing-box/tls.crt";
              key_path = "/etc/sing-box/tls.key";
              alpn = [
                "h3"
              ];
            };
          }
        ] else [])
        ++ (if settings.singbox.proxy.cloudflare.enabled or false then [
          {
            type = "cloudflared";
            tag = "tunnel-cloudflared-in";
            token = assert settings.singbox.proxy.cloudflare.token != "";
              settings.singbox.proxy.cloudflare.token;
          }
        ] else [])
        ++ (if settings.singbox.proxy.tunnelVlessWs.enabled or false then [
          {
            type = "vless";
            tag = "tunnel-vless-ws-in";
            listen = "127.0.0.1";
            listen_port = settings.singbox.proxy.tunnelVlessWs.port;
            transport = {
              type = "ws";
              path = "/vless-ws";
            };
          }
        ] else []);
      
      outbounds = [
        {
          type = "direct";
          tag = "direct";
        }
        {
          type = "block";
          tag = "block";
        }
      ];
      route = {
        final = "direct";
      };
      experimental = {
        clash_api = {
          external_controller = "127.0.0.1:9090";
        };
      };
    };
  };
}
