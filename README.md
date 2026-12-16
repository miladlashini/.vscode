# VS Code configuration

Personal VS Code configuration, used as the `.vscode` folder of any project.

| File | Content | Takes effect |
|---|---|---|
| `settings.json` | settings of every project that contains this folder | when the project is opened |
| `markdown-preview-light.css` | light background for the Markdown preview | when the project is opened |
| `extensions.json` | recommended extensions | VS Code offers them; `./sync.sh extensions` installs all |
| `user/settings.json` | user settings | after `./sync.sh apply` |
| `user/keybindings.json` | shortcuts | after `./sync.sh apply` |
| `user/snippets/` | snippets | after `./sync.sh apply` |

VS Code reads shortcuts, user settings and snippets only from its user folder. `./sync.sh apply`
copies them there and backs up the files it replaces; `./sync.sh save` copies the current ones back
into `user/`.

Settings that belong to one project (paths, build folders) do not go here. They go into a
`<project>.code-workspace` file in that project:

```json
{
    "folders": [{ "path": "." }],
    "settings": { "cmake.sourceDirectory": "${workspaceFolder}/src" }
}
```

## Add it to a project

As a submodule, recorded in the project:

```sh
git submodule add https://github.com/miladlashini/.vscode.git .vscode
```

As a private clone, which leaves no trace in the project's repository:

```sh
git clone https://github.com/miladlashini/.vscode.git .vscode
echo "/.vscode/" >> "$(git rev-parse --git-path info/exclude)"
```
