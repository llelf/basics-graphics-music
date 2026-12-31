"""Run with python3 -B scripts/tests/test_lcd_800_480.py. Requires Icarus Verilog."""

from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


REPO = Path(__file__).resolve().parents[2]


@unittest.skipUnless(shutil.which("iverilog") and shutil.which("vvp"), "requires Icarus Verilog")
class LcdTests(unittest.TestCase):
    def test_active_window_and_rollover(self):
        with tempfile.TemporaryDirectory() as tmp:
            image = Path(tmp) / "lcd.vvp"
            subprocess.run(["iverilog", "-g2012", "-s", "lcd_800_480_tb", "-o", image,
                            "peripherals/lcd_800_480.sv", "scripts/tests/fixtures/lcd_800_480_tb.sv"],
                           cwd=REPO, check=True)
            subprocess.run(["vvp", image], check=True, timeout=60)


if __name__ == "__main__":
    unittest.main()
