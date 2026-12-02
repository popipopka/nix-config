{ settings, ... }:
{
  boot.kernelModules = [ "wireguard" ];
  networking.firewall.allowedUDPPorts = [ settings.freeturn.port ];

  services.k3s.manifests = {
    bitwarden-operator.content = import ../charts/bitwarden.nix {};
    reloader.content = import ../charts/reloader.nix {};
    freeturn-namespace.content = import ./namespace.nix;
    freeturn-service.content = import ./service.nix { inherit settings; };
    freeturn-deployment.content = import ./deployment.nix { inherit settings; };
    freeturn-secret.content = import ./secret.nix { inherit settings; };
  };
}
