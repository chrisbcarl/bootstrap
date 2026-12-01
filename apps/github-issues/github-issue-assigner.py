#!/usr/bin/env python
# -*- coding: utf-8 -*-
r'''
Author:         Chris Carl
Email:          chrisbcarl@outlook.com
Date:           2026-12-01
Description:

[gh issue edit](https://cli.github.com/manual/gh_issue_edit)

# Source Cmds
    gh issue list --json id,title,number,assignees --repo $(git remote get-url origin)

Updates:
    2026-12-01 - github-issue-assigner - rough code outline, improve if needed
'''

import json
import subprocess
import random
from itertools import cycle

assignees = [
    # NOTE: I used this last time on a different project, but I'm keeping this recipie here.
    'chrisbcarl',
]
skip = {
    'feature: source - tower-of-hanoi': ['chrisbcarl'],
    'feature: source - fibonacci': ['chrisbcarl'],
}

issues = subprocess.check_output('gh issue list --json id,title,number,assignees')
issues_json = json.loads(issues)
issue_title_number = {issue['title']: issue['number'] for issue in issues_json}

assignees_shuffle = [a for a in assignees]
random.shuffle(assignees_shuffle)
assignee_cycle = cycle(assignees_shuffle)

assignment = {}
for issue in issues_json:
    number = issue['number']
    title = issue['title']
    assignees = issue['assignees']
    if assignees:
        continue
    assignee = next(assignee_cycle)
    while assignee in skip.get(title, []):
        assignee = next(assignee_cycle)
    assignment[title] = assignee

print(json.dumps(assignment, indent=2))
try:
    if 'y' not in input('good? (y/n) ').lower():
        exit(2)
except KeyboardInterrupt:
    print('\nctrl + c detected')
    exit(2)

bulk = {}
for title, assignee in assignment.items():
    if assignee not in bulk:
        bulk[assignee] = []
    number = issue_title_number[title]
    bulk[assignee].append(number)

for assignee, numbers in bulk.items():
    subprocess.check_call(f'gh issue edit {" ".join(numbers)} --add-assignee {assignee}')
