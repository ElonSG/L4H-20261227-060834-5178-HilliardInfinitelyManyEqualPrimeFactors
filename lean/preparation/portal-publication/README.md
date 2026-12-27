# Lean4Human publication

**Status: preparing**

The portal freezes the statement below and registers the exact [Lean target](../../targets/proposition/Target.lean). The [Mathesis worksheet](../../PROPOSITION.md) describes source review and admission.

## Title

    Do consecutive primes minus one share their largest prime factor infinitely often?

## Original statement

    Are there infinitely many indices $n\ge2$ with $D_n=0$? Equivalently, for every integer $N\ge0$, is there an integer $n\ge2$ with $n>N$ and $G_n=G_{n+1}$?

## Source or original work

    Cino Hilliard asked the finiteness question in 2005. In 2015 Pratik Koirala, Otis Tweneboah, Nathan Fox and Eugene Fiorini asked about infinitely many zeros. TerryFYL refuted Jon E. Schoenfield’s four-index conjecture. The contributor thesky1231 established at least six distinct indices. The proof by chelindos-eng uses the same factor as the earlier refutation.

## Definitions and assumptions

    Let $p_n$ denote the $n$th prime, with $p_1=2$. For each integer $n\ge2$, let $G_n$ be the largest prime factor of $p_n-1$ and set
    $$D_n=|G_n-G_{n+1}|.$$
    The primes used are consecutive. The subscript $n$ is the index of the smaller prime.
