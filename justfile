default:
    @just --list

# d: stage everything and show the staged diff in the terminal
d:
    git add -A
    git diff --cached

# c: commit staged changes with a message and push the current branch
c msg:
    git commit -m "{{msg}}"
    git push origin HEAD
