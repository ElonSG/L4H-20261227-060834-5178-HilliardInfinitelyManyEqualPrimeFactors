# Equal largest factors at consecutive shifted primes

Let $p_n$ be the $n$th prime, with $p_1=2$, and let $G_n$ be the largest prime factor of $p_n-1$ for $n\ge 2$. Cino Hilliard asked whether $G_n=G_{n+1}$ for finitely many indices. Koirala, Tweneboah, Fox and Fiorini asked the equivalent infinitude question. It remains open. [A105403, revision 35](https://oeis.org/A105403/internal?rev=35) · [A260360, revision 27](https://oeis.org/A260360/internal?rev=27) · [Frozen Lean target](../../lean/targets/proposition/Target.lean)

## Factor two

Wang Huan's written proof shows that the only pair with common largest factor two is $(3,5)$. If the shifted prime has largest factor two, it is a positive power of two. Primality then forces the exponent to be a power of two, so the prime is a Fermat number. For each Fermat number $F_i\ge5$, the next Fermat number is $(F_i-1)^2+1>2F_i$. Bertrand's postulate gives a prime strictly between $F_i$ and any later Fermat number. The first two Fermat numbers are the consecutive primes $3$ and $5$, and their shifts both have largest factor two. [Wang Huan's written argument](https://github.com/wanghuan-520/L4H-20261227-060834-5178-HilliardInfinitelyManyEqualPrimeFactors/blob/074431e287107668fd3fee18f29e790a75fe0fe9/research/hilliard-sparsity/README.md#L33-L42)

`HilliardFactorTwo.factor_two_iff_index_two` formalizes both directions for the target's exact one-based definition. Lean 4.35.0 compiled the target and this theorem with `--trust=0 -DwarningAsError=true`. Kernel replay passed. The theorem uses `propext`, `Classical.choice` and `Quot.sound`. [Lean source](FactorTwo.lean) · [Replay output](factor-two-replay.log)

## Exhaustive search within the cutoff

For both prime endpoints at most $10^{18}$ and a common largest factor at most 29, there are exactly four pairs. The independently rerun program checked 28,678,786 even smooth shifts and found 3,329,787 prime endpoints across ten factor classes. All four pairs were already known. The previously certified pairs with common factors 79 and 199 lie outside this search. [Earlier six-pair Lean certificate](https://github.com/thesky1231/math-research-notes/blob/e1b9d7ec0b6b826e9e9c913888a846dfdf43790e/prime-factor-indices/SmoothPrimeIndices.lean#L272-L297) · [Search output](smooth-29.log)

| Smaller prime | Larger prime | Common largest factor |
| ---: | ---: | ---: |
| 3 | 5 | 2 |
| 113 | 127 | 7 |
| 241 | 251 | 5 |
| 1327 | 1361 | 17 |

Every qualifying endpoint is odd and at least three, so its shift is even. The program enumerates the unique exponent vector of each even integer at most $10^{18}-1$ whose prime factors lie in $\{2,3,5,7,11,13,17,19,23,29\}$. It adds one, tests for primality, groups the surviving endpoints by largest shifted factor and sorts each group by prime value. Any qualifying pair must be adjacent within its factor group. For each adjacent pair the program tests intervening odd integers for primality, stopping when it finds a prime. This certifies that the four surviving pairs are consecutive among all primes. The search is verified by program replay.

Primality uses the strong probable-prime test to the first twelve prime bases with exact wide-integer modular multiplication. Sorenson and Webster's Theorem 1.1 puts the first composite passing all twelve tests above $2^{64}$, hence above every tested number. The executable also checks the primality results through 10,000 by trial division and compares the resulting pair list to a direct scan with trial factorization. [Sorenson and Webster, Theorem 1.1](https://arxiv.org/pdf/1509.00864v1#page=2) · [Rust source](smooth_replay.rs)

## Reproduce the checks

Start in the root of this checkout. The finite search uses a Rust compiler with edition 2021. It was rerun with Rust 1.95.0 and matched the recorded output byte for byte.

```sh
rust_build=$(mktemp -d)
rustc --edition=2021 -O research/hilliard-factor-two-smooth/smooth_replay.rs -o "$rust_build/smooth_replay"
"$rust_build/smooth_replay" 1000000000000000000 > "$rust_build/smooth-29.log"
cmp "$rust_build/smooth-29.log" research/hilliard-factor-two-smooth/smooth-29.log
```

For Lean, use the checkout's `lean/environment` with its pinned Mathlib dependency available. The frozen target is at baseline `ff10118467358c99c165c163ebfbf736f45b9159` with SHA-256 `affae14df28f48c0117f64f8f27a53fe19174a81d35fd18948c3aa681ed9e9a6`. The lock selects Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`.

```sh
lean_build=$(mktemp -d)
cp lean/targets/proposition/Target.lean "$lean_build/Target.lean"
cp research/hilliard-factor-two-smooth/FactorTwo.lean "$lean_build/FactorTwo.lean"
(
  cd lean/environment
  lake env sh -c '
    set -e
    cd "$1"
    export LEAN_PATH="$PWD:$LEAN_PATH"
    lean --version
    lean --trust=0 -DwarningAsError=true -o Target.olean Target.lean
    lean --trust=0 -DwarningAsError=true -o FactorTwo.olean FactorTwo.lean
    leanchecker -v FactorTwo
  ' hilliard-replay "$lean_build"
)
```

The original contributions in this checkpoint are available under CC BY 4.0. Credit ElonSG for the Lean formalization and finite search. The credited source material and dependencies retain their own terms. [License](https://creativecommons.org/licenses/by/4.0/) · [Contributor](https://github.com/ElonSG)
