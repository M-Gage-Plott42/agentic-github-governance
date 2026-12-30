"""Examples of independent evidence for a tiny numerical change."""

import itertools
import unittest
from fractions import Fraction
from math import fsum


def weighted_mean(pairs):
    """Example domain: small nonempty samples with positive integer weights."""
    return fsum(x * w for x, w in pairs) / sum(w for _, w in pairs)


def wrong_denominator(pairs):
    """Deliberate fault: all unit-weight examples still pass."""
    return fsum(x * w for x, w in pairs) / len(pairs)


class ReviewExamples(unittest.TestCase):
    def test_mutant_survives_unit_weights_but_fails_the_anchor(self):
        for candidate in (weighted_mean, wrong_denominator):
            self.assertEqual(candidate([(2, 1), (8, 1)]), 5)
        self.assertEqual(weighted_mean([(2, 2), (8, 1)]), 4)
        self.assertNotEqual(wrong_denominator([(2, 2), (8, 1)]), 4)

    def test_scaling_all_weights_preserves_mean(self):
        for a, b in itertools.product(range(1, 5), repeat=2):
            sample = [(2, a), (8, b)]
            with self.subTest(a=a, b=b):
                observed = weighted_mean(sample)
                self.assertAlmostEqual(
                    observed, weighted_mean([(2, 3 * a), (8, 3 * b)])
                )
                # Expand frequencies instead of reusing the production numerator.
                expanded = [2] * a + [8] * b
                exact = Fraction(sum(expanded), len(expanded))
                self.assertAlmostEqual(observed, float(exact))
