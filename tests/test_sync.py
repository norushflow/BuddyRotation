"""Regression test for the shared Forever style, also when the sibling repo is absent."""
import importlib.util
import sys
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("buddy_sync", Path(__file__).resolve().parents[1] / "tools/sync.py")
sync = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sync)

factory = r'''local _, Project = ...
function Project.CreateForeverStyle(addonName, component)
    return {font = "Interface\\AddOns\\NoRushFlow\\Shared\\Media\\Inter-SemiBold.ttf"}
end
Project.Register("Forever", "NRF", function(addonName, ns)
    ns.Style = Project.CreateForeverStyle(addonName, "Buddy")
end)
'''


def expect_error(message, *args):
    with patch.object(sys, "argv", ["sync.py", *args]):
        try:
            sync.main()
        except SystemExit as error:
            assert message in str(error), error
        else:
            raise AssertionError("sync unexpectedly succeeded")


with tempfile.TemporaryDirectory() as tmp, patch("builtins.print"):
    sync.ROOT = Path(tmp) / "BuddyRotation"
    sync.SOURCE = Path(tmp) / "NoRushFlow"
    sync.ROOT.mkdir()
    sync.SOURCE.mkdir()
    (sync.ROOT / "BuddyRotation.toc").write_text("Locales\\Inline.lua\n")
    expect_error("source locales differ from BuddyRotation.toc: Locales/Inline.lua", "--check")
    folder = sync.SOURCE / "Shared/Locales"
    folder.mkdir(parents=True)
    (folder / "Inline.lua").write_text("local _, Project = ...\n")
    sync.FILES = {"First.lua": ("First.lua", str), "StyleForever.lua": ("Style.lua", sync.style("Forever"))}
    first = sync.ROOT / "First.lua"
    style = sync.SOURCE / "Style.lua"
    first.write_text("before")
    (sync.SOURCE / "First.lua").write_text("after")
    style.write_text(factory.replace('"Buddy"', '"Other"'))
    expect_error("Style.lua: sync: unexpected Forever style")
    assert first.read_text() == "before", "a late error partially rewrote the addon"
    style.write_text(factory)
    expect_error("First.lua, StyleForever.lua", "--check")
    assert {p.name for p in sync.ROOT.iterdir()} == {"First.lua", "BuddyRotation.toc"}
    assert first.read_text() == "before"
    sync.main()
    result = (sync.ROOT / "StyleForever.lua").read_text()
    assert 'if ns.client ~= "Forever" then return end' in result and "Project.Register" not in result
    assert r"BuddyRotation\\Media\\Inter-SemiBold.ttf" in result
    assert 'ns.Style = Project.CreateForeverStyle(addonName, "Buddy")' in result
    with patch.object(sys, "argv", ["sync.py", "--check"]):
        sync.main()
    with patch.object(Path, "write_text", side_effect=AssertionError("unchanged file rewritten")):
        sync.main()

print("sync regression ok")
