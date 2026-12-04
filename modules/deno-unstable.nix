# Temporary workaround: take deno (and therefore librusty_v8) from the nixpkgs-unstable input.
#
# nixos-26.05 as of 2026-11-29 contains the backport "deno: 2.8.3 -> 2.9.8"
# (NixOS/nixpkgs#580339), whose dependency rusty-v8 150.4.0 fails to build there:
# `gn gen` aborts with
#   ERROR at //build/toolchain/gcc_toolchain.gni:413:13: Assignment had no effect.
# It is reported in NixOS/nixpkgs#594759 and reverted in NixOS/nixpkgs#594454
# (merge commit b2af9429bfe9b95f6d76b5fc2788627978c5b4ff), which is still waiting
# for Hydra to reach the nixos-26.05 branch.
#
# deno is pulled in by yt-dlp (mealie on gmktec, liverecord's channel recorder),
# so the whole system switch was blocked on it.
#
# TODO: delete this module (and its imports in lib/mkHome.nix, lib/mkSystem.nix)
# once this prints 2.8.3:
#   nix eval --raw github:NixOS/nixpkgs/nixos-26.05#deno.version
{nixpkgs-unstable, ...}: {
  nixpkgs.overlays = [
    # Last overlay in the list wins, so this takes precedence over whatever the
    # other inputs put in `nixpkgs.overlays`.
    (
      final: prev: let
        # Our nixpkgs-unstable input is 26.11pre, which dropped x86_64-darwin:
        # evaluating any package there throws. Keep the 26.05 deno for the Intel
        # Mac home configuration (if it ever needs deno, pin nixpkgs instead).
        intelDarwin = prev.stdenv.hostPlatform.isDarwin && prev.stdenv.hostPlatform.isx86_64;
      in {
        deno =
          if intelDarwin
          then prev.deno
          else nixpkgs-unstable.deno;
      }
    )
  ];
}
