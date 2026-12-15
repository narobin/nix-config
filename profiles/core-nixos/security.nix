_: {
  users.mutableUsers = false;

  security = {
    pki.certificateFiles = [ ./origin_ca_ecc_root.pem ];
  };
}
