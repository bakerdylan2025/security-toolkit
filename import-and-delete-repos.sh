#!/usr/bin/env bash
# import-and-delete-repos.sh
# Purpose: Consolidate all repos in a GitHub account (except the destination) into
#          bakerdylan2025/bugbounty-toolkit as subdirectories (no history),
#          create/push branch 'bugbounty-toolkit', optionally delete sources.
# IMPORTANT: This script runs locally. It will NOT perform deletions unless you
#            set DELETE_SOURCES=1 and confirm interactively. Dry-run mode is on by default.
# Prereqs:
#  - gh (GitHub CLI) logged in and authorized (gh auth status)
#  - git
#  - rsync
#  - jq
# Usage:
#  1) Inspect this script.
#  2) Make executable: chmod +x import-and-delete-repos.sh
#  3) Run: ./import-and-delete-repos.sh
#  4) Review printed dry-run actions. To perform true run, set DRY_RUN=0 below.
#  5) To allow deletions, set DELETE_SOURCES=1 and follow prompts.

set -euo pipefail

# Configuration (defaults you confirmed)
GITHUB_USER="bakerdylan2025"
DEST_REPO="${GITHUB_USER}/bugbounty-toolkit"
TMP_ROOT="$(pwd)/tmp-import-$(date +%s)"
MONOREPO_DIR="${TMP_ROOT}/monorepo"
IMPORT_BRANCH="bugbounty-toolkit"

# Safety flags (change deliberately)
DRY_RUN=1           # 1 = print what will be done and do not push or delete; set to 0 to perform actions
DELETE_SOURCES=0    # 0 = do not delete source repos. To allow deletion, set to 1 and confirm when prompted.
FORCE_OVERWRITE=0   # 0 = abort if subdirectory exists in monorepo; 1 = overwrite contents

# Helper: print and run
run() {
    echo "+ $*"
    if [ "$DRY_RUN" -eq 0 ]; then
        eval "$@"
    fi
}

echo "Starting dry-run: DRY_RUN=${DRY_RUN}, DELETE_SOURCES=${DELETE_SOURCES}"
echo "Temporary work directory: ${TMP_ROOT}"
mkdir -p "$TMP_ROOT"

# Check prerequisites
command -v gh >/dev/null 2>&1 || { echo "gh (GitHub CLI) is required. Install and run 'gh auth login'."; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git is required."; exit 1; }
command -v rsync >/dev/null 2>&1 || { echo "rsync is required."; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "jq is required."; exit 1; }

# Verify gh auth
if ! gh auth status >/dev/null 2>&1; then
    echo "gh is not authenticated. Run: gh auth login"
    exit 1
fi

# Collect source repositories for the user (exclude the destination repo)
echo "Gathering list of repositories for ${GITHUB_USER} (excluding ${DEST_REPO})..."
repos_json="$(gh repo list "${GITHUB_USER}" --limit 1000 --json name,sshUrl,cloneUrl --jq '.')"

# gh repo list may return lines; use gh api if parsing trouble
if [ -z "$repos_json" ]; then
    repos_json="$(gh api --paginate "users/${GITHUB_USER}/repos" -q '.[] | {name: .name, sshUrl: .ssh_url, cloneUrl: .clone_url}' | jq -s '.')"
fi

# Build list of repo clone urls (exclude destination)
mapfile -t repo_items < <(echo "$repos_json" | jq -c '.[]')
SOURCE_REPOS=()
for item in "${repo_items[@]}"; do
    name="$(echo "$item" | jq -r '.name')"
    cloneUrl="$(echo "$item" | jq -r '.cloneUrl // .sshUrl')"
    if [ "${GITHUB_USER}/${name}" = "${DEST_REPO}" ]; then
        continue
    fi
    SOURCE_REPOS+=("$name|$cloneUrl")
done

if [ "${#SOURCE_REPOS[@]}" -eq 0 ]; then
    echo "No source repositories found to import. Exiting."
    exit 0
fi

echo "Found ${#SOURCE_REPOS[@]} repositories to import:"
for r in "${SOURCE_REPOS[@]}"; do
    echo "  - ${r%%|*}"
done

# Prepare destination repo: clone or create
echo ""
echo "Preparing destination repository ${DEST_REPO}..."
if gh repo view "${DEST_REPO}" >/dev/null 2>&1; then
    echo "Destination repo exists; cloning..."
    run mkdir -p "${MONOREPO_DIR}"
    run gh repo clone "${DEST_REPO}" "${MONOREPO_DIR}"
else
    echo "Destination repo does not exist; creating and cloning (public)."
    run gh repo create "${DEST_REPO}" --public --confirm
    run gh repo clone "${DEST_REPO}" "${MONOREPO_DIR}"
fi

# Work in monorepo
if [ -d "${MONOREPO_DIR}" ]; then
    cd "${MONOREPO_DIR}"
else
    echo "Monorepo directory ${MONOREPO_DIR} not found (dry-run may have prevented clone). Exiting."
    exit 1
fi

# Create or reset import branch
if git rev-parse --verify "${IMPORT_BRANCH}" >/dev/null 2>&1; then
    echo "Branch ${IMPORT_BRANCH} exists locally. Checking it out."
    run git checkout "${IMPORT_BRANCH}"
else
    echo "Creating branch ${IMPORT_BRANCH} from current HEAD."
    run git checkout -b "${IMPORT_BRANCH}"
fi

# Import each repo (shallow clone, copy files, commit)
echo ""
for item in "${SOURCE_REPOS[@]}"; do
    repo_name="${item%%|*}"
    clone_url="${item##*|}"
    echo "-----"
    echo "Importing ${repo_name} from ${clone_url}"
    repo_clone_dir="${TMP_ROOT}/${repo_name}"

    # Clone shallow (depth 1)
    echo "Cloning source repo (shallow)..."
    run git clone --depth 1 "${clone_url}" "${repo_clone_dir}"

    # Ensure subdirectory does not already exist (unless FORCE_OVERWRITE)
    target_subdir="${MONOREPO_DIR}/${repo_name}"
    if [ -d "${target_subdir}" ] && [ "${FORCE_OVERWRITE}" -eq 0 ]; then
        echo "ERROR: target subdirectory ${target_subdir} already exists. Aborting import for ${repo_name}."
        echo "Set FORCE_OVERWRITE=1 to overwrite."
        exit 1
    fi

    # Copy files excluding .git
    echo "Copying files into monorepo subdirectory ${repo_name}/ ..."
    run mkdir -p "${target_subdir}"

    # Use rsync to preserve permissions, ignore .git
    run rsync -a --delete --exclude='.git' "${repo_clone_dir}/" "${target_subdir}/"

    # Stage and commit
    cd "${MONOREPO_DIR}"
    run git add "${repo_name}"
    commit_message="Import ${repo_name} (no history) into ${DEST_REPO}/${repo_name}"
    run git commit -m "${commit_message}" || echo "(commit may have no changes to commit)"

    # Cleanup clone
    run rm -rf "${repo_clone_dir}"
    echo "Imported ${repo_name}."
done

# Push the import branch to remote
echo ""
echo "Pushing branch ${IMPORT_BRANCH} to origin..."
run git push origin "${IMPORT_BRANCH}" -u

# Set default branch on GitHub to IMPORT_BRANCH
echo "Setting default branch on GitHub to ${IMPORT_BRANCH}..."
run gh repo edit "${DEST_REPO}" --default-branch "${IMPORT_BRANCH}"

# Optionally delete remote master branch
echo "Remote 'master' branch removal is optional. You can delete it manually or enable below."
if [ "$DRY_RUN" -eq 0 ]; then
    read -r -p "Do you want to delete remote 'master' branch on ${DEST_REPO}? [y/N] " delete_master_ans || true
    if [[ "${delete_master_ans}" =~ ^[Yy]$ ]]; then
        run git push origin --delete master || echo "Failed to delete remote master or it did not exist."
    fi
fi

# Optional deletion of source repositories (destructive) - requires explicit confirmation
if [ "${DELETE_SOURCES}" -eq 1 ]; then
    echo ""
    echo "You enabled DELETE_SOURCES=1. THIS WILL DELETE SOURCE REPOSITORIES. Confirm per-repo to proceed."
    for item in "${SOURCE_REPOS[@]}"; do
        repo_name="${item%%|*}"
        repo_full="${GITHUB_USER}/${repo_name}"
        if [ "$DRY_RUN" -eq 1 ]; then
            echo "(dry-run) would delete repo: ${repo_full}"
        else
            read -r -p "Delete ${repo_full}? (type 'DELETE' to confirm) " ans || true
            if [ "${ans}" = "DELETE" ]; then
                echo "Deleting ${repo_full}..."
                gh repo delete "${repo_full}" --yes || echo "Failed to delete ${repo_full}"
            else
                echo "Skipped deletion of ${repo_full}."
            fi
        fi
    done
else
    echo ""
    echo "Source repositories were NOT scheduled for deletion (DELETE_SOURCES=0)."
    echo "To enable deletions, set DELETE_SOURCES=1 and re-run the script (you will be asked to confirm per-repo)."
fi

echo ""
echo "Cleanup: removing temporary working directory ${TMP_ROOT} (dry-run does not remove)."
if [ "$DRY_RUN" -eq 0 ]; then
    rm -rf "${TMP_ROOT}"
else
    echo "(dry-run) ${TMP_ROOT} left in place for inspection."
fi

echo "Done. Summary:"
echo "  - Destination repo: ${DEST_REPO}"
echo "  - Import branch: ${IMPORT_BRANCH} (pushed if DRY_RUN=0)"
echo "  - Source repos processed: ${#SOURCE_REPOS[@]}"
echo "Review the monorepo branch locally, test CI, then if satisfied you may enable deletion and/or remove remote master branch."
