{ username, ... }:
let
  avatar = ../../../assets/usericon.jpeg;
in
{
  systemd.tmpfiles.rules = [
    "L+ /var/lib/AccountsService/icons/${username} - - - - ${avatar}"
  ];
}
