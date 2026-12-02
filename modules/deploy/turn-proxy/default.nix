{ settings, ... }:
{
  boot.kernelModules = [ "wireguard" ];
  networking.firewall.allowedUDPPorts = with settings.turnProxy; [ freeturn.port srtp.port ];

  services.k3s.manifests = {
    bitwarden-operator.content = import ../charts/bitwarden.nix {};
    reloader.content = import ../charts/reloader.nix {};
    turn-proxy-namespace.content = import ./namespace.nix;
    turn-proxy-service.content = import ./service.nix { inherit settings; };
    turn-proxy-deployment.content = import ./deployment.nix { inherit settings; };
    turn-proxy-secret.content = import ./secret.nix { inherit settings; };
  };
}
