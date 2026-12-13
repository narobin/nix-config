_: {
  sops = {
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    defaultSopsFile = ../../secrets/default.yaml;

    # TODO: move these secret declarations to where they're used
    secrets = {
      "cloudflare/token" = { };
      "noah/password" = {
        neededForUsers = true;
      };
    };
  };
}
