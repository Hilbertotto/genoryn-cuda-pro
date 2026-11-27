# Genoryn CUDA Pro

Unofficial community modification of [Genoryn](https://github.com/genoryn/genoryn), based on krypton-miner v1.0.57.

**Developer fee: 1% of mining time**, targeting 36 seconds per hour. Exact long-term timing has not yet been validated.

## Features
- Parallel CUDA batch execution across multiple GPUs.
- Per-GPU effective hashrate counters and UUID-based PCI bus mapping.
- HiveOS custom miner configuration and statistics scripts.
- Local SHA-256 binary integrity check (not an upstream signature).

## Test results
On one HiveOS rig with 13 NVIDIA RTX A2000 6 GB GPUs and driver 580.178.04, observed aggregate hashrate was approximately 200–210 MH/s. Actual performance varies. Equal batch sizes result in similar effective per-GPU rates; these are not independent peak kernel benchmarks.

## HiveOS setup (preview)
Once a release asset is published, select Custom miner in a Flight Sheet, use miner name `genoryn-cuda-pro`, enter the release archive URL, use `%WAL%` as the wallet template, and set the node URL to `https://genoryn.io`. Leave extra arguments empty for default CUDA operation. Never enter a seed phrase or private key.

Requires NVIDIA CUDA-compatible drivers, Python 3, jq, nvidia-smi and standard Linux shell utilities. Full Flight Sheet/dashboard integration remains to be tested.

## Release status
Pre-release testing. The modified Rust source, upstream attribution and license review must be completed before public distribution. Known limitations include lockstep GPU scheduling, possible duplicate backend arguments if supplied manually, and unverified long-term developer fee timing.

## License
The test archive includes upstream MIT and Apache-2.0 license files. Original upstream authors retain their rights. This is not an official Genoryn release.
