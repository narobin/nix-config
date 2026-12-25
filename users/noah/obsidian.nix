_: {
  programs.obsidian = {
    enable = true;
    cli.enable = true;
    vaults."coppermind" = {
      target = "coppermind";
    };
  };
}
