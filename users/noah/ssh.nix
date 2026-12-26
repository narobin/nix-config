{
  lib,
  osConfig,
  ...
}:
let
  inherit (osConfig.my.network) tailnetDomain;
  tailnetPattern = "*.${tailnetDomain}";
in
{
  home.file.".ssh/github.pub".source = ./resources/github.pub;
  home.file.".ssh/remote-access.pub".source = ./resources/remote-access.pub;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "github.com" = lib.hm.dag.entryBefore (lib.optional (tailnetDomain != null) tailnetPattern) {
        User = "git";
        IdentitiesOnly = "yes";
        IdentityFile = "~/.ssh/github.pub";
      };
    }
    // lib.optionalAttrs (tailnetDomain != null) {
      ${tailnetPattern} = lib.hm.dag.entryBefore [ "local-1password-agent" ] {
        IdentitiesOnly = "yes";
        IdentityFile = "~/.ssh/remote-access.pub";
      };
    };
  };
}
