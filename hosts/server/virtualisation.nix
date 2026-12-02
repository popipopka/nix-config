{ lib, settings, ... }:
let
  inherit (settings) network;
  iface = lib.escapeShellArg network.interface;
  ingress = lib.escapeShellArg network.address;
  egress = lib.escapeShellArg (network.egressAddress or network.address);
  inbound = "-i ${iface} -m conntrack ! --ctstate ESTABLISHED,RELATED";
  splitAddresses = network ? egressAddress && network.egressAddress != network.address;
  turnPorts = lib.concatMapStringsSep "," toString ([ 31000 ]
    ++ lib.optionals (settings.turnProxy.enabled or false) [ settings.turnProxy.freeturn.port settings.turnProxy.srtp.port ]);
  rules = [
    { table = "mangle"; chain = "PREROUTING"; match = "${inbound} -d ${egress} ! -p udp -j DROP"; }
    { table = "mangle"; chain = "PREROUTING"; match = "${inbound} -d ${egress} -p udp -m multiport ! --dports ${turnPorts} -j DROP"; }
    { table = "mangle"; chain = "PREROUTING"; match = "${inbound} -d ${ingress} -p udp -m multiport --dports ${turnPorts} -j DROP"; }
    { table = "nat"; chain = "POSTROUTING"; match = "-o ${iface} -s 10.42.0.0/16 -j SNAT --to-source ${egress}"; }
  ];
in
{
  networking.firewall.extraCommands = lib.concatMapStringsSep "\n" (address: ''
    iptables -A nixos-fw -s ${lib.escapeShellArg address} -p tcp -m multiport --dports 6443,10250 -j nixos-fw-accept
    iptables -A nixos-fw -s ${lib.escapeShellArg address} -p udp --dport 51820 -j nixos-fw-accept
  '') settings.k3s.workersAddr + ''
    iptables -A nixos-fw -i cni0 -s 10.42.0.0/16 -p tcp --dport 6443 -j nixos-fw-accept
    iptables -A nixos-fw -i flannel-wg -s 10.42.0.0/16 -p tcp --dport 6443 -j nixos-fw-accept
  '' + lib.optionalString splitAddresses (lib.concatMapStrings ({ table, chain, match }: ''
    iptables -w -t ${table} -C ${chain} ${match} 2>/dev/null || iptables -w -t ${table} -I ${chain} 1 ${match}
  '') rules);

  networking.firewall.extraStopCommands = lib.optionalString splitAddresses (lib.concatMapStrings ({ table, chain, match }: ''
    iptables -w -t ${table} -D ${chain} ${match} 2>/dev/null || true
  '') rules);

  services.k3s = {
    enable = true;
    role = "server";
    disable = [
      "metrics-server"
    ];
    extraFlags = [
      "--write-kubeconfig-mode=600"
      "--flannel-backend=wireguard-native"
    ] ++ lib.optional settings.turnProxy.enabled "--kubelet-arg=allowed-unsafe-sysctls=net.ipv4.ip_forward";
  };
}
