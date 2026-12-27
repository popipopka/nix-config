{ pkgs, ... }: {
  nixpkgs.config = {
    allowUnfree = true;
    allowCollisions = true;
  };

  environment = {
    systemPackages = with pkgs; [
      nixd

      bun

      pandoc  # Docs converter
      typst   # PDF engine for pandoc
      poppler-utils # PDF utils
      mermaid-cli # Diagrams utils

      ripgrep

      gh
      glab
    ];

    shells = with pkgs; [
      fish
    ];
  };
}
