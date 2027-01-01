{
  inputs = {
fingerprint-06cb-009a.url = "github:ahbnr/nixos-06cb-009a-fingerprint-sensor";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    serpantinum.url = "github:ilyamiro/serpantinum"; # check serpantinum.dev for exact repo URL
   };

  outputs = { self, nixpkgs, serpantinum, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs serpantinum; };
      modules = [
inputs.fingerprint-06cb-009a.nixosModules.open-fprintd
inputs.fingerprint-06cb-009a.nixosModules.python-validity
serpantinum.nixosModules.default
        ./configuration.nix
        ({ pkgs, ... }: {
    nixpkgs.overlays = [
      (final: prev: {
        open-fprintd = prev.open-fprintd.overridePythonAttrs (old: {
          dontCheckRuntimeDeps = true;
          postInstall = (old.postInstall or "") + ''
            find "$out" -name "METADATA" -exec sed -i 's/^Version: 0\.6$/Version: 0.7/' {} +
          '';
        });
      })
    ];
  })
];
};
};
}
