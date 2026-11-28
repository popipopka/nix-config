{ lib, settings, ... }:
{
  networking.firewall = {
    allowedTCPPorts = lib.optional settings.singbox.proxy.naive.enabled settings.singbox.proxy.naive.port
      ++ lib.optional settings.singbox.proxy.anytls.enabled settings.singbox.proxy.anytls.port;
    allowedUDPPorts = lib.optional settings.singbox.proxy.tuic.enabled settings.singbox.proxy.tuic.port;
  };

  services.k3s.manifests = {
    cert-manager.content = import ../charts/cert-manager.nix {};
    reloader.content = import ../charts/reloader.nix {};
    singbox-namespace.content = import ./namespace.nix {};
    singbox-service.content = import ./service.nix { inherit lib settings; };
    bitwarden-operator.content = import ../charts/bitwarden.nix {};
    singbox-deployment.content = import ./deployment.nix { inherit settings; };
    singbox-config.content = import ./config.nix { inherit settings; };
    singbox-secret.content = import ./secret.nix { inherit settings; };
    singbox-certificate.content = import ./certificate.nix { inherit settings; };
  };
}
