{
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    git
    neovim
    ripgrep
    uutils-coreutils-noprefix
    xh
    moor
    rsync
    ouch
  ];
}
