{ pkgs, ... }: {
  services.foundationdb = {
    enable = true;
    package = pkgs.foundationdb;
    dataDir = "/srv/fdb";
  };
}
