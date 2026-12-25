{ pkgs, ... }: {
  imports = [
    ./proxy.nix
    ./tailscale.nix
  ];

  options.my.profiles.relay = { };

  config.assertions = [
    {
      assertion = pkgs.stdenv.hostPlatform.isLinux;
      message = "the relay role can only be used by Linux machines";
    }
  ];
}
