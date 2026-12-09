# Qwen4-35B-A3B-BE on one DGX Spark, several users (Hibana)

> **Taking over this project?** See [HANDOFF.md](HANDOFF.md) ("Handoff for Aaron's agent").


Serve our uncensored Qwen4-35B-A3B-BE to **several users at once on one DGX Spark**, using
[Hibana](https://github.com/sharar-project/hibana) with our BE-matched DFlash2 drafter
([BlackwellBoy/Qwen4-35B-A3B-BE-DFlash2](https://huggingface.co/BlackwellBoy/Qwen4-35B-A3B-BE-DFlash2)).
Weights: [BlackwellBoy/Qwen4-35B-A3B-BE-NVFP4](https://huggingface.co/BlackwellBoy/Qwen4-35B-A3B-BE-NVFP4).

For **one user**, use the Basalt build instead: [qwen4-be-spark](https://github.com/Blackwellboy/qwen4-be-spark)
(about 179 tok/s, versus about 130 here).

## Speed, tok/s per user

One DGX Spark, fresh unique prompts, greedy, thinking off, 400-token answers, 3 rounds. Median user / slowest user.

| Users at once | This recipe (Hibana `fast`, batch 8) | Basalt Spark build | Total tok/s, this recipe |
|---|---|---|---|
| 1 | **135** | **179** | 105-139 |
| 4 | **70** / 40 | 43 / 37 | 150-192 |
| 6 | **68** / 33 | 32 / 30 | 192-262 |
| 8 | **60** / 33 | 27 / 25 | 256-264 |

By kind of answer at 4 users (slowest / median): code 55 / 78, structured (JSON, tables) 70 / 78, prose 40 / 50.
Prose is always the slowest, because the drafter guesses it less well.

The table above was measured with RadixArk's stock drafter. Our matched drafter, now the default, measured faster for one
user (Hibana `fast`, greedy, 3 rounds): code 148 vs 129 tok/s, prose 74 vs 71. With vLLM on two Sparks it gave +10% total
at 4 users and +5% at 16. `DRAFT=RadixArk/Qwen4-35B-A3B-Dflash2 ./setup.sh` switches back to the stock drafter.

More than 8 users: `./serve.sh throughput` (up to 128). We measured 513-539 tok/s total at 16 users and
1,515-1,552 at 128 with our weights.

## Setup

Needs a DGX Spark with ~50 GB free on a **local** disk. Weights read from a network disk ran about 6x slower in our test.

```sh
git clone https://github.com/Blackwellboy/qwen4-be-spark-multi && cd qwen4-be-spark-multi
./setup.sh             # Hibana at the tested commit + weights (~47 GB) + DFlash2; about 15 min plus download
./serve.sh             # OpenAI API at http://127.0.0.1:30008/v1
```

### Weights

`setup.sh` downloads these for you. To download them yourself first, or on another machine:

| What | Hugging Face | Size |
|---|---|---|
| Our model, NVFP4 | [BlackwellBoy/Qwen4-35B-A3B-BE-NVFP4](https://huggingface.co/BlackwellBoy/Qwen4-35B-A3B-BE-NVFP4) | ~47 GB |
| DFlash2 drafter | [BlackwellBoy/Qwen4-35B-A3B-BE-DFlash2](https://huggingface.co/BlackwellBoy/Qwen4-35B-A3B-BE-DFlash2) | ~0.8 GB |

```sh
hf download BlackwellBoy/Qwen4-35B-A3B-BE-NVFP4 --local-dir /data/models/Qwen4-35B-A3B-BE-NVFP4
hf download BlackwellBoy/Qwen4-35B-A3B-BE-DFlash2 --local-dir /data/models/Qwen4-35B-A3B-BE-DFlash2
./setup.sh /data/models   # finds both folders, skips the download and links them in
```

Keep the folder names as shown. Any local folder works in place of `/data/models`.

Options: `./serve.sh [fast|throughput|exact] [port] [extra hibana args]`. Set `HOST=0.0.0.0` to serve the network.
First start takes about 3 minutes (kernel compile and graph capture), later starts about 2.

**Model name:** Hibana reports the model as `RadixArk/Qwen4-35B-A3B-NVFP4` (its built-in name for this checkpoint
slot). It is serving our weights; use that name in API requests.

## How it works

Hibana has a built-in Qwen4 target that expects RadixArk's NVFP4 checkpoint in its Hugging Face cache. `setup.sh`
downloads our NVFP4 weights (same format and tensor names) and links them into that cache slot, so Hibana loads ours.
The drafter goes into RadixArk's drafter slot the same way. Nothing in Hibana is patched.

**Disk writes:** Hibana keeps conversation prefixes in GPU memory and, by default, also writes prefixes of 4,096+ tokens
to an SSD tier (capped, never into the drive's last 10%). On a small or worn NVMe, `HIBANA_SSD=0 ./serve.sh` turns that off.

## Tested versions

Hibana `5cbdb0b` (Apache-2.0), torch 2.13.0+cu130 and FlashInfer 0.6.17 from its `uv.lock`. Weights
`BlackwellBoy/Qwen4-35B-A3B-BE-NVFP4`, drafter `RadixArk/Qwen4-35B-A3B-Dflash2` (speed table) and
`BlackwellBoy/Qwen4-35B-A3B-BE-DFlash2` (drafter comparison). Measured 7-8 Dec 2026.

## Credits

[Hibana](https://github.com/sharar-project/hibana) by the sharar-project authors · [RadixArk](https://huggingface.co/RadixArk/Qwen4-35B-A3B-Dflash2)
for DFlash2 (our drafter is fine-tuned from theirs) · [Blackfrost-AI](https://huggingface.co/Blackfrost-AI/Cyber-Frost-35B-DFlash2) for the matched-drafter recipe · [Qwen](https://huggingface.co/Qwen) for the model · [p-e-w](https://github.com/p-e-w/heretic) for Heretic.
