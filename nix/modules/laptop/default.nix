{ den, lib, ... }:

{
  imports = [
    ./built-in-keyboard-lock.nix
    ./power_management.nix
  ];

  den.aspects.laptop.__functor =
    _:
    {
      keyboardLock ? null,
    }:
    {
      name = "laptop";
      includes = [
        den.aspects.laptop.power-management
      ]
      ++ lib.optional (keyboardLock != null) (den.aspects.laptop.built-in-keyboard-lock keyboardLock);
    };
}
