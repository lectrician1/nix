# configuration.nix
{ config, pkgs, ... }:
{
  # Set the networking host ID (required for ZFS)
  networking.hostId = "8425e349";

  # Enable ZFS support in the boot loader and kernel
  boot.supportedFilesystems = [ "zfs" ];
  boot.kernelModules = [ "zfs" ];

  # ZFS Pool Import Options (CRITICAL for non-legacy ZFS root)
  # This tells the NixOS initrd to import the zroot pool early.
  boot.zfs.extraPools = [ "zroot" ]; 
  
  # Use systemd-boot for UEFI systems (recommended default for NixOS)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  
  # Set the timezone (adjust as needed, e.g., "America/New_York")
  time.timeZone = "America/Chicago";
  
  # Define a simple user account
  users.users.nixadmin = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ]; 
    password = "hi";
  };

  # Environment setup (you can add more packages later)
  environment.systemPackages = with pkgs; [ 
    vim 
    git 
    zfs 
    wget 
    ];

  # Allow unfree packages (e.g., specific drivers)
  nixpkgs.config.allowUnfree = true;

  # Set a default console font (optional)
  console.font = "latarcyrheb-sun16";

  # Enable the OpenSSH server so you can SSH in later!
  services.openssh.enable = true;

  # This is crucial for disko to manage the ZFS root datasets
  boot.zfs.devNodes = "/dev/disk/by-id"; 
}