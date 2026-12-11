"""Run the CI cocotb tests locally with the project's portable Icarus tools."""
import ctypes
import os
from pathlib import Path
from cocotb_tools.runner import get_runner

root = Path(__file__).resolve().parent.parent
if os.name == "nt":
    ctypes.windll.kernel32.SetErrorMode(0x8003)
portable = root / ".tools" / "ucrt64" / "bin"
if portable.exists():
    os.environ["PATH"] = str(portable) + os.pathsep + os.environ["PATH"]
runner = get_runner("icarus")
runner.build(
    sources=[root / "src/project.v", root / "src/alien_scene.v", root / "src/hvsync_generator.v", root / "test/tb.v"],
    hdl_toplevel="tb", build_dir=root / "build/cocotb", always=True,
    timescale=("1ns", "1ps"),
)
runner.test(hdl_toplevel="tb", test_module="test", test_dir=root / "test")
