# Security

Found a weakness in Slowlight? Please do not open a public issue. Use [Report a vulnerability](https://github.com/dawidolko/Slowlight/security/advisories/new) on GitHub and say what you did, what happened and which version or address it was.

Only the newest version on the default branch is looked after.

The program opens no network connection and needs no administrator rights. It reads `config.toml` and `.wgsl` files from its settings folder, and writes there, to the folder you name in an export, and to the autostart entry when you ask for it.
