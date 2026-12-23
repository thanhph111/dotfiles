"""Mark one folder as trusted in Claude Code's own state file.

This is the vendor's way to trust a folder without the prompt:
https://code.claude.com/docs/en/permissions. The path must be the root of the Git
repository, or the folder itself outside a repository.
"""

import json
import os
import sys
import tempfile
from pathlib import Path

folder = sys.argv[1]
state_file = Path.home() / ".claude.json"

# The file does not exist until Claude first runs.
state = json.loads(state_file.read_text()) if state_file.exists() else {}
project = state.setdefault("projects", {}).setdefault(folder, {})

if project.get("hasTrustDialogAccepted") is not True:
    project["hasTrustDialogAccepted"] = True
    # Claude may read the file at any moment, so it must never see half of it.
    # mkstemp creates the new file with mode 0600.
    descriptor, temporary = tempfile.mkstemp(dir=state_file.parent, prefix=".claude.json.")
    with os.fdopen(descriptor, "w") as file:
        json.dump(state, file, indent=2)
    os.replace(temporary, state_file)
