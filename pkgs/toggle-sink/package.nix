{ writeShellApplication, wireplumber }:

writeShellApplication {
  name = "toggle-sink";
  runtimeInputs = [ wireplumber ];
  text = builtins.readFile ./src/toggle-sink.sh;
}
