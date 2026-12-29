{
  lib,
  config,
  ...
}: {
  options.dns = {
    enable = lib.mkEnableOption "enables systemd-resolved with DNS-over-TLS";
  };

  config = lib.mkIf config.dns.enable {
    # The upstream resolver embeds a per-profile identifier, so it lives in an
    # untracked /etc/systemd/resolved.conf.d drop-in rather than here.
    services.resolved = {
      enable = true;

      settings.Resolve = {
        DNSOverTLS = true;
        # Route every lookup to the global resolver, not DHCP-supplied servers.
        Domains = ["~."];
        # Any device on the LAN can answer an LLMNR query with a false address.
        LLMNR = false;
      };
    };

    # Replies to multicast mDNS queries come from the responder's own address, so
    # conntrack does not match them and `.local` lookups fail without this.
    networking.firewall.interfaces.enp10s0.allowedUDPPorts = [5353];

    # Both keys are required: per NetworkManager.conf(5) the `main` setting "has
    # no effect if the main dns plugin is already systemd-resolved", which
    # resolved.nix:224 hardcodes, hence mkForce.
    networking.networkmanager = {
      dns = lib.mkForce "none";
      settings.main.systemd-resolved = false;
    };
  };
}
