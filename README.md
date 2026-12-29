# badger

Badger Engine umbrella package, CLI, and x86-64 Linux VM toolchain setup (pure-Rattle 3D game engine)

## Role in Badger Engine

This is the entry point of the engine: the umbrella package that composes the other Badger repositories, the command-line tool, and the setup of the x86-64 Linux VM that provides the Rattle toolchain.

## Repositories

- [badger](https://github.com/rctejon/badger) (this repository)
- [badger-math](https://github.com/rctejon/badger-math)
- [badger-softrender](https://github.com/rctejon/badger-softrender)
- [badger-window](https://github.com/rctejon/badger-window)
- [badger-ecs](https://github.com/rctejon/badger-ecs)
- [badger-core](https://github.com/rctejon/badger-core)
- [badger-assets](https://github.com/rctejon/badger-assets)
- [badger-gpu](https://github.com/rctejon/badger-gpu)
- [badger-physics](https://github.com/rctejon/badger-physics)
- [badger-audio](https://github.com/rctejon/badger-audio)
- [badger-net](https://github.com/rctejon/badger-net)
- [badger-playground](https://github.com/rctejon/badger-playground)

## Status

Phase 1: a fixed-point maths library, a software rasterizer and a turning cube, written in Rattle with their proofs, and a
native window for macOS. `g1/check-g1.sh` checks the commits pinned in `g1/g1.lock`; `g1/live.sh` runs the cube in the window.

Phase 2: the world model (`badger-ecs`), the tick with its state hash (`badger-core`), and a swarm of 100,000 moving dots in
`badger-playground`. `g2/check-g2.sh` checks the commits pinned in `g2/g2.lock` from clean clones, `g2/live.sh` shows the swarm in
the window, and the speed is measured on GitHub's x86-64 machine (`bench` branch of `badger-playground`).

Whether a phase is accepted is decided by hand, after those checks.
