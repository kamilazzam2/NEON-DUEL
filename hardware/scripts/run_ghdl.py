"""Run original self-checking testbenches. Requires GHDL on PATH; no board needed."""
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
MODULES = "duel_pkg move_logic btn_conditioner speed_timer arena_ram ai_bot duel_controller rgb_status neon_duel".split()
TESTS = "tb_move_logic tb_ai_bot tb_neon_duel".split()

def main():
    executable = shutil.which("ghdl")
    if not executable:
        raise SystemExit("GHDL not found. Install GHDL or use Vivado hardware/scripts/run_sim.tcl.")
    with tempfile.TemporaryDirectory(prefix="neon-ghdl-") as work:
        def invoke(*args):
            p = subprocess.run([executable, *map(str, args)], cwd=work, capture_output=True, text=True, timeout=90)
            output = p.stdout + p.stderr
            if p.returncode:
                raise SystemExit(output)
            return output
        for name in MODULES:
            invoke("-a", "--std=93", ROOT / "hardware/src" / (name + ".vhd"))
        for test in TESTS:
            invoke("-a", "--std=93", ROOT / "hardware/sim" / (test + ".vhd"))
            invoke("-e", "--std=93", test)
            out = invoke("-r", "--std=93", test, "--assert-level=error", "--stop-time=2ms")
            if test + " selesai. Total error = 0" not in out:
                raise SystemExit("Missing PASS completion marker (possible timeout):\n" + out)
            print(out.strip())
        print("All three baseline testbenches passed.")

if __name__ == "__main__":
    main()
