{ settings, ... }:
let
  cfg = settings.freeturn;
  backend = "127.0.0.1:${toString cfg.wireguard.port}";
in
{
  apiVersion = "apps/v1";
  kind = "Deployment";
  metadata = {
    name = "freeturn";
    namespace = "freeturn";
    annotations."secret.reloader.stakater.com/reload" = "turn-users";
  };
  spec = {
    replicas = 1;
    selector.matchLabels.app = "freeturn";
    template = {
      metadata.labels.app = "freeturn";
      spec = {
        securityContext.sysctls = [ { name = "net.ipv4.ip_forward"; value = "1"; } ];
        initContainers = [
          {
            name = "prepare-wireguard";
            image = "badouralix/curl-jq";
            command = [ "/bin/sh" "-ec" ];
            env = [ {
              name = "WIREGUARD_PRIVATE_KEY";
              value = cfg.wireguard.privateKey;
            } ];
            args = [ ''
              umask 077
              printf '%s\n' "$WIREGUARD_PRIVATE_KEY" | grep -Eq '^[A-Za-z0-9+/]{43}=$' || {
                echo 'Invalid freeturn.wireguard.privateKey' >&2
                exit 1
              }
              {
                printf '[Interface]\nAddress = ${cfg.wireguard.address}\nListenPort = ${toString cfg.wireguard.port}\nPrivateKey = %s\n' "$WIREGUARD_PRIVATE_KEY"
                jq -er '
                  def safe: type == "string" and (test("[\r\n]") | not);
                  if type != "array" then error("Expected a peer array") else . end
                  | map(
                    if (.username | safe) and (.public_key | test("^[A-Za-z0-9+/]{43}=$"))
                      and (.allowed_ips | type == "array" and length > 0 and all(.[]; type == "string" and test("^[0-9a-fA-F.:]+/[0-9]{1,3}$")))
                    then "\n# \(.username)\n[Peer]\nPublicKey = \(.public_key)\nAllowedIPs = \(.allowed_ips | join(", "))"
                    else error("Invalid WireGuard peer") end
                  ) | join("\n")
                ' /users/users.json
              } > /config/wg0.conf
            '' ];
            volumeMounts = [
              { name = "users"; mountPath = "/users"; readOnly = true; }
              { name = "config"; mountPath = "/config"; }
            ];
          }
        ];
        containers = [
          {
            name = "freeturn";
            image = "ghcr.io/hackdiaz-dev/free-turn-proxy@sha256:0949d7d991313812ce6e1579f9f520ea30ec26cd7348e8701d16ef879bbd9f00";
            env = [
              { name = "CONNECT_ADDR"; value = backend; }
              { name = "LISTEN_ADDR"; value = "0.0.0.0:56000"; }
              { name = "MODE"; value = "udp"; }
              { name = "OBF_PROFILE"; value = "rtpopus3"; }
              { name = "OBF_KEY"; value = cfg.obfKey; }
            ];
          }
          {
            name = "wireguard";
            image = "alpine:3.23";
            securityContext.capabilities.add = [ "NET_ADMIN" ];
            command = [ "/bin/sh" "-ec" ];
            args = [ ''
              apk add --no-cache wireguard-tools iproute2 iptables
              if ip link show wg0 >/dev/null 2>&1; then ip link delete wg0; fi
              wg-quick up /config/wg0.conf
              iptables -t nat -C POSTROUTING -s ${cfg.wireguard.address} -o eth0 -j MASQUERADE ||
                iptables -t nat -A POSTROUTING -s ${cfg.wireguard.address} -o eth0 -j MASQUERADE
              exec sleep infinity
            '' ];
            readinessProbe.exec.command = [ "wg" "show" "wg0" ];
            volumeMounts = [ { name = "config"; mountPath = "/config"; readOnly = true; } ];
          }
        ];
        volumes = [
          { name = "users"; secret.secretName = "turn-users"; }
          { name = "config"; emptyDir.medium = "Memory"; }
        ];
      };
    };
  };
}
