_: {
  programs.iamb = {
    enable = true;
    settings = {
      default_profile = "kybernet";
      profiles = {
        kybernet = {
          user_id = "@noah:kyber.land";
        };
      };
      image_preview = {
        protocol = {
          size = {
            height = 10;
            width = 66;
          };
          type = "kitty";
        };
      };
      notifications = {
        enabled = true;
      };

    };
  };
}
