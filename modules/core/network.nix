{ host, ... }:
let
  inherit (import ../../hosts/${host}/variables.nix) network;
in
{
  networking = {
    hostName = host;
    useDHCP = false;
    
    interfaces.${network.interface}.ipv4 = {
      addresses = [
        { 
          address = network.address; 
          prefixLength = network.prefixLength; 
        }
      ] ++ (if network ? egressAddress && network.egressAddress != network.address then [
        {
          address = network.egressAddress;
          prefixLength = network.prefixLength;
        }
      ] else []);
      routes = [
        {
          address = "0.0.0.0";
          prefixLength = 0;
          via = network.gateway;
          options = {
            onlink = "";
            src = network.egressAddress or network.address;
          };
        }
      ];
    };
    
    nameservers = [ "1.1.1.1" "9.9.9.9" ];

    firewall = {
      enable = true;
      allowedTCPPorts = [
        22
        80
        443
      ];
    };
  };
}
