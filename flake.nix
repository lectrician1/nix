{

#Define the necessary dependencies (inputs)

inputs = {
nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05"; # Use a recent stable release
disko.url = "github:nix-community/disko";
# Ensure disko uses the same nixpkgs version to prevent conflicts
disko.inputs.nixpkgs.follows = "nixpkgs";
};

#Define the resulting systems (outputs)

outputs = { self, nixpkgs, disko, ... }@inputs: {
# Define a single NixOS configuration for this server
nixosConfigurations.server2 = nixpkgs.lib.nixosSystem {
system = "x86_64-linux";

  # Pass the inputs and the flake itself as special arguments
  specialArgs = { inherit inputs; };

  modules = [
    # 1. The main system configuration (hostId, ZFS support, etc.)
    ./configuration.nix
    
    # 2. The disko module, which adds declarative disk management
    disko.nixosModules.disko
    
    # 3. The disk configuration file itself
    ./disko.nix
    
    # NOTE: hardware-configuration.nix is NOT needed when using disko,
    # as disko provides all the filesystem mounting information.
  ];
};



};
}