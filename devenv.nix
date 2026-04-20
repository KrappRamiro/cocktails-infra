{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: {
  languages.opentofu = {
    enable = true;
  };
}
