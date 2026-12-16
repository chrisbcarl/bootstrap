# config basics
git config --global user.name "Chris Carl"
git config --global user.email "chrisbcarl@outlook.com"


# config personal
git config --global pull.rebase false  # makes merge the default rather than rebase
git config --global core.autocrlf false  # set everything to LF rather than CRLF


# from a different folder
git -C ./src/project "<normal commands>"
git -C ./src/project pull
git -C ./src/project push


# remove stale remote branches
git fetch origin
git remote prune origin
git fetch origin --prune  # best, all-in-one
git pull --prune  # also best, all-in-one


# merge 2 repositories - merge project b INTO project a - (modified from) https://stackoverflow.com/a/10548919
cd path/to/project-a
git checkout main
git remote add project-b /path/to/project-b
git fetch project-b --tags
git merge --allow-unrelated-histories project-b/main
git remote remove project-b


# does it for the whole branch...
# https://github.com/newren/git-filter-repo/blob/main/INSTALL.md
pip install git-filter-repo
# https://stackoverflow.com/a/64563565
git filter-repo --invert-paths --path FORWARD_SLASH_PATH --force

# archive
git archive -o "$((Get-Item $(pwd)).Name).zip" "<ref>"  # "<ref>" could be a commit, hash, tag, branch, etc: HEAD, main, v1 all good options
git archive -o "$(basename $PWD).tar.gz" HEAD --format=tar.gz


# checkout tags
git fetch --all --tags
git tag -l "v1*"
git checkout -b v1.1.1 tags/v1.1.1
