from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
from pathlib import Path
import tempfile
import unittest

from comparar import load_rows, main, summaries

SAMPLE = Path(__file__).with_name("ejemplo_sintetico.csv")


class CompareTests(unittest.TestCase):
    def test_cohorts_separate(self):
        out = list(summaries(load_rows(SAMPLE)))
        self.assertEqual(len(out), 3)
        self.assertEqual([(r[0][0], r[1], r[2], r[-1]) for r in out],
                         [("tiktok", 1, 0, False), ("tiktok", 0, 1, False),
                          ("youtube", 5, 0, True)])
        self.assertEqual(out[1][3]["A"], (0, 0, None))
        self.assertEqual(out[-1][3]["B"][:2], (142, 255))
        self.assertAlmostEqual(out[-1][4], 8.088888888888889)

    def test_cli_outputs_without_claiming_winner(self):
        output = StringIO()
        with redirect_stdout(output):
            self.assertEqual(main([str(SAMPLE)]), 0)
        self.assertIn("Inconcluso", output.getvalue())
        self.assertIn("no concluye causalidad", output.getvalue())

    def test_invalid_data_fails_closed(self):
        sample = SAMPLE.read_text()
        cases = (
            sample.replace(",24,50", ",51,50", 1),
            sample.replace("classified_shorts_feed_outcomes", "views", 1),
            sample + sample.splitlines()[1] + "\n",
            sample.replace(",p1,A,24,50", ",p1,A,48%,50", 1),
        )
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "bad.csv"
            for invalid in cases:
                with self.subTest(invalid=invalid[:160]):
                    p.write_text(invalid)
                    err = StringIO()
                    with redirect_stderr(err):
                        self.assertEqual(main([str(p)]), 2)
                    self.assertIn("Error:", err.getvalue())

    def test_different_windows_are_not_paired(self):
        sample = SAMPLE.read_text().replace("18,48,full_watch", "12,72,full_watch")
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "windows.csv"
            p.write_text(sample)
            out = list(summaries(load_rows(p)))
        self.assertEqual((out[1][0][-1], out[1][1], out[1][2]), (72, 0, 1))


if __name__ == "__main__":
    unittest.main()
