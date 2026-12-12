{
  username = "your-username";
  fullName = "YOUR NAME";
  email = "your-email@example.com";

  gpu = "nvidia"; # "nvidia" or "amd"

  # Disk to install on. WARNING: disko ERASES it.
  # Find yours with: ls -l /dev/disk/by-id
  disk = "/dev/disk/by-id/your-disk-id";

  # Public keys allowed to log in over SSH.
  # Replace with YOUR keys. An empty list means nobody can log in remotely
  # (the SSH server still runs and its port stays open).
  sshKeys = [
    "ssh-ed25519 AAAA...your-public-key"
  ];
}
