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
launch the CLI. On Apple silicon, Homebrew builds a native Metal binding
for Inkling 2 Mini, Muse Glimmer 1.5 and Qwen4. Other platforms use the
prebuilt llama.cpp bindings.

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
