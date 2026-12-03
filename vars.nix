{
  username = "nalon";
  fullName = "Nalon";
  email = "nalonof@gmail.com";

  gpu = "nvidia"; # "nvidia" or "amd"
  disk = "/dev/disk/by-id/nvme-CT1000P3PSSD8_2250E6922EC1";

  # Public keys allowed to log in over SSH.
  # Replace with YOUR keys. An empty list disables the SSH server.
  sshKeys = [
    "ssh-ed25519 AAAA...your-public-key"
  ];
}
