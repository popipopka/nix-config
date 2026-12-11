{ settings, ... }:
{
  services.k3s.manifests = {
    bitwarden-operator.content = import ../charts/bitwarden.nix {};
    telegram-mcp-namespace.content = import ./namespace.nix;
    telegram-mcp-storage.content = import ./storage.nix;
    telegram-mcp-deployment.content = import ./deployment.nix;
    telegram-mcp-service.content = import ./service.nix;
    telegram-mcp-secret.content = import ./secret.nix { inherit settings; };
  };
}
