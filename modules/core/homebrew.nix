{ username, inputs, ... }: {
#  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      upgrade = true;

      cleanup = "none";
    };

    taps = [
      "lightpanda-io/browser"
    ];
    brews = [
      "node"
      "dive"
      "lightpanda-io/browser/lightpanda"
    ];
    casks = [
      "iterm2"
      "telegram"

      "orbstack"

      "appcleaner"
      "betterdisplay"
      "macs-fan-control"
      "rectangle"
    ];
  };

#  nix-homebrew = {
#    enable = false;
#    user = "${username}";
#
#    enableRosetta = true;
#    autoMigrate = true;
#    mutableTaps = true;
#  };
}