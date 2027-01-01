use std::env;

const SUPPORT: [u64; 10] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29];

fn multiply_mod(a: u64, b: u64, modulus: u64) -> u64 {
    (u128::from(a) * u128::from(b) % u128::from(modulus)) as u64
}

fn power_mod(mut base: u64, mut exponent: u64, modulus: u64) -> u64 {
    let mut result = 1;
    while exponent > 0 {
        if exponent & 1 == 1 {
            result = multiply_mod(result, base, modulus);
        }
        base = multiply_mod(base, base, modulus);
        exponent /= 2;
    }
    result
}

// Sorenson–Webster's threshold for the first twelve prime bases exceeds 2^64.
fn is_prime(n: u64) -> bool {
    const BASES: [u64; 12] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37];
    if n < 2 {
        return false;
    }
    for base in BASES {
        if n % base == 0 {
            return n == base;
        }
    }
    let trailing = (n - 1).trailing_zeros();
    let odd = (n - 1) >> trailing;
    BASES.into_iter().all(|base| {
        let mut residue = power_mod(base, odd, n);
        if residue == 1 || residue == n - 1 {
            return true;
        }
        for _ in 1..trailing {
            residue = multiply_mod(residue, residue, n);
            if residue == n - 1 {
                return true;
            }
        }
        false
    })
}

fn list_smooth(index: usize, limit: u64, product: u64, support: &[u64],
    largest: usize, by_factor: &mut [Vec<u64>], counts: &mut [u64]) {
    if index == support.len() {
        let endpoint = product + 1;
        counts[largest] += 1;
        if is_prime(endpoint) {
            by_factor[largest].push(endpoint);
        }
        return;
    }
    let prime = support[index];
    let mut next = product;
    let mut largest_used = largest;
    loop {
        list_smooth(index + 1, limit, next, support, largest_used, by_factor, counts);
        if next > limit / prime {
            break;
        }
        next *= prime;
        largest_used = index;
    }
}

fn same_factor_pairs(limit: u64, print: bool) -> Vec<(u64, u64, u64)> {
    let mut by_factor = vec![Vec::new(); SUPPORT.len()];
    let mut counts = [0; SUPPORT.len()];
    // The shifted value must be even because every endpoint is at least three.
    list_smooth(0, limit - 1, 2, &SUPPORT, 0, &mut by_factor, &mut counts);
    let mut pairs = Vec::new();
    for (index, candidates) in by_factor.iter_mut().enumerate() {
        let factor = SUPPORT[index];
        candidates.sort_unstable();
        assert!(candidates.windows(2).all(|pair| pair[0] < pair[1]));
        let before = pairs.len();
        for pair in candidates.windows(2) {
            let left = pair[0];
            let right = pair[1];
            if (left + 2..right).step_by(2).all(|interior| !is_prime(interior)) {
                pairs.push((left, right, factor));
            }
        }
        if print {
            println!("factor={factor} smooth={} prime_endpoints={} pairs={}",
                counts[index], candidates.len(), pairs.len() - before);
        }
    }
    pairs.sort_unstable();
    pairs
}

fn trial_is_prime(n: u64) -> bool {
    n >= 2 && (2..).take_while(|factor| factor <= &(n / factor))
        .all(|factor| n % factor != 0)
}

fn trial_largest_factor(mut n: u64) -> u64 {
    let mut largest = 1;
    let mut divisor = 2;
    while divisor <= n / divisor {
        while n % divisor == 0 {
            largest = divisor;
            n /= divisor;
        }
        divisor += 1;
    }
    largest.max(n)
}

fn main() {
    let limit = env::args().nth(1).map(|arg| arg.parse().unwrap()).unwrap_or(1_000_000_000_000_000_000);
    assert!((3..=1_000_000_000_000_000_000).contains(&limit));
    let small_limit = 10_000;
    let direct: Vec<u64> = (3..=small_limit).filter(|&n| trial_is_prime(n)).collect();
    assert!((1..=small_limit).all(|n| trial_is_prime(n) == is_prime(n)));
    let expected: Vec<_> = direct.windows(2).filter_map(|pair| {
        let largest = trial_largest_factor(pair[0] - 1);
        (largest <= SUPPORT[SUPPORT.len() - 1] && largest == trial_largest_factor(pair[1] - 1))
            .then_some((pair[0], pair[1], largest))
    }).collect();
    assert_eq!(same_factor_pairs(small_limit, false), expected);
    let hits = same_factor_pairs(limit, true);
    println!("Both prime endpoints at most {limit}.");
    for (left, right, largest) in hits {
        println!("{left} {right} {largest}");
    }
}
