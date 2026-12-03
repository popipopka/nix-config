{ lib, settings, ... }:
let
  inherit (settings) network;
  iface = lib.escapeShellArg network.interface;
  ingress = lib.escapeShellArg network.address;
  egress = lib.escapeShellArg (network.egressAddress or network.address);
  inbound = "-i ${iface} -m conntrack ! --ctstate ESTABLISHED,RELATED";
  splitAddresses = network ? egressAddress && network.egressAddress != network.address;
  turnPorts = if settings.freeturn.enabled or false then toString settings.freeturn.port else "";
  clearTurnRules = ''
    # Remove previous versions of these two port filters, not other firewall rules.
    iptables -w -t mangle -S PREROUTING | awk \
      -v iface=${iface} -v ingress=${ingress} -v egress=${egress} '
        {
          prefix = "-A PREROUTING -d "
          matchBase = "/32 -i " iface " -p udp -m conntrack ! --ctstate RELATED,ESTABLISHED "
          a = prefix ingress matchBase
          b = prefix egress matchBase
          if ((index($0, a) == 1 && substr($0, length(a)+1) ~ /^-m (udp --dport|multiport --dports) [0-9,]+ -j DROP$/) ||
              (index($0, b) == 1 && substr($0, length(b)+1) ~ /^-m (udp ! --dport|multiport ! --dports) [0-9,]+ -j DROP$/) ||
              $0 == b "-j DROP") print substr($0, length("-A PREROUTING ")+1)
        }
      ' | while read -r -a rule; do
        iptables -w -t mangle -D PREROUTING "''${rule[@]}"
      done
  '';
  rules = [
    { table = "mangle"; chain = "PREROUTING"; match = "${inbound} -d ${egress} ! -p udp -j DROP"; }
  ] ++ (if turnPorts == "" then [
    { table = "mangle"; chain = "PREROUTING"; match = "${inbound} -d ${egress} -p udp -j DROP"; }
  ] else [
    { table = "mangle"; chain = "PREROUTING"; match = "${inbound} -d ${egress} -p udp -m multiport ! --dports ${turnPorts} -j DROP"; }
    { table = "mangle"; chain = "PREROUTING"; match = "${inbound} -d ${ingress} -p udp -m multiport --dports ${turnPorts} -j DROP"; }
  ]) ++ [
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
  '' + lib.optionalString splitAddresses (clearTurnRules + lib.concatMapStrings ({ table, chain, match }: ''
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
    ] ++ lib.optional (settings.freeturn.enabled or false) "--kubelet-arg=allowed-unsafe-sysctls=net.ipv4.ip_forward";
  };
}
