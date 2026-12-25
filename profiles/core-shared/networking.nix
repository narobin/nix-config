_: {
  services.tailscale.enable = true;

  security.pki.certificateFiles = [ ../../certs/root_ca.crt ];
}
