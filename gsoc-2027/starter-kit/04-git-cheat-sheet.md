# Git cheat sheet for your first pull request

Replace ORG, PROJECT, YOU and the branch name with your own.

1. Fork: on GitHub, open the repo and click Fork. You now have your own copy.
2. Clone your copy:
   git clone https://github.com/YOU/PROJECT.git
   cd PROJECT
3. Link the original repo, so you can stay up to date:
   git remote add upstream https://github.com/ORG/PROJECT.git
4. Make a branch for one change:
   git checkout -b fix-short-name
5. Change the code, then run the project's tests (its contributing guide says how).
6. See what changed:
   git status
   git diff
7. Commit with a clear message:
   git add path/to/file
   git commit -m "area: Short description of the change."
8. Push your branch:
   git push origin fix-short-name
9. Open the pull request on GitHub. Fill in the PR template: what it fixes ("Fixes #123"), what was wrong, how you tested it.
10. Review: make the changes asked, then:
   git add path/to/file
   git commit --amend   (or a new commit, if the org prefers)
   git push --force-with-lease origin fix-short-name
11. Stay up to date with the original repo:
   git fetch upstream
   git rebase upstream/main

Find code fast: git grep "some_word"

Follow your org's own Git guide when it has one. It wins over this sheet.
