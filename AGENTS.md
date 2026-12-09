# Repo Notes

- Verify changes by running `nix fmt`, then `nix flake check --all-systems`.
- If the flake check fails, determine whether the current task's changes caused it:
  - Save those changes, temporarily undo only them, and rerun the check. Preserve all pre-existing
    user changes.
  - Restore the saved changes after the comparison.
  - If the failure also occurs without the task's changes, stop and ask how to proceed.
  - Otherwise, fix the task's changes and repeat verification.
- Scripts built with `writeShellApplication` must work with its default `errexit`, `nounset`, and
  `pipefail` options. Keep its build-time shell checks enabled. Suppress individual ShellCheck
  warnings locally only, with an explanation.
