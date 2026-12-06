# CheatSheets

**github**

## New Machine — Git Setup Checklist

### 1. Install Git

Linux / Ubuntu:

None

```bash
sudo apt update
sudo apt install git openssh-client -y
```

Windows: Install Git for Windows.
Verify:

None

```bash
git --version
ssh -V
```

### 2. Configure Git identity

None

```bash
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"
```

Verify:

None

```bash
git config --global --list
```

### 3. Generate SSH key (once per machine/user environment)

None

```bash
ssh-keygen -t ed25519 -C "your-email@example.com"
```

Accept the default location and set a passphrase.

### 4. Register public key with GitHub

None

```bash
cat ~/.ssh/id_ed25519.pub
```

Copy the output and add it at:
https://github.com/settings/keys

### 5. Start SSH agent (if needed)

None

```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

### 6. Test GitHub connection

None

```bash
ssh -T git@github.com
```

### 7. Verify Git configuration

None

```bash
git config --global --list
git config --show-origin --get credential.helper
```

Machine setup complete.
_________________________________________________________________________
__

## 3. Connecting to an existing GitHub repository

This is the most common task when joining a company.
Your team says:
"Here's the GitHub repository. Start working on the application."
You receive:

None

```bash
git@github.com:COMPANY/PROJECT.git
```

### Step 1 — Choose your workspace

None

```bash
mkdir -p ~/projects
cd ~/projects
```

I recommend keeping Linux development projects inside the WSL filesystem rather than
/mnt/c.

### Step 2 — Clone the repository

None

```bash
git clone git@github.com:COMPANY/PROJECT.git
```

### Step 3 — Enter the repository

None

```bash
cd PROJECT
```

### Step 4 — Inspect before changing anything

None

```bash
git remote -v
git status
git branch -a
git log --oneline --decorate -5
```

### Step 5 — Synchronise with the remote

None

```bash
git fetch origin
```

Then inspect available branches:

None

```bash
git branch -r
```

If the team uses main and dev:

None

```bash
git switch main
git pull --ff-only origin main
```

If dev already exists remotely:

None

```bash
git switch --track origin/dev
```

If you're creating a new development branch:

None

```bash
git switch -c feature/my-new-feature
```

### Step 6 — Start working

Make changes, test, stage, inspect and commit.

None

```bash
git status
git add .
git diff --cached
git commit -m "feat: add application health endpoint"
git push -u origin feature/my-new-feature
```

## 4. Connecting a newly created, empty GitHub repository

This is your current situation with Infra-and-Automation-Project.
You created a GitHub repository without a README, licence or .gitignore.
There are two valid approaches.

### Approach A — Clone the empty remote first (recommended for our current project)

None

```bash
cd ~/projects
git clone git@github.com:HD3-run/Infra-and-Automation-Project.git
cd Infra-and-Automation-Project
```

Git will warn that the repository is empty. That's okay.
Create your initial files:

None

```bash
mkdir terraform ansible application tests
touch README.md .gitignore
```

Now create your initial commit:

None

```bash
git status
git add .
git diff --cached
git commit -m "chore: initialize project structure"
```

Publish the initial main branch:

None

```bash
git push -u origin main
```

Then create dev:

None

```bash
git switch -c dev
git push -u origin dev
```

Now both branches exist on GitHub.

### Approach B — You already have a local project

Suppose you already have an existing project on your computer and want to connect it to a
newly created empty GitHub repository.
You do not clone it again.
Inside your existing project:

None

```bash
git init -b main
```

This initializes Git and creates main.
Set the remote:

None

```bash
git remote add origin
git@github.com:HD3-run/Infra-and-Automation-Project.git
```

Check:

None

```bash
git remote -v
```

Stage and commit:

None

```bash
git add .
git commit -m "chore: initial commit"
```

Push:

None

```bash
git push -u origin main
```

Then:

None

```bash
git switch -c dev
git push -u origin dev
```

Never run git init just because you cloned a repository. Cloning already initializes Git.

## 5. The everyday Git workflow — memorise this

This is the routine you'll use constantly as an engineer.

### Daily development lifecycle

1. Check where you are

None

```bash
git status
```

2. git branch
3.

None

Get the latest remote changes
4.

```bash
git fetch origin
```

5.
Then update your working branch using the team's agreed strategy.
6. Create a feature branch

None

7.

```bash
git switch -c feature/add-monitoring
```

8.
Write and test code
Run application tests and relevant validation.
9. Review changes

None

```bash
git status
```

10. git diff
11.
Stage changes

None

12.
13.

```bash
git add .
```

Review staged changes

None

14.

```bash
git diff --cached
```

15.

None

Commit
16.

```bash
git commit -m "feat: add monitoring configuration"
```

17.

None

Push
18.

```bash
git push -u origin feature/add-monitoring
```

19.
Open Pull Request
Request review, pass CI checks, resolve comments and merge according to team
policy.

## 6. Essential Git commands — quick reference

### Git Command Reference

### Repository and remotes

None

```bash
git init -b main
git clone <repository-url>
git remote -v
git remote add origin <repository-url>
git remote set-url origin <repository-url>
git fetch origin
```

### Branches

None

```bash
git branch
git branch -a
git branch -r
git switch main
git switch -c dev
git switch -c feature/name
git branch -d feature/name
```

### Changes and commits

None

```bash
git status
git diff
git diff --cached
git add .
git add <filename>
git restore <filename>
git restore --staged <filename>
git commit -m "message"
git log --oneline --graph --decorate --all
```

### Remote synchronisation

None

```bash
git fetch origin
git pull --ff-only origin main
git push
git push -u origin <branch>
git push origin --delete <branch>
```

### Merge and integration

None

```bash
git merge <branch>
git merge --abort
git rebase <branch>
git rebase --abort
```

### Undo and recovery

None

```bash
git revert <commit-id>
git reset --soft HEAD~1
git reset --mixed HEAD~1
git reflog
```

Be careful with reset, rebase, force-push and branch deletion. Understand the effect on
shared history before using them.

### Configuration

None

```bash
git config --global --list
git config --list --show-origin
git config --global user.name "Name"
git config --global user.email "email"
git config --show-origin --get credential.helper
```

## git cherry-pick — Apply a specific commit to another branch

Normally, when you merge branches, you bring in a branch's changes. With cherry-pick, you
select one specific commit and apply its changes to your current branch.
Think of it as selecting one particular change instead of merging an entire branch.

### Example

Imagine you have two branches:

```bash
main branch
A
B
C
dev branch
A
B
D
E
```

D and E are commits that exist on dev, not main.
Suppose commit D fixes a critical security issue, and you want that fix in main, but you don't
want to merge all of dev.
You can cherry-pick D.

### Step-by-step

1. Find the commit hash

None

```bash
git log --oneline
```

Example:

None

```bash
e5f6a7b Add inventory feature
a1b2c3d Fix security vulnerability
```

2. Switch to the branch receiving the commit

None

```bash
git switch main
```

3. Cherry-pick the required commit

None

```bash
git cherry-pick a1b2c3d
```

Git applies the changes from that commit to main and creates a new commit there.
4. Push the changes

None

```bash
git push origin main
```

### Cherry-pick vs merge vs rebase

**Command**

```bash
git merge dev
```

**What it does**

Brings the changes from dev into your current
branch

```bash
git rebase main
```

Replays your current branch's commits on top of
main

```bash
git cherry-pick HASH
```

Applies one selected commit to your current
branch

### When would DevOps engineers use it?

For example:
● A critical bug fix is committed to dev.
● Production runs from main.
● Other unfinished features are still being developed in dev.
● You need only the bug fix in `main.
Cherry-pick lets you bring that isolated fix across without merging unfinished work.
Important: Cherry-pick creates a new commit with a different commit hash. It copies the
change, not the original commit identity. This can sometimes lead to duplicate commits or
conflicts if you later merge the original branch.

**Command**

```bash
git branch dev
```

**What it does**

Creates a branch called
dev

```bash
git branch -c main dev
git branch -C main dev
git switch dev
```

Copies main into dev
Force-copies main into dev
Switches to dev

```bash
git switch -c dev
```

Creates dev and switches
to it
