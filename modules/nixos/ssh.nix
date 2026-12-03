{ vars, ... }:
{
  # SSH client config (system-wide)
  programs.ssh = {
    startAgent = true;
    extraConfig = ''
      Host github.com
        HostName github.com
        User git
        IdentityFile ~/.ssh/id_ed25519
        IdentitiesOnly yes

      Host *
        ServerAliveInterval 60
        ServerAliveCountMax 3
        ControlMaster auto
        # Requires: mkdir -p ~/.ssh/sockets
        ControlPath ~/.ssh/sockets/%r@%h:%p
        ControlPersist 600
        PasswordAuthentication no
        PubkeyAuthentication yes
    '';
  };

  # SSH server config (system-wide)
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.${vars.username}.openssh.authorizedKeys.keys = vars.sshKeys;

  # Directory for the ControlMaster sockets (see ControlPath above)
  systemd.tmpfiles.rules = [
    "d /home/${vars.username}/.ssh 0700 ${vars.username} users -"
    "d /home/${vars.username}/.ssh/sockets 0700 ${vars.username} users -"
  ];
}
