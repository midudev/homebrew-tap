# midudev/tap

Homebrew packages for [@midudev](https://github.com/midudev) projects.

## Install a project

Use the full package name to install a project directly. Homebrew adds the tap
and grants trust to the selected package.

| Project | Install | Update |
| --- | --- | --- |
| [runai](https://github.com/midudev/canirun.ai/tree/main/packages/runai) | `brew install midudev/tap/runai` | `brew upgrade midudev/tap/runai` |
| [Midulive](https://github.com/midudev/midulive) | `brew install --cask midudev/tap/midulive` | `brew upgrade --cask midudev/tap/midulive` |
| [Silice](#silice) | `brew install midudev/tap/silice` | `brew upgrade midudev/tap/silice` |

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

### Silice

Cut, join and convert video and audio on **Apple Silicon Macs running macOS 26
or later**. The formula installs the prebuilt CLI. It uses VideoToolbox and
Metal and accepts familiar FFmpeg options.

```sh
brew install midudev/tap/silice
silice -version
```

Save a five-second clip from a local video or extract a frame as a JPEG.

```sh
silice -ss 1.5 -t 5 -i input.mp4 -c copy clip.mp4
silice -ss 2 -i input.mp4 -frames:v 1 cover.jpg
```

Update with `brew upgrade midudev/tap/silice`. Run `silice -h` for help in Spanish.
If an older copy is on your path, check `type -a silice` and run
`"$(brew --prefix)/bin/silice" -version` to check the Homebrew installation.

## Using short names

To install by short name with Homebrew 7, add the tap once and trust the
package you want to install. For example, to install runai:

```sh
brew tap midudev/tap
brew trust --formula midudev/tap/runai
brew install runai
```

See [Homebrew's tap documentation](https://docs.brew.sh/Taps) for trust options.
