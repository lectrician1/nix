# disko.nix
{ config, pkgs, ... }: {
  # --- 1. DISK DEFINITION (Partitioning the physical drive) ---
  disko.devices = {
    disk = {
      # This is the single SSD device where Debian currently lives.
      rootdisk = {
        type = "disk";
        # !! YOU MUST REPLACE THE PLACEHOLDER BELOW with the actual ID of your SSD (e.g., /dev/disk/by-id/ata-Crucial_SSD_123456) !!
        device = "/dev/disk/by-id/SSD-ID-HERE"; 
        
        content = {
          type = "gpt"; 
          partitions = {
            
            # Partition 1: EFI System Partition (for booting)
            ESP = {
              size = "512M";
              type = "EF00"; 
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            
            # Partition 2: Dedicated Swap Partition
            swap = {
              size = "4G";
              type = "8200"; 
              content = {
                type = "swap";
                randomEncryption = true; 
              };
            };

            # Partition 3: The rest of the disk, linked to the ZFS pool 'zroot'
            zfs_root = {
              size = "100%"; 
              content = {
                type = "zfs";
                pool = "zroot"; # <--- This partition feeds the 'zroot' pool defined below
              };
            };
          };
        };
      };
    };
    
    # --- 2. ZPOOL DEFINITION (Creating the datasets and mounting them) ---
    zpool = {
      zroot = {
        type = "zpool";

        mode = {
          topology = {
            type = "topology";
            vdev = [
              {
                # This syntax expects a disk called 'data1' with a gpt partition called 'zfs'.
                members = [ "rootdisk/zfs_root" ];
                # It's also possible to use the full path of the device or partition
                # members = [ "/dev/disk/by-id/wwn-0x5000c500af8b2a14" ];
              }
            ];
          };
        };
        

        # Global ZFS Filesystem Options (applied to datasets unless overridden)
        rootFsOptions = {
          compression = "zstd";
        };
        
        # --- DATASET DEFINITIONS (The actual filesystems for NixOS) ---
        datasets = {
          # The root dataset (/) 
          root = { 
            mountpoint = "/"; 
            type = "zfs_fs";
          };
          
          # Required for the Nix store
          nix = { mountpoint = "/nix"; 
            type = "zfs_fs";}; 
          
          # User home directory
          home = { mountpoint = "/home"; 
            type = "zfs_fs";};
          
          # System variable data (e.g., logs)
          var = { mountpoint = "/var"; 
            type = "zfs_fs";};
        };
      };
    };
  };
}