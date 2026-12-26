# midudev/tap

Homebrew packages for [@midudev](https://github.com/midudev) projects.

## Install a project

Use the full package name to install a project directly. Homebrew adds the tap
and grants trust to the selected package.

| Project | Install | Update |
| --- | --- | --- |
| [runai](https://github.com/midudev/canirun.ai/tree/main/packages/runai) | `brew install midudev/tap/runai` | `brew upgrade midudev/tap/runai` |
| [Midulive](https://github.com/midudev/midulive) | `brew install --cask midudev/tap/midulive` | `brew upgrade --cask midudev/tap/midulive` |

### runai

Find and run local AI models that fit your hardware. Both `runai` and `run-ai`
launch the CLI. Homebrew builds the pinned llama.cpp v1.2.0 source on all
supported platforms, with Metal on Apple silicon. The local API requires
a bearer key. Restart older servers after upgrading and use
`OPENAI_API_KEY=$(runai api-key)` with trusted local clients.

```sh
runai doctor
runai recommend
```

### Midulive

Live streaming and recording studio for Apple Silicon Macs running macOS Sonoma
or later. Each release of Midulive updates the cask here.

## Using short names

To install by short name with Homebrew 7, add the tap once and trust the
package you want to install. For example, to install runai:

```sh
brew tap midudev/tap
brew trust --formula midudev/tap/runai
brew install runai
```

See [Homebrew's tap documentation](https://docs.brew.sh/Taps) for trust options.
